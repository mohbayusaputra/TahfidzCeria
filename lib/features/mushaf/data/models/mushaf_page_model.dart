import 'package:flutter/foundation.dart';
import 'ayah_hotspot_model.dart';
import 'quran_page_model.dart';

/// Status ketersediaan halaman Mushaf (Fase 7: seluruh 604 halaman offline).
enum MushafPageAvailability {
  /// Terbundel langsung di dalam APK (`assets/quran/pages`).
  bundledOffline,

  /// Data halaman sedang dimuat dari aset.
  loading,
}

/// Representasi satu halaman Mushaf 15 Baris (indeks 1–604).
@immutable
class MushafPageData {
  const MushafPageData({
    required this.pageNumber,
    required this.juzNumber,
    required this.surahNameLatin,
    required this.surahNameArabic,
    required this.availability,
    this.quran,
    this.hotspots = const [],
  }) : assert(
         pageNumber >= 1 && pageNumber <= 604,
         'Indeks halaman Mushaf wajib berada dalam rentang 1–604.',
       );

  final int pageNumber;
  final int juzNumber;
  final String surahNameLatin;
  final String surahNameArabic;
  final MushafPageAvailability availability;
  final QuranPage? quran;
  final List<AyahHotspot> hotspots;

  bool get isReadyOffline =>
      availability == MushafPageAvailability.bundledOffline && quran != null;

  /// Placeholder saat data halaman belum selesai dimuat.
  factory MushafPageData.loading(int pageNumber, int juz) {
    return MushafPageData(
      pageNumber: pageNumber,
      juzNumber: juz,
      surahNameLatin: 'Memuat halaman $pageNumber...',
      surahNameArabic: '',
      availability: MushafPageAvailability.loading,
    );
  }
}
