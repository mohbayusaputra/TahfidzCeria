import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/feature_placeholder_screen.dart';

class ParentModePlaceholderScreen extends StatelessWidget {
  const ParentModePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderScreen(
      title: 'Mode Orang Tua',
      subtitle:
          'Area khusus Ayah & Bunda (dilindungi PIN 4 digit) untuk memantau progres hafalan dan mengatur target harian ananda.',
      phaseBadge: 'Disiapkan untuk Fase Berikutnya',
      icon: Icons.verified_user_rounded,
      accentColor: AppColors.primaryDark,
      highlights: [
        'Kunci keamanan PIN 4 Digit ramah orang tua',
        'Ringkasan surah hafal, riwayat streak, dan skor kuis anak',
        'Pengaturan jadwal alarm murajaah & target harian',
      ],
    );
  }
}
