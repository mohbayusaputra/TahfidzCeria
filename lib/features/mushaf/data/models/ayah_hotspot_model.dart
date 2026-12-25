import 'dart:ui';
import 'package:flutter/foundation.dart';

/// Koordinat kotak ternormalisasi (0.0–1.0) relatif terhadap ukuran gambar Mushaf.
@immutable
class NormalizedRect {
  const NormalizedRect({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;

  /// Kotak kosong (hotspot berbasis teks tidak memakai koordinat gambar).
  static const NormalizedRect zero = NormalizedRect(
    left: 0,
    top: 0,
    right: 0,
    bottom: 0,
  );

  factory NormalizedRect.fromJson(Map<String, dynamic> json) {
    return NormalizedRect(
      left: (json['left'] as num).toDouble(),
      top: (json['top'] as num).toDouble(),
      right: (json['right'] as num).toDouble(),
      bottom: (json['bottom'] as num).toDouble(),
    );
  }

  Rect toRect(Size canvasSize) {
    return Rect.fromLTRB(
      left * canvasSize.width,
      top * canvasSize.height,
      right * canvasSize.width,
      bottom * canvasSize.height,
    );
  }
}

/// Titik interaktif ayat pada halaman Mushaf 15 Baris (Tap-to-Play & Tutup Ayat).
@immutable
class AyahHotspot {
  const AyahHotspot({
    required this.id,
    required this.surahNumber,
    required this.surahNameLatin,
    required this.ayahNumber,
    required this.lineNumber,
    required this.arabicSnippet,
    required this.box,
    required this.badgeBox,
  });

  final String id;
  final int surahNumber;
  final String surahNameLatin;
  final int ayahNumber;
  final int lineNumber;
  final String arabicSnippet;
  final NormalizedRect box;
  final NormalizedRect badgeBox;

  /// Kunci unik ayat lintas halaman, contoh: `112:1`.
  String get ayahKey => '$surahNumber:$ayahNumber';

  factory AyahHotspot.fromJson(Map<String, dynamic> json) {
    return AyahHotspot(
      id: json['id'] as String,
      surahNumber: json['surahNumber'] as int,
      surahNameLatin: json['surahNameLatin'] as String,
      ayahNumber: json['ayahNumber'] as int,
      lineNumber: json['lineNumber'] as int,
      arabicSnippet: (json['arabicSnippet'] as String?) ?? '',
      box: NormalizedRect.fromJson(json['box'] as Map<String, dynamic>),
      badgeBox: NormalizedRect.fromJson(
        json['badgeBox'] as Map<String, dynamic>,
      ),
    );
  }
}
