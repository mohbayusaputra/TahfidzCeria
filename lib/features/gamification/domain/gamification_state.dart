import 'dart:math' as math;
import 'package:flutter/foundation.dart';

/// State gamifikasi lengkap anak yang disimpan secara lokal/offline.
@immutable
class GamificationState {
  const GamificationState({
    required this.streakDays,
    required this.stars,
    required this.coins,
    required this.streakFreezeCount,
    required this.completedToday,
    required this.earnedBadgeIds,
    required this.totalSessionsCompleted,
    required this.bestSambungAyatScore,
    required this.bestTebakSurahScore,
    required this.bestPuzzleAyatScore,
    this.bestStreakDays = 0,
    this.totalStarsEarned = 0,
    this.miniGamesPlayedCount = 0,
    this.perfectQuizzesCount = 0,
    this.ngajiEvaluationsCount = 0,
    this.murottalSessionsCount = 0,
    this.purchasedAvatarItemsCount = 0,
    this.completedLafalIds = const <String>{},
    this.lastCompletedDateIso,
    this.usedFreezeToday = false,
    this.dailyTargetActivities = 3,
    this.todayCompletedActivities = 0,
    this.todayActivityDateIso,
    this.dailyTargetBonusClaimedToday = false,
    this.todayDidMushafOrNgaji = false,
    this.todayDidDua = false,
    this.todayDidGame = false,
    this.rewardedAyahKeys = const <String>{},
    this.rewardedDuaIds = const <String>{},
  });

  final int streakDays;
  final int stars;
  final int coins;
  final int streakFreezeCount;
  final bool completedToday;
  final Set<String> earnedBadgeIds;
  final int totalSessionsCompleted;
  final int bestSambungAyatScore;
  final int bestTebakSurahScore;
  final int bestPuzzleAyatScore;

  // Metrik progres kumulatif untuk sistem 50 Pencapaian & 50 Bingkai Profil
  final int bestStreakDays;
  final int totalStarsEarned;
  final int miniGamesPlayedCount;
  final int perfectQuizzesCount;
  final int ngajiEvaluationsCount;
  final int murottalSessionsCount;
  final int purchasedAvatarItemsCount;
  final Set<String> completedLafalIds;

  final String? lastCompletedDateIso;
  final bool usedFreezeToday;

  // Pelacak Target Harian & Proteksi Anti-Farming Bintang
  final int dailyTargetActivities;
  final int todayCompletedActivities;
  final String? todayActivityDateIso;
  final bool dailyTargetBonusClaimedToday;
  final bool todayDidMushafOrNgaji;
  final bool todayDidDua;
  final bool todayDidGame;
  final Set<String> rewardedAyahKeys;
  final Set<String> rewardedDuaIds;

  bool get hasStreakFreeze => streakFreezeCount > 0;

  int get lifetimeStars => math.max(totalStarsEarned, stars);

  int get maxStreakReached => math.max(bestStreakDays, streakDays);

  double get dailyTargetProgressRatio {
    if (dailyTargetActivities <= 0) return 1.0;
    return (todayCompletedActivities / dailyTargetActivities).clamp(0.0, 1.0);
  }

  bool get isDailyTargetReached =>
      todayCompletedActivities >= dailyTargetActivities;

