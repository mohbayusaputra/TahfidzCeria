import 'package:flutter/foundation.dart';

/// State gamifikasi lengkap anak yang disimpan secara lokal/offline (PRD Bab 3.5).
@immutable
class GamificationState {
  const GamificationState({
    required this.streakDays,
    required this.stars,
    required this.coins,
    required this.streakFreezeCount,
    required this.completedToday,
    required this.unlockedAvatarIds,
    required this.earnedBadgeIds,
    required this.totalSessionsCompleted,
    required this.bestSambungAyatScore,
    required this.bestTebakSurahScore,
    required this.bestPuzzleAyatScore,
    this.lastCompletedDateIso,
    this.usedFreezeToday = false,
  });

  final int streakDays;
  final int stars;
  final int coins;
  final int streakFreezeCount;
  final bool completedToday;
  final Set<String> unlockedAvatarIds;
  final Set<String> earnedBadgeIds;
  final int totalSessionsCompleted;
  final int bestSambungAyatScore;
  final int bestTebakSurahScore;
  final int bestPuzzleAyatScore;
  final String? lastCompletedDateIso;
  final bool usedFreezeToday;

  bool get hasStreakFreeze => streakFreezeCount > 0;

  factory GamificationState.initial() {
    return const GamificationState(
      streakDays: 3,
      stars: 125,
      coins: 40,
      streakFreezeCount: 1,
      completedToday: false,
      unlockedAvatarIds: <String>{'avatar_0', 'avatar_1'},
      earnedBadgeIds: <String>{'streak_3'},
      totalSessionsCompleted: 0,
      bestSambungAyatScore: 0,
      bestTebakSurahScore: 0,
      bestPuzzleAyatScore: 0,
    );
  }

  GamificationState copyWith({
    int? streakDays,
    int? stars,
    int? coins,
    int? streakFreezeCount,
    bool? completedToday,
    Set<String>? unlockedAvatarIds,
    Set<String>? earnedBadgeIds,
    int? totalSessionsCompleted,
    int? bestSambungAyatScore,
    int? bestTebakSurahScore,
    int? bestPuzzleAyatScore,
    String? lastCompletedDateIso,
    bool? usedFreezeToday,
  }) {
    return GamificationState(
      streakDays: streakDays ?? this.streakDays,
      stars: stars ?? this.stars,
      coins: coins ?? this.coins,
      streakFreezeCount: streakFreezeCount ?? this.streakFreezeCount,
      completedToday: completedToday ?? this.completedToday,
      unlockedAvatarIds: unlockedAvatarIds ?? this.unlockedAvatarIds,
      earnedBadgeIds: earnedBadgeIds ?? this.earnedBadgeIds,
      totalSessionsCompleted:
          totalSessionsCompleted ?? this.totalSessionsCompleted,
      bestSambungAyatScore: bestSambungAyatScore ?? this.bestSambungAyatScore,
      bestTebakSurahScore: bestTebakSurahScore ?? this.bestTebakSurahScore,
      bestPuzzleAyatScore: bestPuzzleAyatScore ?? this.bestPuzzleAyatScore,
      lastCompletedDateIso: lastCompletedDateIso ?? this.lastCompletedDateIso,
      usedFreezeToday: usedFreezeToday ?? this.usedFreezeToday,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'streakDays': streakDays,
      'stars': stars,
      'coins': coins,
      'streakFreezeCount': streakFreezeCount,
      'completedToday': completedToday,
      'unlockedAvatarIds': unlockedAvatarIds.toList(),
      'earnedBadgeIds': earnedBadgeIds.toList(),
      'totalSessionsCompleted': totalSessionsCompleted,
      'bestSambungAyatScore': bestSambungAyatScore,
      'bestTebakSurahScore': bestTebakSurahScore,
      'bestPuzzleAyatScore': bestPuzzleAyatScore,
      'lastCompletedDateIso': lastCompletedDateIso,
      'usedFreezeToday': usedFreezeToday,
    };
  }

  factory GamificationState.fromJson(Map<String, dynamic> json) {
    final initial = GamificationState.initial();
    return GamificationState(
      streakDays: (json['streakDays'] as int?) ?? initial.streakDays,
      stars: (json['stars'] as int?) ?? initial.stars,
      coins: (json['coins'] as int?) ?? initial.coins,
      streakFreezeCount:
          (json['streakFreezeCount'] as int?) ?? initial.streakFreezeCount,
      completedToday: (json['completedToday'] as bool?) ?? false,
      unlockedAvatarIds: {
        'avatar_0',
        'avatar_1',
        ...((json['unlockedAvatarIds'] as List<dynamic>?)?.cast<String>() ??
            const <String>[]),
      },
      earnedBadgeIds: {
        ...((json['earnedBadgeIds'] as List<dynamic>?)?.cast<String>() ??
            const <String>[]),
      },
      totalSessionsCompleted: (json['totalSessionsCompleted'] as int?) ?? 0,
      bestSambungAyatScore: (json['bestSambungAyatScore'] as int?) ?? 0,
      bestTebakSurahScore: (json['bestTebakSurahScore'] as int?) ?? 0,
      bestPuzzleAyatScore: (json['bestPuzzleAyatScore'] as int?) ?? 0,
      lastCompletedDateIso: json['lastCompletedDateIso'] as String?,
      usedFreezeToday: (json['usedFreezeToday'] as bool?) ?? false,
    );
  }
}
