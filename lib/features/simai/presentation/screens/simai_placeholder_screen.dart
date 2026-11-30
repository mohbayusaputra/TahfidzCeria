import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/feature_placeholder_screen.dart';

class SimaiPlaceholderScreen extends StatelessWidget {
  const SimaiPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderScreen(
      title: 'Mode Dengarkan (Sima\'i)',
      subtitle:
          'Pilih target hafalanmu dan dengarkan murottal qari anak secara berulang dengan timer otomatis!',
      phaseBadge: 'Disiapkan untuk Fase Berikutnya',
      icon: Icons.headphones_rounded,
      accentColor: AppColors.accent,
      highlights: [
        'Target fleksibel: Per Ayat, Setengah Halaman, atau 1 Halaman Penuh',
        'Pilihan durasi Sima\'i Timer: 5, 10, 15, atau 30 menit',
        'Lanjut uji hafalan otomatis & raih hadiah Bintang!',
      ],
    );
  }
}
