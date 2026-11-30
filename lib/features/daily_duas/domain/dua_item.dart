import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Kategori pengelompokan 100 Doa Harian Anak (Fase 5B).
enum DuaCategory {
  all('Semua', Icons.grid_view_rounded, AppColors.primary),
  studyAndHeart(
    'Belajar & Hati',
    Icons.auto_stories_rounded,
    AppColors.purplePlayful,
  ),
  sleepAndWake('Tidur & Bangun', Icons.nights_stay_rounded, Color(0xFF1D4ED8)),
  eatAndDrink('Makan & Minum', Icons.restaurant_rounded, AppColors.accent),
  homeAndDress(
    'Rumah & Pakaian',
    Icons.home_rounded,
    Color(0xFF0D9488),
  ),
  mosqueAndDaily('Masjid & Ibadah', Icons.mosque_rounded, AppColors.primaryDark),
  familyAndManners(
    'Keluarga & Adab',
    Icons.favorite_rounded,
    Color(0xFFE11D48),
  ),
  travelAndNature(
    'Perjalanan & Alam',
    Icons.wb_sunny_rounded,
    Color(0xFFD97706),
  ),
  protectionAndDhikr(
    'Perlindungan & Dzikir',
    Icons.shield_rounded,
    Color(0xFF4F46E5),
  );

  const DuaCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// Filter status hafalan pada daftar 100 Doa Harian.
enum DuaMemorizationFilter {
  all('Semua'),
  unmemorized('Belum Hafal'),
  memorized('Sudah Hafal ✓');

  const DuaMemorizationFilter(this.label);
  final String label;
}

/// Representasi satu Doa Harian Anak lengkap dengan teks Arab berharakat,
/// bacaan Latin, arti Bahasa Indonesia ramah anak, dan penanda audio offline.
@immutable
class DuaItem {
  const DuaItem({
    required this.id,
    required this.number,
    required this.title,
    required this.category,
    required this.arabicText,
    required this.latinText,
    required this.meaningId,
    required this.sourceNote,
    this.audioAsset = '',
  });

  final String id;
  final int number;
  final String title;
  final DuaCategory category;
  final String arabicText;
  final String latinText;
  final String meaningId;
  final String sourceNote;
  final String audioAsset;

  /// Menandakan apakah doa ini memiliki rekaman MP3 suara khusus offline.
  bool get hasDedicatedAudio => audioAsset.startsWith('assets/audio/duas/');
}
