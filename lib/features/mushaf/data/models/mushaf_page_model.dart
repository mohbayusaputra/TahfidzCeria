import 'package:flutter/foundation.dart';
import 'ayah_hotspot_model.dart';

/// Status ketersediaan halaman Mushaf untuk skalabilitas penuh 1–604 (PRD Bab 2).
enum MushafPageAvailability {
  /// Terbundel langsung di dalam APK (MVP Juz 30: Halaman 582–604).
  bundledOffline,

  /// Diunduh secara lokal ke penyimpanan perangkat (siap ekspansi Juz 1–29).
  downloadedLocal,

  /// Belum diunduh (tersedia via on-demand download di masa depan).
  availableOnDemand,
}

/// Representasi satu halaman Mushaf 15 Baris Standar Indonesia (indeks 1–604).
@immutable
class MushafPageData {
  const MushafPageData({
    required this.pageNumber,
    required this.juzNumber,
    required this.surahNameLatin,
    required this.surahNameArabic,
    required this.availability,
    this.imageAsset,
    this.localFilePath,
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
  final String? imageAsset;
  final String? localFilePath;
  final List<AyahHotspot> hotspots;

  bool get isReadyOffline =>
      availability == MushafPageAvailability.bundledOffline ||
      availability == MushafPageAvailability.downloadedLocal;

  factory MushafPageData.fromBundledJson(Map<String, dynamic> json) {
    final rawHotspots = (json['hotspots'] as List<dynamic>? ?? const []);
    return MushafPageData(
      pageNumber: json['pageNumber'] as int,
      juzNumber: json['juzNumber'] as int,
      surahNameLatin: json['surahNameLatin'] as String,
      surahNameArabic: json['surahNameArabic'] as String,
      imageAsset: json['imageAsset'] as String?,
      availability: MushafPageAvailability.bundledOffline,
      hotspots: rawHotspots
          .map((item) => AyahHotspot.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  /// Placeholder terstruktur untuk halaman 1–581 (Juz 1–29) agar arsitektur
  /// mendukung penuh indeks 1–604 tanpa merombak struktur data.
  factory MushafPageData.onDemandPlaceholder(int pageNumber) {
    final estimatedJuz = (((pageNumber - 2) ~/ 20) + 1).clamp(1, 30);
    return MushafPageData(
      pageNumber: pageNumber,
      juzNumber: estimatedJuz,
      surahNameLatin: 'Juz $estimatedJuz (Unduh Sesuai Kebutuhan)',
      surahNameArabic: 'الجزء $estimatedJuz',
      availability: MushafPageAvailability.availableOnDemand,
    );
  }
}
