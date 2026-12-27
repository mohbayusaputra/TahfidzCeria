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
/// Target Harian, Pelindung Streak, dan Sistem 50 Pencapaian & 50 Bingkai Profil.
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

    final GamificationState rolled = isNewActivityDay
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

  /// Evaluasi otomatis ke-50 Pencapaian dalam 6 kategori (membuka Bingkai Profil).
  GamificationState _withEvaluatedBadges(
    GamificationState candidate, {
    bool markedMemorizedAyah = false,
    bool gotPerfectQuiz = false,
  }) {
    final badges = {...candidate.earnedBadgeIds};
    final ayahs = candidate.rewardedAyahKeys.length;
    final maxStreak = candidate.maxStreakReached;
    final duas = candidate.rewardedDuaIds.length;
    final lafal = candidate.completedLafalIds;
    final lifetimeStars = candidate.lifetimeStars;

    // 1. Hafalan & Mushaf (12)
    if (markedMemorizedAyah || ayahs >= 1) badges.add('hafal_ayat');
    if (ayahs >= 5) badges.add('hafal_5_ayat');
    if (ayahs >= 10) badges.add('hafal_10_ayat');
    if (ayahs >= 20) badges.add('hafal_20_ayat');
    if (ayahs >= 35) badges.add('hafal_35_ayat');
    if (ayahs >= 50) badges.add('hafal_50_ayat');
    if (ayahs >= 75) badges.add('hafal_75_ayat');
    if (ayahs >= 100) badges.add('hafal_100_ayat');
    if (ayahs >= 200) badges.add('hafal_200_ayat');
    if (ayahs >= 300) badges.add('hafal_300_ayat');
    if (ayahs >= 564) badges.add('hafal_564_ayat');
    if (candidate.ngajiEvaluationsCount >= 5) badges.add('ngaji_ustadz_5');

    // 2. Streak Konsisten (8)
    if (maxStreak >= 1) badges.add('streak_1');
    if (maxStreak >= 3) badges.add('streak_3');
    if (maxStreak >= 7) badges.add('streak_7');
    if (maxStreak >= 14) badges.add('streak_14');
    if (maxStreak >= 21) badges.add('streak_21');
    if (maxStreak >= 30) badges.add('streak_30');
    if (maxStreak >= 60) badges.add('streak_60');
    if (maxStreak >= 100) badges.add('streak_100');

    // 3. Mini-Game Ceria (10)
    if (candidate.totalSessionsCompleted >= 1) badges.add('first_step');
    if (candidate.miniGamesPlayedCount >= 3) badges.add('game_play_3');
    if (candidate.miniGamesPlayedCount >= 10) badges.add('game_play_10');
    if (candidate.miniGamesPlayedCount >= 25) badges.add('game_play_25');
    if (gotPerfectQuiz || candidate.perfectQuizzesCount >= 1) {
      badges.add('perfect_quiz');
    }
    if (candidate.perfectQuizzesCount >= 5) badges.add('perfect_quiz_5');
    if (candidate.bestSambungAyatScore >= 80) badges.add('sambung_master');
    if (candidate.bestTebakSurahScore >= 80) badges.add('tebak_master');
    if (candidate.bestPuzzleAyatScore >= 80) badges.add('puzzle_master');
    if (candidate.bestSambungAyatScore >= 90 &&
        candidate.bestTebakSurahScore >= 90 &&
        candidate.bestPuzzleAyatScore >= 90) {
      badges.add('all_games_90');
    }

    // 4. Doa Harian (7)
    if (duas >= 1) badges.add('doa_1');
    if (duas >= 5) badges.add('doa_5');
    if (duas >= 12) badges.add('doa_12');
    if (duas >= 25) badges.add('doa_25');
    if (duas >= 50) badges.add('doa_50');
    if (duas >= 75) badges.add('doa_75');
    if (duas >= 100) badges.add('doa_100');

    // 5. Studio Lafal (7)
    if (lafal.isNotEmpty) badges.add('lafal_1');
    if (lafal.length >= 5) badges.add('lafal_5');
    if (lafal.length >= 15) badges.add('lafal_15');
    if (lafal.length >= 30) badges.add('lafal_30_all');
    if (lafal.where((id) => id.startsWith('lafal_h')).length >= 12) {
      badges.add('lafal_huruf_all');
    }
    if (lafal.where((id) => id.startsWith('lafal_k')).length >= 10) {
      badges.add('lafal_kata_all');
    }
    if (lafal.where((id) => id.startsWith('lafal_a')).length >= 8) {
      badges.add('lafal_ayat_all');
    }

    // 6. Kolektor & Murottal (6)
    if (candidate.murottalSessionsCount >= 1) badges.add('murottal_first');
    if (candidate.murottalSessionsCount >= 10) badges.add('murottal_10');
    if (candidate.purchasedAvatarItemsCount >= 1) {
      badges.add('avatar_shopper_1');
    }
    if (candidate.purchasedAvatarItemsCount >= 5) {
      badges.add('avatar_shopper_5');
    }
    if (lifetimeStars >= 200) badges.add('star_collector');
    if (lifetimeStars >= 500) badges.add('star_legend_500');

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

    final nextStreak =
        base.completedToday ? base.streakDays : base.streakDays + 1;
    final nextBestStreak = math.max(base.bestStreakDays, nextStreak);
    final nextLifetimeStars = base.lifetimeStars + totalAddedStars;

    return base.copyWith(
      streakDays: nextStreak,
      bestStreakDays: nextBestStreak,
      stars: base.stars + totalAddedStars,
      totalStarsEarned: nextLifetimeStars,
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

  /// Menandai sesi evaluasi bacaan (Mode Ngaji / Studio Lafal) atau bonus Tantangan Harian selesai.
  void completeDailySession({
    int earnedStars = 10,
    int earnedCoins = 5,
    bool fromMemorizedAyah = false,
    bool fromDailyChallenge = false,
    bool fromNgajiEvaluation = false,
    String? completedLafalCardId,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final current = evaluateDailyRollover(state, now);
    final todayIso = StreakDateHelper.toIsoDate(now);

    final baseWithCounters = current.copyWith(
      ngajiEvaluationsCount: fromNgajiEvaluation
          ? current.ngajiEvaluationsCount + 1
          : current.ngajiEvaluationsCount,
      completedLafalIds: completedLafalCardId != null
          ? {...current.completedLafalIds, completedLafalCardId}
          : current.completedLafalIds,
    );

    final withReward = _applyDailyActivityAndTargetBonus(
      baseWithCounters,
      todayIso: todayIso,
      addedStars: earnedStars,
      addedCoins: earnedCoins,
      didMushafOrNgaji: !fromDailyChallenge,
      didGame: fromDailyChallenge,
      incrementActivityCount: !fromDailyChallenge,
    );

    final updated = _withEvaluatedBadges(
      withReward,
      markedMemorizedAyah: fromMemorizedAyah,
    );

    state = updated;
    unawaited(_saveToDisk(updated));
  }

  /// Sinkronisasi kartu Studio Lafal yang sudah pernah lulus agar lencana Studio Lafal akurat.
  void syncCompletedLafalCards(Set<String> cardIds) {
    if (cardIds.isEmpty) return;
    final merged = {...state.completedLafalIds, ...cardIds};
    if (merged.length == state.completedLafalIds.length) return;
    final updated = _withEvaluatedBadges(
      state.copyWith(completedLafalIds: merged),
    );
    state = updated;
    unawaited(_saveToDisk(updated));
  }

  /// Mencatat dimulainya sesi Murottal untuk lencana kategori Kolektor & Murottal.
  void recordMurottalSessionStarted() {
    final updated = _withEvaluatedBadges(
      state.copyWith(murottalSessionsCount: state.murottalSessionsCount + 1),
    );
    state = updated;
    unawaited(_saveToDisk(updated));
  }

  /// Mencatat jumlah kepemilikan item berbayar di Avatar Studio untuk lencana Kolektor.
  void recordAvatarPurchase({required int paidItemsOwnedCount}) {
    final nextCount = math.max(
      state.purchasedAvatarItemsCount,
      paidItemsOwnedCount,
    );
    final updated = _withEvaluatedBadges(
      state.copyWith(purchasedAvatarItemsCount: nextCount),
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
        miniGamesPlayedCount: current.miniGamesPlayedCount + 1,
        perfectQuizzesCount: isPerfect
            ? current.perfectQuizzesCount + 1
            : current.perfectQuizzesCount,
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
}
