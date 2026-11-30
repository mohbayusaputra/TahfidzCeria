import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../data/models/mushaf_page_model.dart';
import '../../domain/mushaf_session_state.dart';

/// Toolbar atas layar Mushaf 15 Baris (Fase 5A):
/// Navigasi kembali, pemilih cepat Surah/Halaman Juz 30, tombol Tajwid Warna,
/// tombol Mode Tutup Ayat, dan tombol pengaturan Tema Kertas / Qari / Page-Curl.
class MushafTopToolbar extends StatelessWidget {
  const MushafTopToolbar({
    super.key,
    required this.pageData,
    required this.isLandscape,
    required this.paperTheme,
    required this.tajwidColorMode,
    required this.hideVersesMode,
    required this.hasPeekedVerses,
    required this.onToggleTajwidColor,
    required this.onToggleHideVerses,
    required this.onCloseAllPeeked,
    required this.onOpenPageJumpPicker,
    required this.onOpenDisplaySettings,
  });

  final MushafPageData pageData;
  final bool isLandscape;
  final MushafPaperTheme paperTheme;
  final bool tajwidColorMode;
  final bool hideVersesMode;
  final bool hasPeekedVerses;
  final VoidCallback onToggleTajwidColor;
  final VoidCallback onToggleHideVerses;
  final VoidCallback onCloseAllPeeked;
  final VoidCallback onOpenPageJumpPicker;
  final VoidCallback onOpenDisplaySettings;

  @override
  Widget build(BuildContext context) {
    final isDark = paperTheme.isDark;
    final cardBg = isDark ? const Color(0xFF282B3A) : AppColors.surfaceCard;
    final fgColor = isDark ? Colors.white : AppColors.textPrimary;
    final borderColor = isDark ? const Color(0xFF3A3F54) : AppColors.cardBorder;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 0) {
          return const SizedBox.shrink();
        }
        final showCloudLabel =
            constraints.maxWidth >= 420 && !hasPeekedVerses;
        final showTajwidLabel = constraints.maxWidth >= 460;

        return Row(
          children: [
            // Tombol Kembali ke Beranda
            BouncyTapWrapper(
              semanticLabel: 'Kembali ke Beranda',
              onTap: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/');
                }
              },
              child: Container(
                width: CurvedSafePadding.minTouchTarget,
                height: CurvedSafePadding.minTouchTarget,
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor, width: 1.5),
                ),
                child: Icon(Icons.arrow_back_rounded, color: fgColor),
              ),
            ),
            const SizedBox(width: 6),

            // Pill Pemilih Surah & Halaman (582–604)
            Expanded(
              child: BouncyTapWrapper(
                semanticLabel: 'Pilih Surah atau Halaman Juz 30',
                onTap: onOpenPageJumpPicker,
                child: Container(
                  height: CurvedSafePadding.minTouchTarget,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor, width: 1.5),
                  ),
                  child: LayoutBuilder(
                    builder: (context, pillBox) {
                      if (pillBox.maxWidth < 64) {
                        return Center(
                          child: Text(
                            '${pageData.pageNumber}',
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 13,
                              color: fgColor,
                            ),
                          ),
                        );
                      }
                      return Row(
                        children: [
                          const Icon(
                            Icons.menu_book_rounded,
                            size: 17,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pageData.surahNameLatin,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: fgColor,
                                    height: 1.1,
                                  ),
                                ),
                                Text(
                                  'Hal. ${pageData.pageNumber} • Juz ${pageData.juzNumber}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? Colors.white70
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: fgColor,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),

            // Tombol Toggle Tajwid Warna (On/Off)
            BouncyTapWrapper(
              semanticLabel: tajwidColorMode
                  ? 'Matikan Tajwid Warna'
                  : 'Aktifkan Tajwid Warna',
              onTap: onToggleTajwidColor,
              child: Container(
                height: CurvedSafePadding.minTouchTarget,
                padding: EdgeInsets.symmetric(
                  horizontal: showTajwidLabel ? 10 : 12,
                ),
                decoration: BoxDecoration(
                  color: tajwidColorMode ? AppColors.purplePlayful : cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: tajwidColorMode
                        ? AppColors.purplePlayful
                        : borderColor,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.palette_rounded,
                      size: 20,
                      color: tajwidColorMode
                          ? Colors.white
                          : AppColors.purplePlayful,
                    ),
                    if (showTajwidLabel) ...[
                      const SizedBox(width: 5),
                      Text(
                        tajwidColorMode ? 'Tajwid ON' : 'Tajwid',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: tajwidColorMode ? Colors.white : fgColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),

            // Tombol Mode Tutup Ayat (Stiker Awan)
            BouncyTapWrapper(
              semanticLabel: hideVersesMode
                  ? 'Matikan Mode Tutup Ayat'
                  : 'Aktifkan Mode Tutup Ayat',
              onTap: onToggleHideVerses,
              child: Container(
                height: CurvedSafePadding.minTouchTarget,
                padding: EdgeInsets.symmetric(
                  horizontal: showCloudLabel ? 10 : 12,
                ),
                decoration: BoxDecoration(
                  color: hideVersesMode ? AppColors.accent : cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: hideVersesMode ? AppColors.accent : borderColor,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hideVersesMode
                          ? Icons.visibility_off_rounded
                          : Icons.cloud_rounded,
                      size: 20,
                      color: hideVersesMode ? Colors.white : AppColors.primary,
                    ),
                    if (showCloudLabel) ...[
                      const SizedBox(width: 5),
                      Text(
                        hideVersesMode ? 'Tutup ON' : 'Tutup Ayat',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: hideVersesMode ? Colors.white : fgColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            if (hideVersesMode && hasPeekedVerses) ...[
              const SizedBox(width: 6),
              BouncyTapWrapper(
                semanticLabel: 'Tutup kembali ayat yang diintip',
                onTap: onCloseAllPeeked,
                child: Container(
                  width: CurvedSafePadding.minTouchTarget,
                  height: CurvedSafePadding.minTouchTarget,
                  decoration: BoxDecoration(
                    color: AppColors.secondarySoft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.secondary, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.accentDark,
                    size: 20,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 6),

            // Tombol Tema Kertas, Qari & Pengaturan Page-Curl
            BouncyTapWrapper(
              semanticLabel: 'Pengaturan Tema Kertas, Qari, dan Efek Buku',
              onTap: onOpenDisplaySettings,
              child: Container(
                width: CurvedSafePadding.minTouchTarget,
                height: CurvedSafePadding.minTouchTarget,
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor, width: 1.5),
                ),
                child: Icon(Icons.tune_rounded, color: fgColor),
              ),
            ),
          ],
        );
      },
    );
  }
}
