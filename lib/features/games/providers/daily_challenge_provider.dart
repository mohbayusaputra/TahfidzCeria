import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/streak_date_helper.dart';
import '../../gamification/providers/gamification_provider.dart';

/// Jenis permainan unggulan untuk Tantangan Harian yang berganti tiap hari.
enum DailyChallengeGameMode {
  sambungAyat(
    title: 'Sambung Ayat Harian',
    route: '/games/sambung-ayat?daily=1',
  ),
  tebakSurah(
    title: 'Tebak Surah Harian',
    route: '/games/tebak-surah?daily=1',
  ),
  puzzleAyat(
    title: 'Puzzle Ayat Harian',
    route: '/games/puzzle-ayat?daily=1',
  );

  const DailyChallengeGameMode({required this.title, required this.route});

  final String title;
  final String route;
}

@immutable
class DailyChallengeState {
  const DailyChallengeState({
    required this.activeDateIso,
    required this.lastCompletedDateIso,
    required this.todayScorePercent,
    required this.totalDailyChallengesCompleted,
  });

  final String activeDateIso;
  final String? lastCompletedDateIso;
  final int todayScorePercent;
  final int totalDailyChallengesCompleted;

  bool get isCompletedToday =>
      lastCompletedDateIso != null && lastCompletedDateIso == activeDateIso;

  /// Benih angka deterministik harian agar susunan Tantangan Harian konsisten di hari tersebut.
  int get dailySeed {
    final clean = activeDateIso.replaceAll('-', '');
    return int.tryParse(clean) ?? 20261130;
  }

  /// Permainan unggulan hari ini yang berputar otomatis setiap pergantian tanggal.
  DailyChallengeGameMode get featuredGameMode {
    final modes = DailyChallengeGameMode.values;
    return modes[dailySeed % modes.length];
  }

  factory DailyChallengeState.initial([DateTime? now]) {
    final todayIso = StreakDateHelper.toIsoDate(now ?? DateTime.now());
    return DailyChallengeState(
      activeDateIso: todayIso,
      lastCompletedDateIso: null,
      todayScorePercent: 0,
      totalDailyChallengesCompleted: 0,
    );
  }

  DailyChallengeState copyWith({
    String? activeDateIso,
    String? lastCompletedDateIso,
    int? todayScorePercent,
    int? totalDailyChallengesCompleted,
  }) {
    return DailyChallengeState(
      activeDateIso: activeDateIso ?? this.activeDateIso,
      lastCompletedDateIso: lastCompletedDateIso ?? this.lastCompletedDateIso,
      todayScorePercent: todayScorePercent ?? this.todayScorePercent,
      totalDailyChallengesCompleted:
          totalDailyChallengesCompleted ?? this.totalDailyChallengesCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
    'activeDateIso': activeDateIso,
    'lastCompletedDateIso': lastCompletedDateIso,
    'todayScorePercent': todayScorePercent,
    'totalDailyChallengesCompleted': totalDailyChallengesCompleted,
  };

  factory DailyChallengeState.fromJson(Map<String, dynamic> json) {
    return DailyChallengeState(
      activeDateIso: (json['activeDateIso'] as String?) ?? '2026-11-30',
      lastCompletedDateIso: json['lastCompletedDateIso'] as String?,
      todayScorePercent: (json['todayScorePercent'] as int?) ?? 0,
      totalDailyChallengesCompleted:
          (json['totalDailyChallengesCompleted'] as int?) ?? 0,
    );
  }
}

final dailyChallengeProvider =
    NotifierProvider<DailyChallengeNotifier, DailyChallengeState>(
      DailyChallengeNotifier.new,
    );

/// Pengelola Tantangan Harian Mini-Games yang otomatis reset setiap berganti hari,
/// memberikan Bonus +25 Bintang & +10 Koin serta menjaga Daily Streak!
class DailyChallengeNotifier extends Notifier<DailyChallengeState> {
  static const String storageKey = 'hafidz_ceria_daily_challenge_v5b';
  static const int bonusStars = 25;
  static const int bonusCoins = 10;

  @override
  DailyChallengeState build() {
    Future.microtask(() {
      if (!ref.mounted) return;
      unawaited(_loadFromPrefs());
    });
    return DailyChallengeState.initial();
  }

  /// Fungsi murni evaluasi pergantian hari (otomatis reset `isCompletedToday` ke `false`
  /// begitu tanggal kalender berpindah ke hari baru).
  static DailyChallengeState evaluateDailyRollover(
    DailyChallengeState previous,
    DateTime now,
  ) {
    final todayIso = StreakDateHelper.toIsoDate(now);
    if (previous.activeDateIso == todayIso) {
      return previous;
    }
    return previous.copyWith(
      activeDateIso: todayIso,
      todayScorePercent:
          previous.lastCompletedDateIso == todayIso
              ? previous.todayScorePercent
              : 0,
    );
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) return;

      final parsed = DailyChallengeState.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      final evaluated = evaluateDailyRollover(parsed, DateTime.now());
      if (!ref.mounted) return;
      state = evaluated;
      if (evaluated.activeDateIso != parsed.activeDateIso) {
        await _saveToPrefs(evaluated);
      }
    } catch (_) {}
  }

  Future<void> _saveToPrefs(DailyChallengeState value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, jsonEncode(value.toJson()));
    } catch (_) {}
  }

  /// Memastikan status selalu segar sesuai jam/tanggal saat ini ketika layar dibuka.
  void refreshForNow([DateTime? customNow]) {
    final refreshed = evaluateDailyRollover(state, customNow ?? DateTime.now());
    if (refreshed.activeDateIso != state.activeDateIso) {
      state = refreshed;
      unawaited(_saveToPrefs(refreshed));
    }
  }

  /// Mencatat penyelesaian Tantangan Harian, memberikan bonus bintang + menjaga streak!
  /// Mengembalikan `true` jika ini klaim pertama di hari ini (bonus penuh diberikan).
  bool completeTodayChallenge({
    required int correctCount,
    required int totalQuestions,
    DateTime? customNow,
  }) {
    final now = customNow ?? DateTime.now();
    final current = evaluateDailyRollover(state, now);
    final todayIso = StreakDateHelper.toIsoDate(now);
    final pct = totalQuestions <= 0
        ? 100
        : ((correctCount / totalQuestions) * 100).round();

    if (current.isCompletedToday) {
      final bestPct = pct > current.todayScorePercent
          ? pct
          : current.todayScorePercent;
      final updated = current.copyWith(todayScorePercent: bestPct);
      state = updated;
      unawaited(_saveToPrefs(updated));
      return false;
    }

    final updated = current.copyWith(
      activeDateIso: todayIso,
      lastCompletedDateIso: todayIso,
      todayScorePercent: pct,
      totalDailyChallengesCompleted: current.totalDailyChallengesCompleted + 1,
    );
    state = updated;
    unawaited(_saveToPrefs(updated));

    // Berikan Bonus Spesial Tantangan Harian (+25 Bintang & +10 Koin) + nyalakan Daily Streak!
    ref.read(gamificationProvider.notifier).completeDailySession(
      earnedStars: bonusStars,
      earnedCoins: bonusCoins,
      fromDailyChallenge: true,
    );
    return true;
  }
}