  factory GamificationState.initial() {
    return const GamificationState(
      streakDays: 0,
      stars: 0,
      coins: 0,
      streakFreezeCount: 0,
      completedToday: false,
      earnedBadgeIds: <String>{},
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
    Set<String>? earnedBadgeIds,
    int? totalSessionsCompleted,
    int? bestSambungAyatScore,
    int? bestTebakSurahScore,
    int? bestPuzzleAyatScore,
    int? bestStreakDays,
    int? totalStarsEarned,
    int? miniGamesPlayedCount,
    int? perfectQuizzesCount,
    int? ngajiEvaluationsCount,
    int? murottalSessionsCount,
    int? purchasedAvatarItemsCount,
    Set<String>? completedLafalIds,
    String? lastCompletedDateIso,
    bool? usedFreezeToday,
    int? dailyTargetActivities,
    int? todayCompletedActivities,
    String? todayActivityDateIso,
    bool? dailyTargetBonusClaimedToday,
    bool? todayDidMushafOrNgaji,
    bool? todayDidDua,
    bool? todayDidGame,
    Set<String>? rewardedAyahKeys,
    Set<String>? rewardedDuaIds,
  }) {
    return GamificationState(
      streakDays: streakDays ?? this.streakDays,
      stars: stars ?? this.stars,
      coins: coins ?? this.coins,
      streakFreezeCount: streakFreezeCount ?? this.streakFreezeCount,
      completedToday: completedToday ?? this.completedToday,
      earnedBadgeIds: earnedBadgeIds ?? this.earnedBadgeIds,
      totalSessionsCompleted:
          totalSessionsCompleted ?? this.totalSessionsCompleted,
      bestSambungAyatScore: bestSambungAyatScore ?? this.bestSambungAyatScore,
      bestTebakSurahScore: bestTebakSurahScore ?? this.bestTebakSurahScore,
      bestPuzzleAyatScore: bestPuzzleAyatScore ?? this.bestPuzzleAyatScore,
      bestStreakDays: bestStreakDays ?? this.bestStreakDays,
      totalStarsEarned: totalStarsEarned ?? this.totalStarsEarned,
      miniGamesPlayedCount: miniGamesPlayedCount ?? this.miniGamesPlayedCount,
      perfectQuizzesCount: perfectQuizzesCount ?? this.perfectQuizzesCount,
      ngajiEvaluationsCount:
          ngajiEvaluationsCount ?? this.ngajiEvaluationsCount,
      murottalSessionsCount:
          murottalSessionsCount ?? this.murottalSessionsCount,
      purchasedAvatarItemsCount:
          purchasedAvatarItemsCount ?? this.purchasedAvatarItemsCount,
      completedLafalIds: completedLafalIds ?? this.completedLafalIds,
      lastCompletedDateIso: lastCompletedDateIso ?? this.lastCompletedDateIso,
      usedFreezeToday: usedFreezeToday ?? this.usedFreezeToday,
      dailyTargetActivities:
          dailyTargetActivities ?? this.dailyTargetActivities,
      todayCompletedActivities:
          todayCompletedActivities ?? this.todayCompletedActivities,
      todayActivityDateIso: todayActivityDateIso ?? this.todayActivityDateIso,
      dailyTargetBonusClaimedToday:
          dailyTargetBonusClaimedToday ?? this.dailyTargetBonusClaimedToday,
      todayDidMushafOrNgaji:
          todayDidMushafOrNgaji ?? this.todayDidMushafOrNgaji,
      todayDidDua: todayDidDua ?? this.todayDidDua,
      todayDidGame: todayDidGame ?? this.todayDidGame,
      rewardedAyahKeys: rewardedAyahKeys ?? this.rewardedAyahKeys,
      rewardedDuaIds: rewardedDuaIds ?? this.rewardedDuaIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'streakDays': streakDays,
      'stars': stars,
      'coins': coins,
      'streakFreezeCount': streakFreezeCount,
      'completedToday': completedToday,
      'earnedBadgeIds': earnedBadgeIds.toList(),
      'totalSessionsCompleted': totalSessionsCompleted,
      'bestSambungAyatScore': bestSambungAyatScore,
      'bestTebakSurahScore': bestTebakSurahScore,
      'bestPuzzleAyatScore': bestPuzzleAyatScore,
      'bestStreakDays': bestStreakDays,
      'totalStarsEarned': totalStarsEarned,
      'miniGamesPlayedCount': miniGamesPlayedCount,
      'perfectQuizzesCount': perfectQuizzesCount,
      'ngajiEvaluationsCount': ngajiEvaluationsCount,
      'murottalSessionsCount': murottalSessionsCount,
      'purchasedAvatarItemsCount': purchasedAvatarItemsCount,
      'completedLafalIds': completedLafalIds.toList(),
      'lastCompletedDateIso': lastCompletedDateIso,
      'usedFreezeToday': usedFreezeToday,
      'dailyTargetActivities': dailyTargetActivities,
      'todayCompletedActivities': todayCompletedActivities,
      'todayActivityDateIso': todayActivityDateIso,
      'dailyTargetBonusClaimedToday': dailyTargetBonusClaimedToday,
      'todayDidMushafOrNgaji': todayDidMushafOrNgaji,
      'todayDidDua': todayDidDua,
      'todayDidGame': todayDidGame,
      'rewardedAyahKeys': rewardedAyahKeys.toList(),
      'rewardedDuaIds': rewardedDuaIds.toList(),
    };
  }

