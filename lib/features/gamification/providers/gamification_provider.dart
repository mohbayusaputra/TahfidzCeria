import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/streak_date_helper.dart';
import '../domain/gamification_state.dart';
import '../domain/reward_catalog.dart';

/// Provider Riverpod untuk mengelola Daily Streak, Bintang, Koin, Streak Freeze,
/// Koleksi Avatar, dan Lencana secara offline di penyimpanan lokal.
final gamificationProvider =
    NotifierProvider<GamificationNotifier, GamificationState>(
      GamificationNotifier.new,
    );

class GamificationNotifier extends Notifier<GamificationState> {
  static const String storageKey = 'hafidz_ceria_gamification_v3';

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

  /// Mengevaluasi pergantian hari untuk menentukan kelanjutan Daily Streak
  /// atau penggunaan otomatis Pelindung Streak (Streak Freeze).
  static GamificationState evaluateDailyRollover(
    GamificationState input,
    DateTime now,
  ) {
    final lastDate = StreakDateHelper.tryParseIsoDate(
      input.lastCompletedDateIso,
    );
    if (lastDate == null) {
      return input;
    }

    final diff = StreakDateHelper.calendarDayDiff(lastDate, now);
    if (diff <= 0) {
      return input.copyWith(completedToday: true);
    } else if (diff == 1) {
      // Kemarin sudah murajaah -> hari ini siap melanjutkan streak!
      return input.copyWith(completedToday: false, usedFreezeToday: false);
    } else if (diff == 2 && input.streakFreezeCount > 0) {
      // Terlewat 1 hari penuh -> 1 Streak Freeze otomatis menyelamatkan streak!
      final yesterday = now.subtract(const Duration(days: 1));
      return input.copyWith(
        streakFreezeCount: input.streakFreezeCount - 1,
        completedToday: false,
        usedFreezeToday: true,
        lastCompletedDateIso: StreakDateHelper.toIsoDate(yesterday),
      );
    } else {
      // Terlewat banyak hari tanpa pelindung -> mulai semangat baru dari 0
      return input.copyWith(
        streakDays: 0,
        completedToday: false,
        usedFreezeToday: false,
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

  /// Menandai sesi murajaah harian selesai (+1 hari jika belum selesai hari ini,
  /// serta hadiah Bintang & Koin).
  void completeDailySession({
    int earnedStars = 10,
    int earnedCoins = 5,
    bool fromMemorizedAyah = false,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final nextStreak = state.completedToday
        ? state.streakDays
        : state.streakDays + 1;

    final updated = _withEvaluatedBadges(
      state.copyWith(
        streakDays: nextStreak,
        stars: state.stars + earnedStars,
        coins: state.coins + earnedCoins,
        completedToday: true,
        totalSessionsCompleted: state.totalSessionsCompleted + 1,
        lastCompletedDateIso: StreakDateHelper.toIsoDate(now),
      ),
      markedMemorizedAyah: fromMemorizedAyah,
    );

    state = updated;
    unawaited(_saveToDisk(updated));
  }

  /// Mencatat hasil menyelesaikan salah satu dari 3 Mini-Games Juz 30.
  void recordMiniGameResult({
    required String gameId,
    required int correctCount,
    required int totalQuestions,
  }) {
    final starsEarned = math.max(5, correctCount * 5);
    final coinsEarned = math.max(2, correctCount * 2);
    final percent = totalQuestions > 0
        ? ((correctCount * 100) / totalQuestions).round()
        : 0;
    final isPerfect = totalQuestions > 0 && correctCount == totalQuestions;

    final nextStreak = state.completedToday
        ? state.streakDays
        : state.streakDays + 1;

    final updated = _withEvaluatedBadges(
      state.copyWith(
        streakDays: nextStreak,
        stars: state.stars + starsEarned,
        coins: state.coins + coinsEarned,
        completedToday: true,
        totalSessionsCompleted: state.totalSessionsCompleted + 1,
        lastCompletedDateIso: StreakDateHelper.toIsoDate(DateTime.now()),
        bestSambungAyatScore: gameId == 'sambung_ayat'
            ? math.max(state.bestSambungAyatScore, percent)
            : state.bestSambungAyatScore,
        bestTebakSurahScore: gameId == 'tebak_surah'
            ? math.max(state.bestTebakSurahScore, percent)
            : state.bestTebakSurahScore,
        bestPuzzleAyatScore: gameId == 'puzzle_ayat'
            ? math.max(state.bestPuzzleAyatScore, percent)
            : state.bestPuzzleAyatScore,
      ),
      gotPerfectQuiz: isPerfect,
    );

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
