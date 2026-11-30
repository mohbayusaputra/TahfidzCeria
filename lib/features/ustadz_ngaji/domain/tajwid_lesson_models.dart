import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Kategori hukum Tajwid ramah anak dengan warna penanda khusus.
enum TajwidRuleType {
  normal(
    label: 'Bacaan Jelas (Izhar)',
    badgeColor: AppColors.textPrimary,
    softBg: Color(0xFFF3F4F6),
  ),
  qalqalah(
    label: 'Qalqalah (Memantul)',
    badgeColor: Color(0xFF0D9488),
    softBg: Color(0xFFCCFBF1),
  ),
  ghunnah(
    label: 'Ghunnah (Dengung 2 Harakat)',
    badgeColor: Color(0xFFEA580C),
    softBg: Color(0xFFFFEDD5),
  ),
  mad(
    label: 'Mad (Bacaan Panjang)',
    badgeColor: Color(0xFF7C3AED),
    softBg: Color(0xFFEDE9FE),
  ),
  lamJalalah(
    label: 'Lafadz Allah (Tafkhim/Tebal)',
    badgeColor: Color(0xFFB45309),
    softBg: Color(0xFFFEF3C7),
  );

  const TajwidRuleType({
    required this.label,
    required this.badgeColor,
    required this.softBg,
  });

  final String label;
  final Color badgeColor;
  final Color softBg;
}

/// Satu kata/potongan ayat beserta panduan hukum Tajwid & Makhrajul Huruf.
@immutable
class AnnotatedWord {
  const AnnotatedWord({
    required this.arabicWord,
    required this.latinReading,
    required this.tajwidRule,
    required this.tajwidTip,
    required this.makhrajLetter,
    required this.makhrajTip,
  });

  final String arabicWord;
  final String latinReading;
  final TajwidRuleType tajwidRule;
  final String tajwidTip;
  final String makhrajLetter;
  final String makhrajTip;
}

/// Kartu panduan Makhrajul Huruf ringkas untuk anak SD.
@immutable
class MakhrajGuideItem {
  const MakhrajGuideItem({
    required this.letterArabic,
    required this.letterName,
    required this.articulationPlace,
    required this.howToTip,
  });

  final String letterArabic;
  final String letterName;
  final String articulationPlace;
  final String howToTip;
}

/// Satu materi latihan Mode Ustadz & Mode Ngaji (Open Mic).
@immutable
class UstadzAyahLesson {
  const UstadzAyahLesson({
    required this.id,
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.fullArabic,
    required this.translationId,
    required this.expectedDurationMs,
    required this.words,
    required this.makhrajGuides,
  });

  final String id;
  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String fullArabic;
  final String translationId;
  final int expectedDurationMs;
  final List<AnnotatedWord> words;
  final List<MakhrajGuideItem> makhrajGuides;
}
