import 'package:flutter/widgets.dart';

/// Aturan wajib Curved-Screen Safe Layout (PRD Bab 4.2).
///
/// Dirancang khusus untuk mencegah distorsi teks/tombol di area tepi layar
/// lengkung (quad-curve display seperti Oppo Reno 12 5G) serta menghindari
/// bentrokan dengan gesture back sistem Android / ColorOS.
abstract final class CurvedSafePadding {
  /// Padding horizontal minimum wajib (20.0 dp) untuk seluruh kontainer utama,
  /// header, kartu menu, dan tombol interaktif.
  static const double horizontalMin = 20.0;

  /// Padding vertikal standar halaman agar konten memiliki ruang napas nyaman.
  static const double verticalStandard = 16.0;

  /// Margin ekstra zona datar (Flat Zone 12–16 dp) khusus tampilan Mushaf 15 baris
  /// pada Fase 2 agar huruf Arab paling tepi tetap berada di permukaan datar layar.
  static const double mushafFlatZoneHorizontal = 16.0;

  /// Ukuran minimum area sentuh ramah anak (48x48 dp — PRD Bab 4.1).
  static const double minTouchTarget = 48.0;

  /// Radius sudut kartu membulat besar (20–24 dp — PRD Bab 4.1).
  static const double cardRadiusLarge = 24.0;
  static const double cardRadiusMedium = 20.0;

  /// EdgeInsets siap pakai untuk kontainer halaman standar.
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: horizontalMin,
    vertical: verticalStandard,
  );

  /// EdgeInsets horizontal minimum wajib (20.0 dp kiri & kanan).
  static const EdgeInsets horizontalOnly = EdgeInsets.symmetric(
    horizontal: horizontalMin,
  );
}
