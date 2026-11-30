import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/feature_placeholder_screen.dart';

class MushafPlaceholderScreen extends StatelessWidget {
  const MushafPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderScreen(
      title: 'Mushaf 15 Baris (Juz 30)',
      subtitle:
          'Mushaf Ayat Pojok standar Indonesia (Halaman 582–604) dengan animasi balik halaman 3D RTL & ketuk ayat untuk dengar murottal.',
      phaseBadge: 'Disiapkan untuk Fase 2',
      icon: Icons.menu_book_rounded,
      accentColor: AppColors.primary,
      highlights: [
        'Mode 1 Halaman (Portrait) & 2 Halaman Terbuka (Landscape RTL)',
        'Mode Tutup Ayat dengan stiker awan & Rekam Suara Sendiri',
        '3 Tema Kertas: Putih Bersih, Krem/Sepia, dan Mode Malam',
      ],
    );
  }
}
