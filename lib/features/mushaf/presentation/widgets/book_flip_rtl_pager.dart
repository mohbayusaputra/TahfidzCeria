import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../data/models/ayah_hotspot_model.dart';
import '../../data/models/mushaf_page_model.dart';
import '../../data/repositories/mushaf_repository.dart';
import '../../domain/mushaf_session_state.dart';
import 'mushaf_page_canvas.dart';

/// Pasangan 2 halaman Mushaf terbuka pada mode Landscape RTL:
/// Halaman ganjil (awal) berada di KANAN, halaman genap (lanjutan) di KIRI.
class MushafSpreadPair {
  const MushafSpreadPair({this.rightPage, this.leftPage});

  final int? rightPage;
  final int? leftPage;

  bool containsPage(int page) => rightPage == page || leftPage == page;

  int get primaryPage => rightPage ?? leftPage ?? MushafRepository.juz30EndPage;
}

/// Mesin tampilan halaman Mushaf Fase 5A dengan:
/// 1. Navigasi RTL autentik (Kanan ke Kiri).
/// 2. Mode Portrait (1 Halaman) & Mode Landscape (2 Halaman Kanan–Kiri).
/// 3. Animasi **Page-Curl Kertas Buku Realistis RTL** (lengkungan punggung kertas,
///    garis lipatan miring dinamis, highlight silinder kertas, & bayangan jatuh
///    di atas halaman bawah!), plus opsi Geser Ringan (Slide).
/// 4. Pembungkus `InteractiveViewer` dengan kunci anti-bentrok gestur saat zoom.
class BookFlipRtlPager extends StatefulWidget {
  const BookFlipRtlPager({
    super.key,
    required this.isLandscape,
    required this.currentPage,
    required this.use3dPageFlip,
    required this.tajwidColorMode,
    required this.isZoomLocked,
    required this.paperTheme,
    required this.hideVersesMode,
    required this.peekedHotspotIds,
    required this.memorizedAyahKeys,
    required this.pageResolver,
    required this.onPageChanged,
    required this.onTapHotspot,
    required this.onZoomStateChanged,
    this.selectedHotspotId,
  });

  final bool isLandscape;
  final int currentPage;
  final bool use3dPageFlip;
  final bool tajwidColorMode;
  final bool isZoomLocked;
  final MushafPaperTheme paperTheme;
  final bool hideVersesMode;
  final Set<String> peekedHotspotIds;
  final Set<String> memorizedAyahKeys;
  final MushafPageData Function(int pageNumber) pageResolver;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<AyahHotspot> onTapHotspot;
  final ValueChanged<bool> onZoomStateChanged;
  final String? selectedHotspotId;

  static List<MushafSpreadPair> buildJuz30Spreads() {
    final spreads = <MushafSpreadPair>[
      const MushafSpreadPair(rightPage: null, leftPage: 582),
    ];
    for (int odd = 583; odd <= 603; odd += 2) {
      spreads.add(MushafSpreadPair(rightPage: odd, leftPage: odd + 1));
    }
    return spreads;
  }

  @override
  State<BookFlipRtlPager> createState() => _BookFlipRtlPagerState();
}

class _BookFlipRtlPagerState extends State<BookFlipRtlPager> {
  static final List<MushafSpreadPair> _spreads =
      BookFlipRtlPager.buildJuz30Spreads();

  late PageController _pageController;
  final TransformationController _zoomController = TransformationController();
  int _activePointers = 0;
  bool _isProgrammaticJump = false;

  int _indexForPage(int page, {required bool landscape}) {
    if (!landscape) {
      return (page - MushafRepository.juz30StartPage).clamp(
        0,
        MushafRepository.juz30EndPage - MushafRepository.juz30StartPage,
      );
    }
    final found = _spreads.indexWhere((s) => s.containsPage(page));
    return found >= 0 ? found : _spreads.length - 1;
  }