  factory GamificationState.fromJson(Map<String, dynamic> json) {
    final initial = GamificationState.initial();
    final loadedStars = (json['stars'] as int?) ?? initial.stars;
    final loadedStreak = (json['streakDays'] as int?) ?? initial.streakDays;
    return GamificationState(
      streakDays: loadedStreak,
      stars: loadedStars,
      coins: (json['coins'] as int?) ?? initial.coins,
      streakFreezeCount:
          (json['streakFreezeCount'] as int?) ?? initial.streakFreezeCount,
      completedToday: (json['completedToday'] as bool?) ?? false,
      earnedBadgeIds: {
        ...((json['earnedBadgeIds'] as List<dynamic>?)?.cast<String>() ??
            const <String>[]),
      },
      totalSessionsCompleted: (json['totalSessionsCompleted'] as int?) ?? 0,
      bestSambungAyatScore: (json['bestSambungAyatScore'] as int?) ?? 0,
      bestTebakSurahScore: (json['bestTebakSurahScore'] as int?) ?? 0,
      bestPuzzleAyatScore: (json['bestPuzzleAyatScore'] as int?) ?? 0,
      bestStreakDays: math.max(
        loadedStreak,
        (json['bestStreakDays'] as int?) ?? 0,
      ),
      totalStarsEarned: math.max(
        loadedStars,
        (json['totalStarsEarned'] as int?) ?? 0,
      ),
      miniGamesPlayedCount: (json['miniGamesPlayedCount'] as int?) ?? 0,
      perfectQuizzesCount: (json['perfectQuizzesCount'] as int?) ?? 0,
      ngajiEvaluationsCount: (json['ngajiEvaluationsCount'] as int?) ?? 0,
      murottalSessionsCount: (json['murottalSessionsCount'] as int?) ?? 0,
      purchasedAvatarItemsCount:
          (json['purchasedAvatarItemsCount'] as int?) ?? 0,
      completedLafalIds: {
        ...((json['completedLafalIds'] as List<dynamic>?)?.cast<String>() ??
            const <String>[]),
      },
      lastCompletedDateIso: json['lastCompletedDateIso'] as String?,
      usedFreezeToday: (json['usedFreezeToday'] as bool?) ?? false,
      dailyTargetActivities: (json['dailyTargetActivities'] as int?) ?? 3,
      todayCompletedActivities: (json['todayCompletedActivities'] as int?) ?? 0,
      todayActivityDateIso: json['todayActivityDateIso'] as String?,
      dailyTargetBonusClaimedToday:
          (json['dailyTargetBonusClaimedToday'] as bool?) ?? false,
      todayDidMushafOrNgaji:
          (json['todayDidMushafOrNgaji'] as bool?) ?? false,
      todayDidDua: (json['todayDidDua'] as bool?) ?? false,
      todayDidGame: (json['todayDidGame'] as bool?) ?? false,
      rewardedAyahKeys: {
        ...((json['rewardedAyahKeys'] as List<dynamic>?)?.cast<String>() ??
            const <String>[]),
      },
      rewardedDuaIds: {
        ...((json['rewardedDuaIds'] as List<dynamic>?)?.cast<String>() ??
            const <String>[]),
      },
    );
  }
}
