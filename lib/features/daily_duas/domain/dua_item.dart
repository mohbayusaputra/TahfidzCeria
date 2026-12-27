import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Kategori visual 3D pengelompokan 100 Doa Harian Anak (Fase 6B).
enum DuaCategory {
  all(
    'Semua 100 Doa',
    'Seluruh koleksi doa harian lengkap',
    'assets/images/illus_doa_anak.png',
    Icons.grid_view_rounded,
    AppColors.primary,
  ),
  studyAndHeart(
    'Belajar & Hati',
    'Ilmu bermanfaat & kelapangan hati',
    'assets/images/doa_categories/cat_study.png',
    Icons.auto_stories_rounded,
    AppColors.purplePlayful,
  ),
  sleepAndWake(
    'Tidur & Bangun',
    'Doa malam tenang & pagi bersemangat',
    'assets/images/doa_categories/cat_sleep.png',
    Icons.nights_stay_rounded,
    Color(0xFF1D4ED8),
  ),
  eatAndDrink(
    'Makan & Minum',
    'Adab & syukur nikmat hidangan halal',
    'assets/images/doa_categories/cat_eat.png',
    Icons.restaurant_rounded,
    AppColors.accent,
  ),
  homeAndDress(
    'Rumah & Pakaian',
    'Aktivitas harian keluar-masuk rumah',
    'assets/images/doa_categories/cat_home.png',
    Icons.home_rounded,
    Color(0xFF0D9488),
  ),
  mosqueAndDaily(
    'Masjid & Ibadah',
    'Wudhu, adzan, masjid & bacaan sholat',
    'assets/images/doa_categories/cat_mosque.png',
    Icons.mosque_rounded,
    AppColors.primaryDark,
  ),
  familyAndManners(
    'Keluarga & Adab',
    'Sayang orang tua, teman & akhlak mulia',
    'assets/images/doa_categories/cat_family.png',
    Icons.favorite_rounded,
    Color(0xFFE11D48),
  ),
  travelAndNature(
    'Perjalanan & Alam',
    'Naik kendaraan, turun hujan & alam',
    'assets/images/doa_categories/cat_nature.png',
    Icons.wb_sunny_rounded,
    Color(0xFFD97706),
  ),
  protectionAndDhikr(
    'Perlindungan & Dzikir',
    'Penjagaan diri pagi, petang & kesehatan',
    'assets/images/doa_categories/cat_shield.png',
    Icons.shield_rounded,
    Color(0xFF4F46E5),
  );

  const DuaCategory(
    this.label,
    this.shortSubtitle,
    this.category3dAsset,
    this.icon,
    this.color,
  );

  final String label;
  final String shortSubtitle;
  final String category3dAsset;
  final IconData icon;
  final Color color;

  static List<DuaCategory> get visualGridCategories =>
      values.where((c) => c != DuaCategory.all).toList(growable: false);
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
/// bacaan Latin, arti Bahasa Indonesia ramah anak, dan path asset MP3 terstruktur.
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
    this.ttsArabicOverride,
  });

  final String id;
  final int number;
  final String title;
  final DuaCategory category;
  final String arabicText;
  final String latinText;
  final String meaningId;
  final String sourceNote;
  final String? ttsArabicOverride;

  /// Path asset lokal terstruktur: `assets/audio/duas/<id>.mp3`.
  String get audioAsset => 'assets/audio/duas/$id.mp3';

  /// Teks Arab berharakat akurat khusus pelafalan TTS Arab:
  /// memperluas notasi `(٣x)` menjadi 3x pengulangan kalimat doa dan menghapus
  /// catatan keterangan dalam tanda kurung agar TTS membaca murni lafaz doa.
  String get ttsArabicText {
    final override = ttsArabicOverride;
    if (override != null && override.trim().isNotEmpty) {
      return override;
    }
    var cleaned = arabicText;
    // Perluas pola `<frasa> (٣x)` menjadi 3 kali pengulangan frasa tersebut.
    final repeatPattern = RegExp(r'^([^(]+?)\s*\([٣3]x\)\s*');
    final match = repeatPattern.firstMatch(cleaned);
    if (match != null) {
      final phrase = match.group(1)!.trim();
      final rest = cleaned.substring(match.end).trim();
      final repeated = '$phrase ، $phrase ، $phrase';
      cleaned = rest.isEmpty ? repeated : '$repeated ، $rest';
    }
    // Bersihkan keterangan dalam tanda kurung seperti (صُعُودًا) / (نُزُولًا).
    cleaned = cleaned.replaceAll(RegExp(r'\([^)]*\)'), '');
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();
    return cleaned;
  }
}
