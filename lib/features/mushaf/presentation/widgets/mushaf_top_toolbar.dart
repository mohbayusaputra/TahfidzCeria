import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../data/models/mushaf_page_model.dart';
import '../../domain/mushaf_session_state.dart';

/// Toolbar atas layar Mushaf 15 Baris (Compact Mode):
/// Dirancang sangat ringkas agar kanvas halaman Mushaf mengisi 85–90%+ tinggi layar.
class MushafTopToolbar extends StatelessWidget {
  const MushafTopToolbar({
    super.key,
    required this.pageData,
    required this.isLandscape,
    required this.paperTheme,
    required this.tajwidColorMode,
    required this.hideVersesMode,
    required this.hasPeekedVerses,
    required this.showTranslationPanel,
    required this.onToggleTajwidColor,
    required this.onToggleHideVerses,
    required this.onCloseAllPeeked,
    required this.onToggleTranslationPanel,
    required this.onHideControls,
    required this.onOpenPageJumpPicker,
    required this.onOpenDisplaySettings,
  });

  final MushafPageData pageData;
  final bool isLandscape;
  final MushafPaperTheme paperTheme;
  final bool tajwidColorMode;
  final bool hideVersesMode;
  final bool hasPeekedVerses;
  final bool showTranslationPanel;
  final VoidCallback onToggleTajwidColor;
  final VoidCallback onToggleHideVerses;
  final VoidCallback onCloseAllPeeked;
  final VoidCallback onToggleTranslationPanel;
  final VoidCallback onHideControls;
  final VoidCallback onOpenPageJumpPicker;
  final VoidCallback onOpenDisplaySettings;

  static const double _barHeight = 40.0;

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
        final showTextLabels = constraints.maxWidth >= 520;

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
                width: _barHeight,
                height: _barHeight,
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: borderColor, width: 1.3),
                ),
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: fgColor,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 5),

            // Pill Pemilih Surah & Halaman (1–604, 30 Juz)
            Expanded(
              child: BouncyTapWrapper(
                semanticLabel: 'Pilih Surah, Juz, atau Halaman Mushaf',
                onTap: onOpenPageJumpPicker,
                child: Container(
                  constraints: const BoxConstraints(minHeight: _barHeight),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: borderColor, width: 1.3),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.menu_book_rounded,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${pageData.surahNameLatin.isEmpty ? "Mushaf" : pageData.surahNameLatin} • Hal. ${pageData.pageNumber} • Juz ${pageData.juzNumber}',
                            maxLines: 1,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: fgColor,
                            ),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 17,
                        color: fgColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 5),

            // Tombol Toggle Tajwid Warna (On/Off)
            BouncyTapWrapper(
              semanticLabel: tajwidColorMode
                  ? 'Matikan Tajwid Warna'
                  : 'Aktifkan Tajwid Warna',
              onTap: onToggleTajwidColor,
              child: Container(
                height: _barHeight,
                padding: EdgeInsets.symmetric(
                  horizontal: showTextLabels ? 9 : 10,
                ),
                decoration: BoxDecoration(
                  color: tajwidColorMode ? AppColors.purplePlayful : cardBg,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: tajwidColorMode
                        ? AppColors.purplePlayful
                        : borderColor,
                    width: 1.3,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.palette_rounded,
                      size: 18,
                      color: tajwidColorMode
                          ? Colors.white
                          : AppColors.purplePlayful,
                    ),
                    if (showTextLabels) ...[
                      const SizedBox(width: 4),
                      Text(
                        tajwidColorMode ? 'Tajwid ON' : 'Tajwid',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: tajwidColorMode ? Colors.white : fgColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 5),

            // Tombol Mode Tutup Ayat (Stiker Awan)
            BouncyTapWrapper(
              semanticLabel: hideVersesMode
                  ? 'Matikan Mode Tutup Ayat'
                  : 'Aktifkan Mode Tutup Ayat',
              onTap: onToggleHideVerses,
              child: Container(
                height: _barHeight,
                padding: EdgeInsets.symmetric(
                  horizontal: showTextLabels ? 9 : 10,
                ),
                decoration: BoxDecoration(
                  color: hideVersesMode ? AppColors.accent : cardBg,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: hideVersesMode ? AppColors.accent : borderColor,
                    width: 1.3,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hideVersesMode
                          ? Icons.visibility_off_rounded
                          : Icons.cloud_rounded,
                      size: 18,
                      color: hideVersesMode ? Colors.white : AppColors.primary,
                    ),
                    if (showTextLabels) ...[
                      const SizedBox(width: 4),
                      Text(
                        hideVersesMode ? 'Tutup ON' : 'Tutup Ayat',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 11.5,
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
              const SizedBox(width: 5),
              BouncyTapWrapper(
                semanticLabel: 'Tutup kembali ayat yang diintip',
                onTap: onCloseAllPeeked,
                child: Container(
                  width: _barHeight,
                  height: _barHeight,
                  decoration: BoxDecoration(
                    color: AppColors.secondarySoft,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: AppColors.secondary, width: 1.3),
                  ),
                  child: const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.accentDark,
                    size: 18,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 5),

            // Tombol Ringkas Terjemahan & Murajaah
            BouncyTapWrapper(
              semanticLabel: 'Terjemahan dan Ceklis Murajaah',
              onTap: onToggleTranslationPanel,
              child: Container(
                width: _barHeight,
                height: _barHeight,
                decoration: BoxDecoration(
                  color: showTranslationPanel ? AppColors.primary : cardBg,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: showTranslationPanel
                        ? AppColors.primary
                        : borderColor,
                    width: 1.3,
                  ),
                ),
                child: Icon(
                  Icons.translate_rounded,
                  size: 18,
                  color: showTranslationPanel ? Colors.white : fgColor,
                ),
              ),
            ),
            const SizedBox(width: 5),

            // Tombol Mode Fokus Layar Penuh (Tap-to-Toggle)
            BouncyTapWrapper(
              semanticLabel: 'Sembunyikan kontrol agar Mushaf layar penuh',
              onTap: onHideControls,
              child: Container(
                width: _barHeight,
                height: _barHeight,
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: borderColor, width: 1.3),
                ),
                child: Icon(
                  Icons.open_in_full_rounded,
                  size: 17,
                  color: fgColor,
                ),
              ),
            ),
            const SizedBox(width: 5),

            // Tombol Tema Kertas, Qari & Pengaturan Page-Curl
            BouncyTapWrapper(
              semanticLabel: 'Pengaturan Tema Kertas, Qari, dan Efek Buku',
              onTap: onOpenDisplaySettings,
              child: Container(
                width: _barHeight,
                height: _barHeight,
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: borderColor, width: 1.3),
                ),
                child: Icon(Icons.tune_rounded, color: fgColor, size: 19),
              ),
            ),
          ],
        );
      },
    );
  }
}
