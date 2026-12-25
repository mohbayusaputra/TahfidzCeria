import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/streak_date_helper.dart';
import '../../parent_mode/data/quiz_history_service.dart';
import '../domain/gamification_state.dart';
import '../domain/reward_catalog.dart';

/// Provider Riverpod untuk mengelola Daily Streak, Bintang Otomatis, Koin,
/// Target Harian, Streak Freeze, Avatar, dan Lencana secara offline.
final gamificationProvider =
    NotifierProvider<GamificationNotifier, GamificationState>(
      GamificationNotifier.new,
    );

class GamificationNotifier extends Notifier<GamificationState> {
  static const String storageKey = 'hafidz_ceria_gamification_v3';
  static const int dailyTargetBonusStars = 15;
  static const int dailyTargetBonusCoins = 5;

  @override
  GamificationState build() {
    unawaited(_loadFromDisk());
    return GamificationState.initial();
  }

  Future<void> _loadFromDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final loaded = GamificationState.fromJson(decoded);
      final evaluated = evaluateDailyRollover(loaded, DateTime.now());
      if (!ref.mounted) return;
      state = _withEvaluatedBadges(evaluated);
      if (evaluated != loaded) {
        await _saveToDisk(state);
      }
    } catch (_) {}
  }

  Future<void> _saveToDisk(GamificationState current) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, jsonEncode(current.toJson()));
    } catch (_) {}
  }

  /// Mengevaluasi pergantian hari untuk menentukan kelanjutan Daily Streak,
  /// penggunaan otomatis Pelindung Streak, serta me-reset penghitung Target Harian.
  static GamificationState evaluateDailyRollover(
    GamificationState input,
    DateTime now,
  ) {
    final todayIso = StreakDateHelper.toIsoDate(now);
    final isNewActivityDay =
        input.todayActivityDateIso != null &&
        input.todayActivityDateIso != todayIso;

    GamificationState rolled = isNewActivityDay
        ? input.copyWith(
            todayActivityDateIso: todayIso,
            todayCompletedActivities: 0,
            dailyTargetBonusClaimedToday: false,
            todayDidMushafOrNgaji: false,
            todayDidDua: false,
            todayDidGame: false,
          )
        : input;

    final lastDate = StreakDateHelper.tryParseIsoDate(
      rolled.lastCompletedDateIso,
    );
    if (lastDate == null) {
      return rolled;
    }

    final diff = StreakDateHelper.calendarDayDiff(lastDate, now);
    if (diff <= 0) {
      return rolled.copyWith(completedToday: true);
    } else if (diff == 1) {
      // Kemarin sudah murajaah -> hari ini siap melanjutkan streak!
      return rolled.copyWith(
        completedToday: false,
        usedFreezeToday: false,
        todayActivityDateIso: todayIso,
        todayCompletedActivities: 0,
        dailyTargetBonusClaimedToday: false,
        todayDidMushafOrNgaji: false,
        todayDidDua: false,
        todayDidGame: false,
      );
    } else if (diff == 2 && rolled.streakFreezeCount > 0) {
      // Terlewat 1 hari penuh -> 1 Streak Freeze otomatis menyelamatkan streak!
      final yesterday = now.subtract(const Duration(days: 1));
      return rolled.copyWith(
        streakFreezeCount: rolled.streakFreezeCount - 1,
        completedToday: false,
        usedFreezeToday: true,
        lastCompletedDateIso: StreakDateHelper.toIsoDate(yesterday),
        todayActivityDateIso: todayIso,
        todayCompletedActivities: 0,
        dailyTargetBonusClaimedToday: false,
        todayDidMushafOrNgaji: false,
        todayDidDua: false,
        todayDidGame: false,
      );
    } else {
      // Terlewat banyak hari tanpa pelindung -> mulai semangat baru dari 0
      return rolled.copyWith(
        streakDays: 0,
        completedToday: false,
        usedFreezeToday: false,
        todayActivityDateIso: todayIso,
        todayCompletedActivities: 0,
        dailyTargetBonusClaimedToday: false,
        todayDidMushafOrNgaji: false,
        todayDidDua: false,
        todayDidGame: false,
      );
    }
  }

  GamificationState _withEvaluatedBadges(
    GamificationState candidate, {
    bool markedMemorizedAyah = false,
    bool gotPerfectQuiz = false,
  }) {
    final badges = {...candidate.earnedBadgeIds};
    if (candidate.totalSessionsCompleted >= 1) {
      badges.add('first_step');
    }
    if (candidate.streakDays >= 3) {
      badges.add('streak_3');
    }
    if (candidate.streakDays >= 7) {
      badges.add('streak_7');
    }
    if (markedMemorizedAyah) {
      badges.add('hafal_ayat');
    }
    if (gotPerfectQuiz) {
      badges.add('perfect_quiz');
    }
    if (candidate.stars >= 200) {
      badges.add('star_collector');
    }
    return candidate.copyWith(earnedBadgeIds: badges);
  }

  GamificationState _applyDailyActivityAndTargetBonus(
    GamificationState base, {
    required String todayIso,
    required int addedStars,
    required int addedCoins,
    bool didMushafOrNgaji = false,
    bool didDua = false,
    bool didGame = false,
    bool incrementActivityCount = true,
  }) {
    final sameDay = base.todayActivityDateIso == todayIso;
    final prevCount = sameDay ? base.todayCompletedActivities : 0;
    final alreadyBonus = sameDay && base.dailyTargetBonusClaimedToday;
    final nextCount = incrementActivityCount ? prevCount + 1 : prevCount;

    final hitTargetNow =
        !alreadyBonus && nextCount >= base.dailyTargetActivities;
    final totalAddedStars =
        addedStars + (hitTargetNow ? dailyTargetBonusStars : 0);
    final totalAddedCoins =
        addedCoins + (hitTargetNow ? dailyTargetBonusCoins : 0);

    final nextStreak = base.completedToday ? base.streakDays : base.streakDays + 1;

    return base.copyWith(
      streakDays: nextStreak,
      stars: base.stars + totalAddedStars,
      coins: base.coins + totalAddedCoins,
      completedToday: true,
      totalSessionsCompleted: base.totalSessionsCompleted + 1,
      lastCompletedDateIso: todayIso,
      todayActivityDateIso: todayIso,
      todayCompletedActivities: nextCount,
      dailyTargetBonusClaimedToday: alreadyBonus || hitTargetNow,
      todayDidMushafOrNgaji:
          (sameDay ? base.todayDidMushafOrNgaji : false) || didMushafOrNgaji,
      todayDidDua: (sameDay ? base.todayDidDua : false) || didDua,
      todayDidGame: (sameDay ? base.todayDidGame : false) || didGame,
    );
  }

  /// Mencatat perolehan Bintang otomatis ketika anak pertama kali menghafal ayat baru.
  /// Mengembalikan `true` bila bintang baru diberikan (anti toggle-farming).
  bool rewardFirstTimeMemorizedAyah(
    String ayahKey, {
    int earnedStars = 5,
    int earnedCoins = 2,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final current = evaluateDailyRollover(state, now);
    if (current.rewardedAyahKeys.contains(ayahKey)) {
      return false;
    }

    final todayIso = StreakDateHelper.toIsoDate(now);
    final withReward = _applyDailyActivityAndTargetBonus(
      current.copyWith(
        rewardedAyahKeys: {...current.rewardedAyahKeys, ayahKey},
      ),
      todayIso: todayIso,
      addedStars: earnedStars,
      addedCoins: earnedCoins,
      didMushafOrNgaji: true,
    );
    final updated = _withEvaluatedBadges(withReward, markedMemorizedAyah: true);
    state = updated;
    unawaited(_saveToDisk(updated));
    return true;
  }

  /// Mencatat perolehan Bintang otomatis ketika anak pertama kali menghafal doa baru.
  /// Mengembalikan `true` bila bintang baru diberikan (anti toggle-farming).
  bool rewardFirstTimeMemorizedDua(
    String duaId, {
    int earnedStars = 5,
    int earnedCoins = 2,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final current = evaluateDailyRollover(state, now);
    if (current.rewardedDuaIds.contains(duaId)) {
      return false;
    }

    final todayIso = StreakDateHelper.toIsoDate(now);
    final withReward = _applyDailyActivityAndTargetBonus(
      current.copyWith(
        rewardedDuaIds: {...current.rewardedDuaIds, duaId},
      ),
      todayIso: todayIso,
      addedStars: earnedStars,
      addedCoins: earnedCoins,
      didDua: true,
    );
    final updated = _withEvaluatedBadges(withReward);
    state = updated;
    unawaited(_saveToDisk(updated));
    return true;
  }

  /// Menandai sesi evaluasi bacaan (Mode Ngaji) atau bonus Tantangan Harian selesai.
  void completeDailySession({
    int earnedStars = 10,
    int earnedCoins = 5,
    bool fromMemorizedAyah = false,
    bool fromDailyChallenge = false,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final current = evaluateDailyRollover(state, now);
    final todayIso = StreakDateHelper.toIsoDate(now);

    final withReward = _applyDailyActivityAndTargetBonus(
      current,
      todayIso: todayIso,
      addedStars: earnedStars,
      addedCoins: earnedCoins,
      didMushafOrNgaji: !fromDailyChallenge,
      didGame: fromDailyChallenge,
      // Jangan menggandakan hitungan aktivitas bila dipanggil dari bonus Tantangan Harian
      // setelah `recordMiniGameResult` pada ronde yang sama.
      incrementActivityCount: !fromDailyChallenge,
    );

    final updated = _withEvaluatedBadges(
      withReward,
      markedMemorizedAyah: fromMemorizedAyah,
    );

    state = updated;
    unawaited(_saveToDisk(updated));
  }

  /// Mencatat hasil menyelesaikan salah satu dari 3 Mini-Games Juz 30 & menyimpan riwayat kuis.
  void recordMiniGameResult({
    required String gameId,
    required int correctCount,
    required int totalQuestions,
    bool isDailyChallenge = false,
  }) {
    final now = DateTime.now();
    final current = evaluateDailyRollover(state, now);
    final todayIso = StreakDateHelper.toIsoDate(now);

    final starsEarned = math.max(5, correctCount * 5);
    final coinsEarned = math.max(2, correctCount * 2);
    final percent = totalQuestions > 0
        ? ((correctCount * 100) / totalQuestions).round()
        : 0;
    final isPerfect = totalQuestions > 0 && correctCount == totalQuestions;

    final withReward = _applyDailyActivityAndTargetBonus(
      current.copyWith(
        bestSambungAyatScore: gameId == 'sambung_ayat'
            ? math.max(current.bestSambungAyatScore, percent)
            : current.bestSambungAyatScore,
        bestTebakSurahScore: gameId == 'tebak_surah'
            ? math.max(current.bestTebakSurahScore, percent)
            : current.bestTebakSurahScore,
        bestPuzzleAyatScore: gameId == 'puzzle_ayat'
            ? math.max(current.bestPuzzleAyatScore, percent)
            : current.bestPuzzleAyatScore,
      ),
      todayIso: todayIso,
      addedStars: starsEarned,
      addedCoins: coinsEarned,
      didGame: true,
    );

    final updated = _withEvaluatedBadges(withReward, gotPerfectQuiz: isPerfect);
    state = updated;
    unawaited(_saveToDisk(updated));

    // Simpan ke riwayat kuis untuk ditampilkan pada Mode Orang Tua
    final gameTitle = switch (gameId) {
      'sambung_ayat' => 'Sambung Ayat',
      'tebak_surah' => 'Tebak Nama Surah',
      'puzzle_ayat' => 'Susun Puzzle Ayat',
      _ => 'Mini-Game',
    };
    unawaited(
      ref.read(quizHistoryServiceProvider).appendEntry(
        QuizHistoryEntry(
          gameId: gameId,
          gameTitle: gameTitle,
          correctCount: correctCount,
          totalQuestions: totalQuestions,
          scorePercent: percent,
          earnedStars: starsEarned,
          isDailyChallenge: isDailyChallenge,
          playedAtIso: now.toIso8601String(),
        ),
      ),
    );
  }

  /// Mengatur kuota Target Harian anak dari Mode Orang Tua (`2`, `3`, atau `5` aktivitas).
  void setDailyTargetActivities(int target) {
    final clamped = target.clamp(1, 10);
    final updated = state.copyWith(dailyTargetActivities: clamped);
    state = updated;
    unawaited(_saveToDisk(updated));
  }

  /// Membeli Pelindung Streak (Streak Freeze) seharga 30 Bintang (maksimal 3 stok).
  bool buyStreakFreeze({int costStars = RewardCatalog.streakFreezeCostStars}) {
    if (state.streakFreezeCount >= RewardCatalog.maxStreakFreezeStock ||
        state.stars < costStars) {
      return false;
    }
    final updated = state.copyWith(
      stars: state.stars - costStars,
      streakFreezeCount: state.streakFreezeCount + 1,
    );
    state = updated;
    unawaited(_saveToDisk(updated));
    return true;
  }

  /// Membelanjakan Bintang (mis. Toko Avatar). `false` bila saldo kurang.
  bool spendStars(int amount) {
    if (amount < 0 || state.stars < amount) return false;
    final updated = state.copyWith(stars: state.stars - amount);
    state = updated;
    unawaited(_saveToDisk(updated));
    return true;
  }

  /// Membuka karakter Avatar baru menggunakan Bintang.
  bool unlockAvatar(AvatarCatalogItem avatar) {
    if (state.unlockedAvatarIds.contains(avatar.id)) {
      return true;
    }
    if (state.stars < avatar.costStars) {
      return false;
    }
    final updated = state.copyWith(
      stars: state.stars - avatar.costStars,
      unlockedAvatarIds: {...state.unlockedAvatarIds, avatar.id},
    );
    state = updated;
    unawaited(_saveToDisk(updated));
    return true;
  }
}
