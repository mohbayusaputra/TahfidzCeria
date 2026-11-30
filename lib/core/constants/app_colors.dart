import 'package:flutter/material.dart';

/// Palet warna resmi Design System ramah anak HafidzCeria (PRD Bab 4.1 & 3.4).
abstract final class AppColors {
  // === Palet Utama Design System Anak ===
  /// Background Utama: Cream lembut (#FFFDF5) — hangat dan ramah mata anak.
  static const Color background = Color(0xFFFFFDF5);

  /// Primary: Hijau Mint (#2EC4B6) — segar, menenangkan, tombol aksi utama.
  static const Color primary = Color(0xFF2EC4B6);
  static const Color primaryDark = Color(0xFF1F9E92);
  static const Color primarySoft = Color(0xFFE4F9F6);

  /// Secondary: Kuning Hangat (#FFBF69) — ceria, aksen bintang & kartu sekunder.
  static const Color secondary = Color(0xFFFFBF69);
  static const Color secondarySoft = Color(0xFFFFF3DF);

  /// Accent: Oranye Ceria (#FF9F1C) — energi, CTA penting, api streak.
  static const Color accent = Color(0xFFFF9F1C);
  static const Color accentDark = Color(0xFFE08300);
  static const Color accentSoft = Color(0xFFFFEED2);

  /// Teks Utama: Biru Gelap Lembut (#2B2D42) — kontras jelas tanpa hitam pekat.
  static const Color textPrimary = Color(0xFF2B2D42);
  static const Color textSecondary = Color(0xFF5C607E);
  static const Color textOnColor = Color(0xFFFFFFFF);

  // === Warna Kartu & Semantik Pendukung ===
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFF0EAD8);

  /// Aksen khusus gamifikasi & kartu menu tambahan.
  static const Color streakFlame = Color(0xFFFF6B35);
  static const Color streakFreezeIce = Color(0xFF4EA8DE);
  static const Color starGold = Color(0xFFFFB703);
  static const Color purplePlayful = Color(0xFF8367C7);
  static const Color purpleSoft = Color(0xFFF1ECFA);
  static const Color coralReminder = Color(0xFFFF758F);
  static const Color coralSoft = Color(0xFFFFEBF0);
  static const Color success = Color(0xFF2EC4B6);

  // === Tema Kertas Mushaf (PRD Bab 3.4 — disiapkan konsisten sejak Fase 1) ===
  static const Color mushafPaperWhite = Color(0xFFFFFFFF);
  static const Color mushafPaperSepia = Color(0xFFFBF4E4);
  static const Color mushafPaperNight = Color(0xFF1E202B);
}
