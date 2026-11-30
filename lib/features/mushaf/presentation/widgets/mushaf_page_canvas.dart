import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/ayah_hotspot_model.dart';
import '../../data/models/mushaf_page_model.dart';
import '../../domain/mushaf_session_state.dart';

/// Kanvas satu halaman Mushaf 15 Baris lengkap dengan:
/// - Latar 3 Tema Kertas (Putih, Krem/Sepia, Malam)
/// - Mode Tajwid Warna (On/Off) untuk kertas terang maupun Mode Malam
/// - Sorotan (highlight) ayat yang sedang aktif/diputar
/// - Indikator ayat yang sudah ditandai "Hafal"
/// - Overlay stiker awan ceria pada Mode Tutup Ayat (menyisakan nomor ayat)
class MushafPageCanvas extends StatelessWidget {
  const MushafPageCanvas({
    super.key,
    required this.pageData,
    required this.paperTheme,
    required this.tajwidColorMode,
    required this.hideVersesMode,
    required this.peekedHotspotIds,
    required this.memorizedAyahKeys,
    required this.onTapHotspot,
    this.selectedHotspotId,
  });

  final MushafPageData pageData;
  final MushafPaperTheme paperTheme;
  final bool tajwidColorMode;
  final bool hideVersesMode;
  final Set<String> peekedHotspotIds;
  final Set<String> memorizedAyahKeys;
  final ValueChanged<AyahHotspot> onTapHotspot;
  final String? selectedHotspotId;

  static const ColorFilter _nightInkFilter = ColorFilter.matrix(<double>[
    -0.82, 0.0, 0.0, 0.0, 238.0,
    0.0, -0.82, 0.0, 0.0, 234.0,
    0.0, 0.0, -0.78, 0.0, 224.0,
    0.0, 0.0, 0.0, 1.0, 0.0,
  ]);

  String _resolvePageAssetPath() {
    final n = pageData.pageNumber;
    if (tajwidColorMode) {
      return paperTheme.isDark
          ? 'assets/mushaf/pages_tajwid_dark/page_$n.png'
          : 'assets/mushaf/pages_tajwid/page_$n.png';
    }
    return pageData.imageAsset!;
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 900.0 / 1440.0,
      child: Container(
        decoration: BoxDecoration(
          color: paperTheme.paperColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: paperTheme.borderColor, width: 1.8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: paperTheme.isDark ? 0.36 : 0.10,
              ),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final height = constraints.maxHeight;
            if (width <= 0 || height <= 0) {
              return const SizedBox.shrink();
            }
            final canvasSize = Size(width, height);

            if (!pageData.isReadyOffline || pageData.imageAsset == null) {
              return _OnDemandPagePlaceholder(
                pageData: pageData,
                isDark: paperTheme.isDark,
              );
            }

            final pageImage = Image.asset(
              _resolvePageAssetPath(),
              fit: BoxFit.fill,
              width: width,
              height: height,
              filterQuality: FilterQuality.medium,
            );

            return Stack(
              fit: StackFit.expand,
              children: [
                if (paperTheme.isDark && !tajwidColorMode)
                  ColorFiltered(colorFilter: _nightInkFilter, child: pageImage)
                else
                  pageImage,

                for (final hotspot in pageData.hotspots)
                  _buildAyahOverlay(
                    hotspot: hotspot,
                    canvasSize: canvasSize,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAyahOverlay({
    required AyahHotspot hotspot,
    required Size canvasSize,
  }) {
    final rect = hotspot.box.toRect(canvasSize);
    final badgeRect = hotspot.badgeBox.toRect(canvasSize);
    final isSelected = hotspot.id == selectedHotspotId;
    final isMemorized = memorizedAyahKeys.contains(hotspot.ayahKey);
    final isPeeked = peekedHotspotIds.contains(hotspot.id);
    final shouldCoverText = hideVersesMode && !isPeeked;

    final coverLeft = (badgeRect.right + 2.0).clamp(rect.left, rect.right);
    final coverWidth = (rect.right - coverLeft).clamp(0.0, rect.width);

    return Positioned(
      left: rect.left,
      top: rect.top,
      width: rect.width,
      height: rect.height,
      child: Semantics(
        button: true,
        excludeSemantics: true,
        label: '${hotspot.surahNameLatin} Ayat ${hotspot.ayahNumber}',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTapHotspot(hotspot),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(
                          alpha: paperTheme.isDark ? 0.28 : 0.20,
                        )
                      : (isMemorized
                            ? AppColors.success.withValues(alpha: 0.08)
                            : Colors.transparent),
                  borderRadius: BorderRadius.circular(8),
                  border: isSelected
                      ? Border.all(
                          color: AppColors.primary,
                          width: 1.8,
                        )
                      : (hideVersesMode && isPeeked
                            ? Border.all(
                                color: AppColors.accent.withValues(alpha: 0.65),
                                width: 1.3,
                              )
                            : null),
                ),
              ),

              if (hideVersesMode && coverWidth > 6)
                Positioned(
                  left: coverLeft - rect.left,
                  top: 1,
                  width: coverWidth,
                  height: (rect.height - 2).clamp(0.0, rect.height),
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 220),
                      opacity: shouldCoverText ? 1.0 : 0.0,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: paperTheme.isDark
                                ? const [Color(0xFF2D354C), Color(0xFF252B3E)]
                                : const [Color(0xFFE3F4FE), Color(0xFFD0ECFC)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: paperTheme.isDark
                                ? const Color(0xFF4EA8DE)
                                : const Color(0xFF7CC6FE),
                            width: 1.4,
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.cloud_rounded,
                                  size: 16,
                                  color: paperTheme.isDark
                                      ? const Color(0xFF90E0EF)
                                      : const Color(0xFF0077B6),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Ketuk intip Ayat ${hotspot.ayahNumber}',
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: paperTheme.isDark
                                        ? Colors.white
                                        : const Color(0xFF023E8A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              if (isMemorized)
                const Positioned(
                  top: 2,
                  right: 2,
                  child: Icon(
                    Icons.verified_rounded,
                    size: 13,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnDemandPagePlaceholder extends StatelessWidget {
  const _OnDemandPagePlaceholder({
    required this.pageData,
    required this.isDark,
  });

  final MushafPageData pageData;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_download_rounded,
              size: 44,
              color: isDark ? AppColors.secondary : AppColors.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Halaman ${pageData.pageNumber}',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              pageData.surahNameLatin,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                color: isDark ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
