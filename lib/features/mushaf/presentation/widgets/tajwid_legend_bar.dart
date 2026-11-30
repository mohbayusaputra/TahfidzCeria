import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/arabic_tajwid_analyzer.dart';

/// Bar legenda warna Tajwid singkat di atas halaman Mushaf saat fitur
/// Tajwid Warna diaktifkan. Setiap pil warna bisa diketuk untuk info ramah anak.
class TajwidLegendBar extends StatelessWidget {
  const TajwidLegendBar({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final items = <_LegendItem>[
      _LegendItem(
        label: 'Ghunnah',
        color: isDark
            ? ArabicTajwidAnalyzer.darkGhunnah
            : ArabicTajwidAnalyzer.lightGhunnah,
        detail:
            'Ghunnah (Oranye): Huruf Nun/Mim bertasydid (نّ / مّ) dibaca mendengung halus di hidung selama 2 ketukan.',
      ),
      _LegendItem(
        label: 'Ikhfa/Idgham',
        color: isDark
            ? ArabicTajwidAnalyzer.darkIkhfaIdgham
            : ArabicTajwidAnalyzer.lightIkhfaIdgham,
        detail:
            'Ikhfa\' & Idgham (Hijau): Nun sukun/tanwin atau Mim sukun yang dibaca samar atau melebur dengan dengung lembut.',
      ),
      _LegendItem(
        label: 'Qalqalah',
        color: isDark
            ? ArabicTajwidAnalyzer.darkQalqalah
            : ArabicTajwidAnalyzer.lightQalqalah,
        detail:
            'Qalqalah (Biru Toska): Huruf BaJuDiThoQo (ب ج د ط ق) sukun atau di akhir ayat dibaca memantul jelas.',
      ),
      _LegendItem(
        label: 'Mad Panjang',
        color: isDark
            ? ArabicTajwidAnalyzer.darkMad
            : ArabicTajwidAnalyzer.lightMad,
        detail:
            'Mad Panjang (Ungu): Bacaan yang dipanjangkan 2 hingga 5 ketukan rata.',
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF252838) : AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF3A3F54) : AppColors.cardBorder,
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AppColors.textPrimary,
                        duration: const Duration(seconds: 3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        content: Text(item.detail),
                      ),
                    );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: item.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        item.label,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _LegendItem {
  const _LegendItem({
    required this.label,
    required this.color,
    required this.detail,
  });

  final String label;
  final Color color;
  final String detail;
}