  int _pageForIndex(int index, {required bool landscape}) {
    if (!landscape) {
      return (MushafRepository.juz30StartPage + index).clamp(
        MushafRepository.juz30StartPage,
        MushafRepository.juz30EndPage,
      );
    }
    final safeIdx = index.clamp(0, _spreads.length - 1);
    final spread = _spreads[safeIdx];
    if (spread.containsPage(widget.currentPage)) {
      return widget.currentPage;
    }
    return spread.primaryPage;
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: _indexForPage(
        widget.currentPage,
        landscape: widget.isLandscape,
      ),
    );
    _zoomController.addListener(_onZoomMatrixChanged);
  }

  @override
  void didUpdateWidget(covariant BookFlipRtlPager oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isLandscape != widget.isLandscape) {
      _resetZoom();
      final newIdx = _indexForPage(
        widget.currentPage,
        landscape: widget.isLandscape,
      );
      _pageController.dispose();
      _pageController = PageController(initialPage: newIdx);
      return;
    }

    if (oldWidget.currentPage != widget.currentPage &&
        _pageController.hasClients) {
      final targetIdx = _indexForPage(
        widget.currentPage,
        landscape: widget.isLandscape,
      );
      final currentIdx = (_pageController.page ?? _pageController.initialPage)
          .round();
      if (targetIdx != currentIdx) {
        _resetZoom();
        _isProgrammaticJump = true;
        _pageController
            .animateToPage(
              targetIdx,
              duration: Duration(
                milliseconds: widget.use3dPageFlip ? 560 : 260,
              ),
              curve: Curves.easeInOutCubic,
            )
            .whenComplete(() => _isProgrammaticJump = false);
      }
    }
  }

  void _onZoomMatrixChanged() {
    final scale = _zoomController.value.getMaxScaleOnAxis();
    final locked = scale > 1.02 || _activePointers >= 2;
    widget.onZoomStateChanged(locked);
  }

  void _updatePointerCount(int delta) {
    _activePointers = math.max(0, _activePointers + delta);
    final scale = _zoomController.value.getMaxScaleOnAxis();
    widget.onZoomStateChanged(scale > 1.02 || _activePointers >= 2);
  }

  void _resetZoom() {
    _zoomController.value = Matrix4.identity();
    widget.onZoomStateChanged(false);
  }

  @override
  void dispose() {
    _zoomController.removeListener(_onZoomMatrixChanged);
    _zoomController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = widget.isLandscape
        ? _spreads.length
        : (MushafRepository.juz30EndPage -
              MushafRepository.juz30StartPage +
              1);

    return Listener(
      onPointerDown: (_) => _updatePointerCount(1),
      onPointerUp: (_) => _updatePointerCount(-1),
      onPointerCancel: (_) => _updatePointerCount(-1),
      child: LayoutBuilder(
        builder: (context, viewportBox) {
          final viewportWidth = viewportBox.maxWidth;
          if (viewportWidth <= 0) {
            return const SizedBox.shrink();
          }

          return Stack(
            alignment: Alignment.center,
            children: [
              InteractiveViewer(
                transformationController: _zoomController,
                minScale: 1.0,
                maxScale: 3.0,
                panEnabled: widget.isZoomLocked,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: PageView.builder(
                    controller: _pageController,
                    physics: widget.isZoomLocked
                        ? const NeverScrollableScrollPhysics()
                        : const BouncingScrollPhysics(),
                    itemCount: itemCount,
                    onPageChanged: (index) {
                      if (_isProgrammaticJump) return;
                      final nextPage = _pageForIndex(
                        index,
                        landscape: widget.isLandscape,
                      );
                      widget.onPageChanged(nextPage);
                    },
                    itemBuilder: (context, index) {
                      final child = Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: CurvedSafePadding.mushafFlatZoneHorizontal,
                          vertical: 4,
                        ),
                        child: Center(
                          child: widget.isLandscape
                              ? _buildLandscapeSpread(_spreads[index])
                              : _buildSinglePage(
                                  MushafRepository.juz30StartPage + index,
                                ),
                        ),
                      );

                      if (!widget.use3dPageFlip) {
                        return child;
                      }

                      return AnimatedBuilder(
                        animation: _pageController,
                        builder: (context, builtChild) {
                          double pagePos = index.toDouble();
                          if (_pageController.hasClients &&
                              _pageController.position.haveDimensions) {
                            pagePos =
                                _pageController.page ??
                                _pageController.initialPage.toDouble();
                          }

                          final rawDiff = index - pagePos;
                          if (rawDiff.abs() >= 1.0) {
                            return const SizedBox.shrink();
                          }
                          if (rawDiff.abs() < 0.001) {
                            return builtChild!;
                          }

                          // Dalam PageView RTL:
                          // Saat membalik dari index k ke k+1 (pagePos = k + t, t in 0..1):
                          // - Halaman atas yang sedang terkelupas (index == k): rawDiff = -t
                          // - Halaman bawah yang tersingkap (index == k+1): rawDiff = 1 - t
                          // Keduanya dikompensasi translasinya agar bertumpuk di bingkai buku!
                          final counterShiftDx = rawDiff * viewportWidth;

                          if (rawDiff > 0) {
                            // Halaman bawah (sedang tersingkap di bawah lembaran yang terangkat)
                            final revealProgress = (1.0 - rawDiff).clamp(
                              0.0,
                              1.0,
                            );
                            final underShadowAlpha =
                                ((1.0 - revealProgress) * 0.22).clamp(
                                  0.0,
                                  0.22,
                                );
                            return Transform.translate(
                              offset: Offset(counterShiftDx, 0),
                              child: Stack(
                                fit: StackFit.passthrough,
                                children: [
                                  builtChild!,
                                  IgnorePointer(
                                    child: ColoredBox(
                                      color: Colors.black.withValues(
                                        alpha: underShadowAlpha,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          // Halaman atas (sedang melengkung / page-curl dari kiri ke kanan!)
                          final curlProgress = (-rawDiff).clamp(0.0, 1.0);

                          return Transform.translate(
                            offset: Offset(counterShiftDx, 0),
                            child: Stack(
                              fit: StackFit.passthrough,
                              children: [
                                ClipPath(
                                  clipper: _RtlBookPageCurlClipper(
                                    curlProgress: curlProgress,
                                  ),
                                  child: builtChild!,
                                ),
                                IgnorePointer(
                                  child: CustomPaint(
                                    painter: _RtlBookPageCurlBacksidePainter(
                                      curlProgress: curlProgress,
                                      paperColor: widget.paperTheme.paperColor,
                                      isDark: widget.paperTheme.isDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        child: child,
                      );
                    },
                  ),
                ),
              ),

              if (widget.isZoomLocked)
                Positioned(
                  top: 10,
                  child: Material(
                    color: AppColors.textPrimary.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: _resetZoom,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.zoom_out_map_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Reset Zoom (Aktifkan Balik Halaman)',
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 12,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSinglePage(int pageNumber) {
    final data = widget.pageResolver(pageNumber);
    return MushafPageCanvas(
      pageData: data,
      paperTheme: widget.paperTheme,
      tajwidColorMode: widget.tajwidColorMode,
      hideVersesMode: widget.hideVersesMode,
      peekedHotspotIds: widget.peekedHotspotIds,
      memorizedAyahKeys: widget.memorizedAyahKeys,
      selectedHotspotId: widget.selectedHotspotId,
      onTapHotspot: widget.onTapHotspot,
    );
  }

  Widget _buildLandscapeSpread(MushafSpreadPair spread) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: spread.rightPage != null
              ? _buildSinglePage(spread.rightPage!)
              : _Juz30OpeningCoverCard(paperTheme: widget.paperTheme),
        ),
        Container(
          width: 8,
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withValues(alpha: 0.18),
                Colors.black.withValues(alpha: 0.04),
                Colors.black.withValues(alpha: 0.18),
              ],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        Flexible(
          child: spread.leftPage != null
              ? _buildSinglePage(spread.leftPage!)
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Clipper lengkungan lembaran kertas RTL:
/// Saat `curlProgress` berjalan dari `0.0 -> 1.0`, tepi kiri lembaran kertas
/// terangkat dengan kemiringan alami menuju jilidan kanan buku.
class _RtlBookPageCurlClipper extends CustomClipper<Path> {
  const _RtlBookPageCurlClipper({required this.curlProgress});

  final double curlProgress;

  @override
  Path getClip(Size size) {
    final p = curlProgress.clamp(0.0, 1.0);
    // Garis lipatan kertas sedikit miring agar terasa ditarik dari sudut bawah kiri
    final skew = math.sin(p * math.pi) * (size.width * 0.09);
    final topFoldX = (size.width * p - skew * 0.4).clamp(0.0, size.width);
    final bottomFoldX = (size.width * p + skew).clamp(0.0, size.width);

    return Path()
      ..moveTo(topFoldX, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(bottomFoldX, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant _RtlBookPageCurlClipper oldClipper) {
    return (oldClipper.curlProgress - curlProgress).abs() > 0.001;
  }
}

/// Menggambar punggung lembaran kertas yang melengkung (backside flap),
/// pantulan silinder mengkilap kertas, serta bayangan jatuh di atas halaman bawah.
class _RtlBookPageCurlBacksidePainter extends CustomPainter {
  const _RtlBookPageCurlBacksidePainter({
    required this.curlProgress,
    required this.paperColor,
    required this.isDark,
  });

  final double curlProgress;
  final Color paperColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final p = curlProgress.clamp(0.0, 1.0);
    if (p <= 0.005 || p >= 0.995) return;

    final skew = math.sin(p * math.pi) * (size.width * 0.09);
    final topFoldX = (size.width * p - skew * 0.4).clamp(0.0, size.width);
    final bottomFoldX = (size.width * p + skew).clamp(0.0, size.width);

    // Lebar silinder kertas yang terlipat ke arah kanan
    final flapWidth =
        math.sin(p * math.pi) * (size.width * 0.16) + (size.width * 0.02);
    final topFlapRight = (topFoldX + flapWidth * 0.78).clamp(0.0, size.width);
    final bottomFlapRight = (bottomFoldX + flapWidth).clamp(0.0, size.width);

    // 1. Bayangan jatuh lembut di sebelah kiri garis lipatan (di atas halaman bawah)
    final castShadowWidth = (flapWidth * 0.55).clamp(8.0, 42.0);
    final shadowPath = Path()
      ..moveTo((topFoldX - castShadowWidth).clamp(0.0, size.width), 0)
      ..lineTo(topFoldX, 0)
      ..lineTo(bottomFoldX, size.height)
      ..lineTo(
        (bottomFoldX - castShadowWidth).clamp(0.0, size.width),
        size.height,
      )
      ..close();

    final midFoldX = (topFoldX + bottomFoldX) / 2;
    canvas.drawPath(
      shadowPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: isDark ? 0.42 : 0.24),
          ],
        ).createShader(
          Rect.fromLTRB(
            midFoldX - castShadowWidth,
            0,
            midFoldX + 4,
            size.height,
          ),
        ),
    );

    // 2. Punggung kertas yang terlipat (silinder 3D dengan highlight tengah)
    final flapPath = Path()
      ..moveTo(topFoldX, 0)
      ..lineTo(topFlapRight, 6 * math.sin(p * math.pi))
      ..lineTo(bottomFlapRight, size.height - 8 * math.sin(p * math.pi))
      ..lineTo(bottomFoldX, size.height)
      ..close();

    final backBase = isDark
        ? const Color(0xFF2B3044)
        : Color.lerp(paperColor, const Color(0xFFEBDCCB), 0.38)!;
    final backHighlight = isDark
        ? const Color(0xFF3E4560)
        : Colors.white.withValues(alpha: 0.96);
    final backEdgeShade = isDark
        ? const Color(0xFF1A1D29)
        : const Color(0xFFD5C4AE);

    final flapRect = Rect.fromLTRB(
      math.min(topFoldX, bottomFoldX),
      0,
      math.max(topFlapRight, bottomFlapRight) + 1,
      size.height,
    );

    canvas.drawPath(
      flapPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          stops: const [0.0, 0.28, 0.72, 1.0],
          colors: [backEdgeShade, backHighlight, backBase, backEdgeShade],
        ).createShader(flapRect),
    );

    // Garis tepi halus pada lipatan kertas
    canvas.drawPath(
      flapPath,
      Paint()
        ..color = Colors.black.withValues(alpha: isDark ? 0.35 : 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
  }

  @override
  bool shouldRepaint(covariant _RtlBookPageCurlBacksidePainter oldDelegate) {
    return (oldDelegate.curlProgress - curlProgress).abs() > 0.001 ||
        oldDelegate.isDark != isDark ||
        oldDelegate.paperColor != paperColor;
  }
}

class _Juz30OpeningCoverCard extends StatelessWidget {
  const _Juz30OpeningCoverCard({required this.paperTheme});

  final MushafPaperTheme paperTheme;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 900.0 / 1440.0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: paperTheme.paperColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: paperTheme.borderColor, width: 1.8),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_stories_rounded,
                size: 46,
                color: AppColors.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'الجزء الثلاثون',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: paperTheme.isDark
                      ? Colors.white
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Juz \'Amma (Juz 30)\nMushaf 15 Baris Standar Indonesia',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 13,
                  color: paperTheme.isDark
                      ? Colors.white70
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
