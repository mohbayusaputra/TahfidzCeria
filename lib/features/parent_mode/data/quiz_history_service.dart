import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Catatan satu sesi permainan kuis anak untuk dipantau di Mode Orang Tua (Fase 6A).
@immutable
class QuizHistoryEntry {
  const QuizHistoryEntry({
    required this.gameId,
    required this.gameTitle,
    required this.correctCount,
    required this.totalQuestions,
    required this.scorePercent,
    required this.earnedStars,
    required this.isDailyChallenge,
    required this.playedAtIso,
  });

  final String gameId;
  final String gameTitle;
  final int correctCount;
  final int totalQuestions;
  final int scorePercent;
  final int earnedStars;
  final bool isDailyChallenge;
  final String playedAtIso;

  Map<String, dynamic> toJson() => {
    'gameId': gameId,
    'gameTitle': gameTitle,
    'correctCount': correctCount,
    'totalQuestions': totalQuestions,
    'scorePercent': scorePercent,
    'earnedStars': earnedStars,
    'isDailyChallenge': isDailyChallenge,
    'playedAtIso': playedAtIso,
  };

  factory QuizHistoryEntry.fromJson(Map<String, dynamic> json) {
    return QuizHistoryEntry(
      gameId: (json['gameId'] as String?) ?? 'sambung_ayat',
      gameTitle: (json['gameTitle'] as String?) ?? 'Mini-Game',
      correctCount: (json['correctCount'] as int?) ?? 0,
      totalQuestions: (json['totalQuestions'] as int?) ?? 5,
      scorePercent: (json['scorePercent'] as int?) ?? 0,
      earnedStars: (json['earnedStars'] as int?) ?? 5,
      isDailyChallenge: (json['isDailyChallenge'] as bool?) ?? false,
      playedAtIso: (json['playedAtIso'] as String?) ?? '',
    );
  }
}

final quizHistoryServiceProvider = Provider<QuizHistoryService>(
  (ref) => const QuizHistoryService(),
);

/// Penyimpanan offline riwayat kuis Mini-Games anak (maksimal 25 sesi terbaru).
class QuizHistoryService {
  static const String storageKey = 'hafidz_ceria_quiz_history_v6a';
  static const int maxEntries = 25;

  const QuizHistoryService();

  Future<List<QuizHistoryEntry>> loadEntries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => QuizHistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> appendEntry(QuizHistoryEntry entry) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = await loadEntries();
      final updated = <QuizHistoryEntry>[entry, ...existing]
          .take(maxEntries)
          .toList();
      await prefs.setString(
        storageKey,
        jsonEncode(updated.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }
}
