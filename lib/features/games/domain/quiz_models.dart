import 'package:flutter/foundation.dart';

/// Label sumber soal murajaah pada Mini-Games (Fase 5A).
abstract final class MemorizationQuizBadges {
  static const String today = 'Murajaah Hafalan Hari Ini 🌟';
  static const String history = 'Dari Riwayat Hafalanmu ✓';
}

/// Soal Mini-Game 1: Sambung Ayat (PRD Bab 3.6 & Fase 5A).
@immutable
class SambungAyatQuestion {
  const SambungAyatQuestion({
    required this.surahNumber,
    required this.surahName,
    required this.promptAyahNumber,
    required this.promptArabic,
    required this.optionsArabic,
    required this.correctIndex,
    this.sourceBadge,
  });

  final int surahNumber;
  final String surahName;
  final int promptAyahNumber;
  final String promptArabic;
  final List<String> optionsArabic;
  final int correctIndex;

  /// Label penanda jika soal diambil dari hafalan hari ini atau riwayat hafalan.
  final String? sourceBadge;
}

/// Soal Mini-Game 2: Tebak Nama Surah (PRD Bab 3.6 & Fase 5A).
@immutable
class TebakSurahQuestion {
  const TebakSurahQuestion({
    required this.surahNumber,
    required this.ayahNumber,
    required this.clueArabic,
    required this.optionsSurahNames,
    required this.correctIndex,
    this.sourceBadge,
  });

  final int surahNumber;
  final int ayahNumber;
  final String clueArabic;
  final List<String> optionsSurahNames;
  final int correctIndex;

  /// Label penanda jika soal diambil dari hafalan hari ini atau riwayat hafalan.
  final String? sourceBadge;
}

/// Soal Mini-Game 3: Susun Puzzle Ayat dalam urutan RTL (PRD Bab 3.6 & Fase 5A).
@immutable
class PuzzleAyatQuestion {
  const PuzzleAyatQuestion({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.orderedTokens,
    required this.scrambledTokenOrder,
    this.sourceBadge,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;

  /// Urutan kata/frasa yang benar sesuai bacaan Arab (indeks 0 = kata pertama di kanan).
  final List<String> orderedTokens;

  /// Daftar indeks ke `orderedTokens` yang sudah diacak untuk ditampilkan sebagai balok.
  final List<int> scrambledTokenOrder;

  /// Label penanda jika soal diambil dari hafalan hari ini atau riwayat hafalan.
  final String? sourceBadge;

  String get fullArabic => orderedTokens.join(' ');
}
