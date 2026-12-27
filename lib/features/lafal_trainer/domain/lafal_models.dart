import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Tiga jenjang latihan bertahap di Studio Lafal Ceria (UI Orisinal TahfidzCeria).
enum LafalStageLevel {
  hurufMakhraj(
    id: 'huruf',
    shortLabel: 'Huruf',
    fullTitle: 'Huruf & Makhraj',
    icon: Icons.abc_rounded,
    accentColor: AppColors.primaryDark,
  ),
  potonganKata(
    id: 'kata',
    shortLabel: 'Kata',
    fullTitle: 'Potongan Kata Tajwid',
    icon: Icons.spellcheck_rounded,
    accentColor: AppColors.accentDark,
  ),
  ayatPendek(
    id: 'ayat',
    shortLabel: 'Ayat',
    fullTitle: 'Ayat Pendek Tartil',
    icon: Icons.auto_stories_rounded,
    accentColor: AppColors.purplePlayful,
  );

  const LafalStageLevel({
    required this.id,
    required this.shortLabel,
    required this.fullTitle,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String shortLabel;
  final String fullTitle;
  final IconData icon;
  final Color accentColor;
}

/// Zona keluarnya bunyi huruf (Makharijul Huruf) dalam bahasa ramah anak SD.
enum MakhrajArticulationZone {
  tenggorokan('Tenggorokan', Color(0xFF0D9488)),
  pangkalLidah('Pangkal Lidah', Color(0xFF7C3AED)),
  tengahLidah('Tengah Lidah', Color(0xFF2563EB)),
  ujungLidah('Ujung Lidah & Gigi', Color(0xFFD97706)),
  bibirDanHidung('Dua Bibir & Dengung', Color(0xFFE11D48));

  const MakhrajArticulationZone(this.label, this.color);
  final String label;
  final Color color;
}

/// Satu kartu materi latihan pelafalan interaktif.
@immutable
class LafalPracticeCard {
  const LafalPracticeCard({
    required this.id,
    required this.level,
    required this.title,
    required this.tokens,
    required this.latinGuide,
    required this.makhrajZone,
    required this.tajwidFocusLabel,
    required this.coachTip,
    required this.expectedMinMs,
    required this.expectedMaxMs,
    required this.sampleSurahNumber,
    required this.sampleAyahNumber,
    required this.rewardStars,
    this.ttsArabicOverride,
  });

  final String id;
  final LafalStageLevel level;
  final String title;
  final List<String> tokens;
  final String latinGuide;
  final MakhrajArticulationZone makhrajZone;
  final String tajwidFocusLabel;
  final String coachTip;
  final int expectedMinMs;
  final int expectedMaxMs;
  final int sampleSurahNumber;
  final int sampleAyahNumber;
  final int rewardStars;
  final String? ttsArabicOverride;

  /// Path asset lokal terstruktur: `assets/audio/lafal/<id>.mp3`.
  String get audioAsset => 'assets/audio/lafal/$id.mp3';

  String get fullArabic => tokens.join(' ');

  /// Teks Arab berharakat akurat untuk fallback TTS Arab:
  /// pada jenjang Huruf & Makhraj diberi jeda koma Arab (`،`) antar huruf
  /// agar setiap huruf berharakat dilafalkan terpisah dengan jelas.
  String get ttsArabicText {
    final override = ttsArabicOverride;
    if (override != null && override.trim().isNotEmpty) {
      return override;
    }
    if (level == LafalStageLevel.hurufMakhraj) {
      return tokens.join(' ، ');
    }
    return tokens.join(' ');
  }
}

/// Hasil evaluasi visual & diagnostik sesaat setelah anak mengucapkan materi.
@immutable
class LafalFeedbackResult {
  const LafalFeedbackResult({
    required this.score,
    required this.isPassed,
    required this.makhrajAccurate,
    required this.tajwidRhythmAccurate,
    required this.makhrajStatusText,
    required this.tajwidStatusText,
    required this.tokenPassFlags,
    required this.headline,
    required this.coachingNote,
    required this.newlyAwardedStars,
  });

  final int score;
  final bool isPassed;
  final bool makhrajAccurate;
  final bool tajwidRhythmAccurate;
  final String makhrajStatusText;
  final String tajwidStatusText;
  final List<bool> tokenPassFlags;
  final String headline;
  final String coachingNote;
  final int newlyAwardedStars;
}
