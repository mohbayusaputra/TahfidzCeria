import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../data/repositories/mushaf_repository.dart';

enum _Phase { idle, pending, dragging, settling, awaitingParent }

/// Flipbook Mushaf dengan efek **page-curl realistis** arah RTL (jilid di kanan):
///
/// * Tarik dari kiri ke kanan = halaman berikutnya; kanan ke kiri = sebelumnya.
/// * Lipatan melengkung (silinder) mengikuti jari, kemiringan mengikuti posisi
///   vertikal jari, bayangan lipatan dinamis, dirender dengan `drawVertices`
///   dari snapshot halaman (60 fps, tanpa rebuild widget saat animasi).
/// * Portrait: 1 halaman. Landscape: 2 halaman (ganjil kanan, genap kiri).
/// * Ketuk sudut bawah untuk membalik halaman.
/// * Anti-bentrok: pointer ke-2 / zoom (pinch) menonaktifkan curl; ketuk ayat
///   tetap berjalan karena curl baru aktif setelah geseran horizontal jelas.
class MushafFlipbook extends StatefulWidget {
  const MushafFlipbook({
    super.key,
    required this.isLandscape,
    required this.currentPage,
    required this.pageBuilder,
    required this.onPageChanged,
    required this.onFlipSound,
    required this.enableCurl,
    required this.contentVersion,
    required this.backgroundColor,
    required this.paperColor,
    required this.isDark,
    required this.isZoomLocked,
    required this.onZoomStateChanged,
  });

  final bool isLandscape;
  final int currentPage;
  final Widget Function(BuildContext context, int page) pageBuilder;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onFlipSound;
  final bool enableCurl;

  /// Berubah saat tampilan halaman perlu di-snapshot ulang (tema, data, dll).
  final Object contentVersion;
  final Color backgroundColor;
  final Color paperColor;
  final bool isDark;
  final bool isZoomLocked;
  final ValueChanged<bool> onZoomStateChanged;

  @override
  State<MushafFlipbook> createState() => _MushafFlipbookState();
}

class _MushafFlipbookState extends State<MushafFlipbook>
    with SingleTickerProviderStateMixin {
  static const int _maxPage = MushafRepository.maxMushafPage;

  final GlobalKey _curKey = GlobalKey();
  final GlobalKey _nextKey = GlobalKey();
  final GlobalKey _prevKey = GlobalKey();

  late final AnimationController _ctrl;
  final ValueNotifier<double> _tilt = ValueNotifier<double>(0);
  final TransformationController _zoom = TransformationController();

  final Map<int, ui.Image> _snaps = {};
  _Phase _phase = _Phase.idle;
  int _flipA = 0;
  bool _forward = true;
  int _targetIdx = 0;
  ui.Image? _imgA;
  ui.Image? _imgB;

  final Set<int> _pointers = <int>{};
  int? _activePointer;
  Offset _downPos = Offset.zero;
  Offset _origin = Offset.zero;
  Offset _last = Offset.zero;
  VelocityTracker? _vt;
  bool _pointerDown = false;
  bool _releasedWhilePending = false;
  bool _zoomed = false;
  bool _pendingClear = false;
  bool _autoCommit = false;
  Size _size = Size.zero;
  double _pixelRatio = 2.0;
  Timer? _warmTimer;
  Timer? _fallbackTimer;
  int _gen = 0;

  int get _count => widget.isLandscape ? (_maxPage + 1) ~/ 2 : _maxPage;
  int _indexOfPage(int p) =>
      widget.isLandscape ? (p - 1) ~/ 2 : (p - 1).clamp(0, _maxPage - 1);
  int _primaryPage(int idx) => widget.isLandscape ? idx * 2 + 1 : idx + 1;
  int get _idx => _indexOfPage(widget.currentPage).clamp(0, _count - 1);
  bool get _canCurlNow => !_zoomed && _size.width > 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      lowerBound: 0,
      upperBound: 1,
    );
    _zoom.addListener(_onZoomChanged);
    _scheduleWarmup();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pixelRatio = math.min(MediaQuery.devicePixelRatioOf(context), 2.0);
  }

  @override
  void didUpdateWidget(covariant MushafFlipbook oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isLandscape != widget.isLandscape) {
      _hardReset();
      _scheduleWarmup();
      return;
    }
    if (oldWidget.contentVersion != widget.contentVersion ||
        oldWidget.isDark != widget.isDark) {
      _clearSnaps();
      _scheduleWarmup();
    }

    final newIdx = _idx;
    if (_phase == _Phase.awaitingParent) {
      if (newIdx == _targetIdx) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _finishToIdle();
        });
      }
      return;
    }

    if (oldWidget.currentPage != widget.currentPage) {
      _resetZoom();
      final oldIdx = _indexOfPage(oldWidget.currentPage);
      if (_phase != _Phase.idle) return;
      final canAnimate =
          (newIdx - oldIdx).abs() == 1 &&
          _snaps.containsKey(oldIdx) &&
          _snaps.containsKey(newIdx);
      if (canAnimate) {
        _programmaticFlip(oldIdx, newIdx);
      } else {
        _pruneSnaps(newIdx);
        _scheduleWarmup();
      }
    }
  }

  @override
  void dispose() {
    _warmTimer?.cancel();
    _fallbackTimer?.cancel();
    _zoom.removeListener(_onZoomChanged);
    _zoom.dispose();
    _ctrl.dispose();
    _tilt.dispose();
    for (final img in _snaps.values) {
      img.dispose();
    }
    _snaps.clear();
    super.dispose();
  }

  // ---------------------------------------------------------------- snapshot

  Future<ui.Image?> _capture(GlobalKey key) async {
    final ctx = key.currentContext;
    if (ctx == null) return null;
    final ro = ctx.findRenderObject();
    if (ro is! RenderRepaintBoundary) return null;
    if (kDebugMode && ro.debugNeedsPaint) {
      await WidgetsBinding.instance.endOfFrame;
    }
    try {
      return await ro.toImage(pixelRatio: _pixelRatio);
    } catch (_) {
      return null;
    }
  }

  GlobalKey? _keyForIdx(int idx) {
    final c = _idx;
    if (idx == c) return _curKey;
    if (idx == c + 1) return _nextKey;
    if (idx == c - 1) return _prevKey;
    return null;
  }

  void _setSnap(int idx, ui.Image img) {
    _snaps.remove(idx)?.dispose();
    _snaps[idx] = img;
  }

  void _clearSnaps() {
    if (_phase != _Phase.idle) {
      _pendingClear = true;
      return;
    }
    for (final img in _snaps.values) {
      img.dispose();
    }
    _snaps.clear();
  }

  void _pruneSnaps(int center) {
    if (_phase != _Phase.idle) return;
    final drop = [
      for (final k in _snaps.keys)
        if ((k - center).abs() > 1) k,
    ];
    for (final k in drop) {
      _snaps.remove(k)?.dispose();
    }
  }

  void _scheduleWarmup() {
    _warmTimer?.cancel();
    _warmTimer = Timer(const Duration(milliseconds: 380), _warmup);
  }

  Future<void> _warmup() async {
    if (!mounted || _phase != _Phase.idle || _zoomed) {
      return;
    }
    final gen = ++_gen;
    final c = _idx;
    final order = [c, c + 1, c - 1];
    for (final idx in order) {
      if (idx < 0 || idx >= _count) continue;
      final key = _keyForIdx(idx);
      if (key == null) continue;
      if (idx != c && _snaps.containsKey(idx)) continue;
      final img = await _capture(key);
      if (img == null) continue;
      if (!mounted || gen != _gen || _phase != _Phase.idle || _idx != c) {
        img.dispose();
        return;
      }
      _setSnap(idx, img);
    }
  }

  // -------------------------------------------------------------------- zoom

  void _onZoomChanged() {
    final scale = _zoom.value.getMaxScaleOnAxis();
    final zoomed = scale > 1.02;
    if (zoomed != _zoomed) {
      setState(() => _zoomed = zoomed);
      widget.onZoomStateChanged(zoomed);
      if (zoomed) {
        _cancelDragIfAny();
      } else {
        _scheduleWarmup();
      }
    }
  }

  void _resetZoom() {
    if (_zoom.value != Matrix4.identity()) {
      _zoom.value = Matrix4.identity();
    }
  }

  // --------------------------------------------------------------- pointers

  void _onDown(PointerDownEvent e) {
    _pointers.add(e.pointer);
    if (_pointers.length > 1) {
      _cancelDragIfAny();
      return;
    }
    _activePointer = e.pointer;
    _pointerDown = true;
    _downPos = e.position;
    _last = e.position;
    _vt = VelocityTracker.withKind(e.kind)
      ..addPosition(e.timeStamp, e.position);
  }

  void _onMove(PointerMoveEvent e) {
    if (e.pointer != _activePointer || _pointers.length != 1) return;
    _last = e.position;
    _vt?.addPosition(e.timeStamp, e.position);
    if (_phase == _Phase.dragging) {
      _updateDrag(e.position);
      return;
    }
    if (_phase != _Phase.idle || !_canCurlNow) return;
    final d = e.position - _downPos;
    // Ambang > touch-slop Tap (18px) agar tidak bentrok dengan ketuk ayat.
    if (d.dx.abs() > 22 && d.dx.abs() > d.dy.abs() * 1.5) {
      final forward = d.dx > 0; // RTL: tarik kiri→kanan = berikutnya
      if (forward ? _idx < _count - 1 : _idx > 0) {
        unawaited(_beginFlip(forward: forward, origin: e.position));
      }
    }
  }

  void _onUp(PointerUpEvent e) {
    _pointers.remove(e.pointer);
    if (e.pointer != _activePointer) return;
    _activePointer = null;
    _pointerDown = false;
    _vt?.addPosition(e.timeStamp, e.position);
    if (_phase == _Phase.dragging) {
      _endDrag();
    } else if (_phase == _Phase.pending) {
      _releasedWhilePending = true;
    }
  }

  void _onCancel(PointerCancelEvent e) {
    _pointers.remove(e.pointer);
    if (e.pointer != _activePointer) return;
    _activePointer = null;
    _pointerDown = false;
    _cancelDragIfAny();
  }

  void _cancelDragIfAny() {
    if (_phase == _Phase.dragging) {
      _settle(commit: false);
    } else if (_phase == _Phase.pending) {
      _releasedWhilePending = true;
      _autoCommit = false;
    }
  }

  // ------------------------------------------------------------ flip control

  double get _leafWidth =>
      widget.isLandscape ? _size.width / 2 : _size.width;

  Future<void> _beginFlip({
    required bool forward,
    required Offset origin,
    bool autoCommit = false,
  }) async {
    if (_phase != _Phase.idle) return;
    _phase = _Phase.pending;
    _forward = forward;
    _autoCommit = autoCommit;
    _releasedWhilePending = false;
    _origin = origin;
    final c = _idx;
    final a = forward ? c : c - 1;
    _flipA = a;
    final other = forward ? c + 1 : c - 1;

    final cur = await _capture(_curKey);
    if (cur == null || !mounted || _phase != _Phase.pending) {
      cur?.dispose();
      if (mounted && _phase == _Phase.pending) _phase = _Phase.idle;
      return;
    }
    _setSnap(c, cur);
    if (!_snaps.containsKey(other)) {
      final key = _keyForIdx(other);
      final img = key == null ? null : await _capture(key);
      if (img == null || !mounted || _phase != _Phase.pending) {
        img?.dispose();
        if (mounted && _phase == _Phase.pending) _phase = _Phase.idle;
        return;
      }
      _setSnap(other, img);
    }

    _imgA = _snaps[a];
    _imgB = _snaps[a + 1];
    if (_imgA == null || _imgB == null) {
      _phase = _Phase.idle;
      return;
    }
    _ctrl.value = forward ? 0.0 : 1.0;
    _tilt.value = 0;
    setState(() => _phase = _Phase.dragging);

    if (_autoCommit) {
      _tilt.value = forward ? -0.16 : -0.16;
      _settle(commit: true, slow: true);
      return;
    }
    if (_releasedWhilePending || !_pointerDown) {
      _updateDrag(_last);
      _endDrag();
    } else {
      _updateDrag(_last);
    }
  }

  void _updateDrag(Offset pos) {
    final l = _leafWidth;
    if (l <= 0) return;
    final dx = _forward ? (pos.dx - _origin.dx) : (_origin.dx - pos.dx);
    final progress = (dx * 0.75 / l).clamp(0.0, 1.0);
    _ctrl.value = _forward ? progress : 1.0 - progress;

    final h = _size.height;
    if (h > 0) {
      final yRel = (pos.dy / h).clamp(0.0, 1.0);
      final target = (-(yRel - 0.5) * 0.7).clamp(-0.32, 0.32);
      _tilt.value += (target - _tilt.value) * 0.35;
    }
  }

  void _endDrag() {
    final v = _vt?.getVelocity().pixelsPerSecond.dx ?? 0.0;
    final t = _ctrl.value;
    bool commit;
    if (_forward) {
      commit = v > 650 || (t > 0.26 && v > -650);
    } else {
      commit = v < -650 || (t < 0.74 && v < 650);
    }
    _settle(commit: commit);
  }

  void _settle({required bool commit, bool slow = false}) {
    if (_phase != _Phase.dragging) return;
    final target = commit ? (_forward ? 1.0 : 0.0) : (_forward ? 0.0 : 1.0);
    if (commit) {
      _targetIdx = _forward ? _flipA + 1 : _flipA;
      widget.onFlipSound();
    }
    _phase = _Phase.settling;
    final dist = (target - _ctrl.value).abs();
    final ms = (slow ? 520 : 170) + (slow ? 160 : 330) * dist;
    _ctrl
        .animateTo(
          target,
          duration: Duration(milliseconds: ms.round()),
          curve: commit ? Curves.easeOutCubic : Curves.easeOut,
        )
        .whenComplete(() {
          if (!mounted) return;
          _onSettled(commit);
        });
    // Kemiringan memudar ke 0 saat lembaran jatuh.
    unawaited(_decayTilt(ms.round()));
  }

  Future<void> _decayTilt(int ms) async {
    final start = _tilt.value;
    final sw = Stopwatch()..start();
    while (mounted && sw.elapsedMilliseconds < ms && _phase == _Phase.settling) {
      await Future<void>.delayed(const Duration(milliseconds: 16));
      final k = (sw.elapsedMilliseconds / ms).clamp(0.0, 1.0);
      _tilt.value = start * (1 - k);
    }
  }

  void _onSettled(bool commit) {
    if (commit) {
      if (_programmatic) {
        _programmatic = false;
        _finishToIdle();
        return;
      }
      _phase = _Phase.awaitingParent;
      widget.onPageChanged(_primaryPage(_targetIdx));
      _fallbackTimer?.cancel();
      _fallbackTimer = Timer(const Duration(milliseconds: 700), () {
        if (mounted && _phase == _Phase.awaitingParent) _finishToIdle();
      });
    } else {
      _finishToIdle();
    }
  }

  bool _programmatic = false;

  void _programmaticFlip(int oldIdx, int newIdx) {
    final forward = newIdx > oldIdx;
    _forward = forward;
    _flipA = forward ? oldIdx : newIdx;
    _imgA = _snaps[_flipA];
    _imgB = _snaps[_flipA + 1];
    if (_imgA == null || _imgB == null) return;
    _programmatic = true;
    _targetIdx = newIdx;
    _ctrl.value = forward ? 0.0 : 1.0;
    _tilt.value = -0.14;
    setState(() => _phase = _Phase.dragging);
    // Suara kertas sudah diputar oleh setPage(), jadi tidak diulang di sini.
    final target = forward ? 1.0 : 0.0;
    _phase = _Phase.settling;
    _ctrl
        .animateTo(
          target,
          duration: const Duration(milliseconds: 560),
          curve: Curves.easeInOutCubic,
        )
        .whenComplete(() {
          if (mounted) _onSettled(true);
        });
    unawaited(_decayTilt(560));
  }

  void _finishToIdle() {
    _fallbackTimer?.cancel();
    if (!mounted) return;
    setState(() {
      _phase = _Phase.idle;
      _imgA = null;
      _imgB = null;
    });
    _tilt.value = 0;
    if (_pendingClear) {
      _pendingClear = false;
      _clearSnaps();
    }
    _pruneSnaps(_idx);
    _scheduleWarmup();
  }

  void _hardReset() {
    _ctrl.stop();
    _phase = _Phase.idle;
    _imgA = null;
    _imgB = null;
    _programmatic = false;
    _pendingClear = false;
    for (final img in _snaps.values) {
      img.dispose();
    }
    _snaps.clear();
    _resetZoom();
  }

  void _tapCorner(bool forward) {
    if (_phase != _Phase.idle || _zoomed) return;
    if (forward ? _idx >= _count - 1 : _idx <= 0) return;
    if (!widget.enableCurl) {
      widget.onFlipSound();
      widget.onPageChanged(_primaryPage(_idx + (forward ? 1 : -1)));
      return;
    }
    unawaited(
      _beginFlip(
        forward: forward,
        origin: Offset.zero,
        autoCommit: true,
      ),
    );
  }

  // ------------------------------------------------------------------- build

  Widget _item(BuildContext context, int idx) {
    if (!widget.isLandscape) {
      return widget.pageBuilder(context, idx + 1);
    }
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        Expanded(child: widget.pageBuilder(context, idx * 2 + 2)),
        Container(
          width: 6,
          margin: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.black.withValues(alpha: 0.16),
                Colors.black.withValues(alpha: 0.03),
                Colors.black.withValues(alpha: 0.16),
              ],
            ),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        Expanded(child: widget.pageBuilder(context, idx * 2 + 1)),
      ],
    );
  }

  Widget _layer(BuildContext context, GlobalKey key, int idx) {
    return Positioned.fill(
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: RepaintBoundary(
            key: key,
            child: ColoredBox(
              color: widget.backgroundColor,
              child: _item(context, idx),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _idx;
    return LayoutBuilder(
      builder: (context, box) {
        final newSize = Size(box.maxWidth, box.maxHeight);
        if (newSize != _size) {
          _size = newSize;
        }
        final showPainter =
            _phase == _Phase.dragging ||
            _phase == _Phase.settling ||
            _phase == _Phase.awaitingParent;
        final slideMode = !widget.enableCurl;

        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _onDown,
          onPointerMove: _onMove,
          onPointerUp: _onUp,
          onPointerCancel: _onCancel,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (c + 1 < _count) _layer(context, _nextKey, c + 1),
              if (c - 1 >= 0) _layer(context, _prevKey, c - 1),
              Positioned.fill(
                child: InteractiveViewer(
                  transformationController: _zoom,
                  minScale: 1.0,
                  maxScale: 3.0,
                  panEnabled: _zoomed,
                  child: RepaintBoundary(
                    key: _curKey,
                    child: ColoredBox(
                      color: widget.backgroundColor,
                      child: _item(context, c),
                    ),
                  ),
                ),
              ),
              if (showPainter && _imgA != null && _imgB != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _CurlPainter(
                          ctrl: _ctrl,
                          tilt: _tilt,
                          front: _imgA!,
                          back: _imgB!,
                          pixelRatio: _pixelRatio,
                          landscape: widget.isLandscape,
                          slide: slideMode,
                          paperColor: widget.paperColor,
                          isDark: widget.isDark,
                        ),
                      ),
                    ),
                  ),
                ),
              if (!_zoomed && _phase == _Phase.idle) ...[
                Positioned(
                  left: 4,
                  bottom: 4,
                  child: _CornerTap(
                    leftSide: true,
                    enabled: c < _count - 1,
                    label: 'Halaman berikutnya',
                    onTap: () => _tapCorner(true),
                    isDark: widget.isDark,
                  ),
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: _CornerTap(
                    leftSide: false,
                    enabled: c > 0,
                    label: 'Halaman sebelumnya',
                    onTap: () => _tapCorner(false),
                    isDark: widget.isDark,
                  ),
                ),
              ],
              if (widget.isZoomLocked)
                Positioned(
                  top: 6,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Material(
                      color: Colors.black.withValues(alpha: 0.8),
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
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Zona ketuk sudut bawah + petunjuk visual sudut kertas terlipat.
class _CornerTap extends StatelessWidget {
  const _CornerTap({
    required this.leftSide,
    required this.enabled,
    required this.label,
    required this.onTap,
    required this.isDark,
  });

  final bool leftSide;
  final bool enabled;
  final String label;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox(width: 44, height: 44);
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: CustomPaint(
            painter: _CornerHintPainter(leftSide: leftSide, isDark: isDark),
          ),
        ),
      ),
    );
  }
}

class _CornerHintPainter extends CustomPainter {
  const _CornerHintPainter({required this.leftSide, required this.isDark});

  final bool leftSide;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    const s = 22.0;
    final w = size.width;
    final h = size.height;
    final path = Path();
    if (leftSide) {
      path
        ..moveTo(0, h - s)
        ..lineTo(s, h)
        ..lineTo(0, h)
        ..close();
    } else {
      path
        ..moveTo(w, h - s)
        ..lineTo(w - s, h)
        ..lineTo(w, h)
        ..close();
    }
    final base = isDark ? const Color(0xFF3B405A) : const Color(0xFFE8D9BC);
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          leftSide ? Offset(0, h - s) : Offset(w, h - s),
          leftSide ? Offset(s, h) : Offset(w - s, h),
          [base.withValues(alpha: 0.95), base.withValues(alpha: 0.55)],
        ),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerHintPainter old) =>
      old.leftSide != leftSide || old.isDark != isDark;
}

/// Painter page-curl. Koordinat leaf (lembar yang dibalik):
/// - Portrait: seluruh halaman, engsel di tepi kanan.
/// - Landscape: halaman kiri (genap), engsel di punggung buku (tengah).
///
/// Garis lipatan berada di `c`; bagian kertas di sisi bebas (`d < c`) digulung
/// pada silinder berjari-jari `r` lalu rebah di atas sisi engsel.
class _CurlPainter extends CustomPainter {
  _CurlPainter({
    required this.ctrl,
    required this.tilt,
    required this.front,
    required this.back,
    required this.pixelRatio,
    required this.landscape,
    required this.slide,
    required this.paperColor,
    required this.isDark,
  }) : super(repaint: Listenable.merge([ctrl, tilt]));

  final AnimationController ctrl;
  final ValueNotifier<double> tilt;
  final ui.Image front;
  final ui.Image back;
  final double pixelRatio;
  final bool landscape;
  final bool slide;
  final Color paperColor;
  final bool isDark;

  static const int _cols = 48;
  static const int _rows = 6;

  void _drawRegion(Canvas canvas, ui.Image img, Rect src, Rect dst) {
    canvas.drawImageRect(
      img,
      Rect.fromLTRB(
        src.left * pixelRatio,
        src.top * pixelRatio,
        src.right * pixelRatio,
        src.bottom * pixelRatio,
      ),
      dst,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  ImageShader _shader(ui.Image img) {
    final m = Float64List.fromList(<double>[
      1 / pixelRatio, 0, 0, 0, //
      0, 1 / pixelRatio, 0, 0,
      0, 0, 1, 0,
      0, 0, 0, 1,
    ]);
    return ImageShader(img, TileMode.clamp, TileMode.clamp, m);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final t = ctrl.value.clamp(0.0, 1.0);
    final full = Rect.fromLTWH(0, 0, w, h);
    canvas.save();
    canvas.clipRect(full);

    if (slide) {
      _paintSlide(canvas, size, t);
      canvas.restore();
      return;
    }

    final l = landscape ? w / 2 : w;
    // --- Lapisan dasar
    if (landscape) {
      _drawRegion(
        canvas,
        back,
        Rect.fromLTWH(0, 0, l, h),
        Rect.fromLTWH(0, 0, l, h),
      );
      _drawRegion(
        canvas,
        front,
        Rect.fromLTWH(l, 0, l, h),
        Rect.fromLTWH(l, 0, l, h),
      );
    } else {
      _drawRegion(canvas, back, full, full);
    }

    if (t <= 0.0005 && !landscape) {
      _drawRegion(canvas, front, full, full);
      canvas.restore();
      return;
    }
    if (t >= 0.9995) {
      if (landscape) {
        _drawRegion(
          canvas,
          back,
          Rect.fromLTWH(l, 0, l, h),
          Rect.fromLTWH(l, 0, l, h),
        );
      }
      canvas.restore();
      return;
    }

    // --- Geometri lipatan
    final phi = tilt.value * math.sin(math.pi * t);
    final nx = math.cos(phi);
    final ny = math.sin(phi);
    double dOf(double x, double y) => x * nx + y * ny;
    final corners = [dOf(0, 0), dOf(l, 0), dOf(0, h), dOf(l, h)];
    final dmin = corners.reduce(math.min);
    final dmax = corners.reduce(math.max);
    final c = dmin + t * (dmax - dmin);
    final rMax = math.max(14.0, l * 0.11);
    final r = rMax * math.pow(math.sin(math.pi * t), 0.7).toDouble();

    double xOf(double d, List<double> thetaOut) {
      final s = c - d;
      if (s <= 0) {
        thetaOut[0] = 0;
        return d;
      }
      if (r < 0.01) {
        thetaOut[0] = math.pi;
        return c + s;
      }
      final th = s / r;
      if (th <= math.pi) {
        thetaOut[0] = th;
        return c - r * math.sin(th);
      }
      thetaOut[0] = math.pi;
      return c + (s - math.pi * r);
    }

    final thBuf = <double>[0];

    // --- Bayangan jatuh di dasar (sisi bebas lipatan)
    final castAlpha = (0.34 * math.min(1.0, t * 8) * (1 - math.pow(t, 3)))
        .toDouble();
    final sw = 30 + r * 1.2;
    canvas.save();
    canvas.rotate(phi);
    canvas.drawRect(
      Rect.fromLTRB(c - r - sw, -h * 2, c - r * 0.3, h * 2),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(c - r - sw, 0),
          Offset(c - r * 0.3, 0),
          [
            Colors.black.withValues(alpha: 0),
            Colors.black.withValues(alpha: castAlpha),
          ],
        ),
    );
    canvas.restore();

    // --- Mesh leaf
    const nv = (_cols + 1) * (_rows + 1);
    final pos = Float32List(nv * 2);
    final texF = Float32List(nv * 2);
    final texB = Float32List(nv * 2);
    final colF = Int32List(nv);
    final colB = Int32List(nv);
    final colBOver = Int32List(nv);
    final thetas = List<double>.filled(nv, 0);

    for (var j = 0; j <= _rows; j++) {
      for (var i = 0; i <= _cols; i++) {
        final k = j * (_cols + 1) + i;
        final px = l * i / _cols;
        final py = h * j / _rows;
        final d = dOf(px, py);
        final x = xOf(d, thBuf);
        final th = thBuf[0];
        thetas[k] = th;
        pos[k * 2] = px + nx * (x - d);
        pos[k * 2 + 1] = py + ny * (x - d);
        texF[k * 2] = px;
        texF[k * 2 + 1] = py;
        final mirror = landscape ? (2 * dmax - 2 * d) : (dmin + dmax - 2 * d);
        texB[k * 2] = px + nx * mirror;
        texB[k * 2 + 1] = py + ny * mirror;

        // Pencahayaan silinder
        double vf = 1.0;
        double vb = 1.0;
        if (th > 0) {
          if (th <= math.pi / 2) {
            vf = (1 - 0.30 * math.sin(th) + 0.05 * math.sin(2 * th)).clamp(
              0.55,
              1.0,
            );
          } else {
            final u = ((th - math.pi / 2) / (math.pi / 2)).clamp(0.0, 1.0);
            vb = 0.70 + 0.27 * math.pow(u, 0.8).toDouble();
          }
        }
        colF[k] = _grey(vf);
        colB[k] = _grey(vb);
        colBOver[k] = Color.fromARGB(
          (46 * vb).round(),
          255,
          255,
          255,
        ).toARGB32();
      }
    }

    final frontIdx = <int>[];
    final backIdx = <int>[];
    for (var j = 0; j < _rows; j++) {
      for (var i = 0; i < _cols; i++) {
        final a = j * (_cols + 1) + i;
        final b = a + 1;
        final cc = a + (_cols + 1);
        final dd = cc + 1;
        final avg = (thetas[a] + thetas[b] + thetas[cc] + thetas[dd]) / 4;
        final list = avg > math.pi / 2 ? backIdx : frontIdx;
        list.addAll([a, b, cc, b, dd, cc]);
      }
    }

    if (frontIdx.isNotEmpty) {
      final v = ui.Vertices.raw(
        ui.VertexMode.triangles,
        pos,
        textureCoordinates: texF,
        colors: colF,
        indices: Uint16List.fromList(frontIdx),
      );
      canvas.drawVertices(
        v,
        BlendMode.modulate,
        Paint()..shader = _shader(front),
      );
      v.dispose();
    }

    // --- Penumbra di luar tepi bebas yang sudah rebah
    final edgeTheta = <double>[0];
    final edgeX = xOf(dmin, edgeTheta);
    if (edgeTheta[0] >= math.pi - 0.001) {
      final a = (0.30 * math.min(1.0, t * 6) * (1 - math.pow(t, 4)))
          .toDouble();
      canvas.save();
      canvas.rotate(phi);
      canvas.drawRect(
        Rect.fromLTRB(edgeX, -h * 2, edgeX + 28, h * 2),
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(edgeX, 0),
            Offset(edgeX + 28, 0),
            [
              Colors.black.withValues(alpha: a),
              Colors.black.withValues(alpha: 0),
            ],
          ),
      );
      canvas.restore();
    }

    if (backIdx.isNotEmpty) {
      if (landscape) {
        final v = ui.Vertices.raw(
          ui.VertexMode.triangles,
          pos,
          textureCoordinates: texB,
          colors: colB,
          indices: Uint16List.fromList(backIdx),
        );
        canvas.drawVertices(
          v,
          BlendMode.modulate,
          Paint()..shader = _shader(back),
        );
        v.dispose();
      } else {
        // Punggung kertas polos + bayangan samar cetakan (show-through).
        final paperTinted = Int32List(nv);
        for (var k = 0; k < nv; k++) {
          final shade = (colB[k] & 0xFF) / 255.0;
          paperTinted[k] = Color.from(
            alpha: 1,
            red: paperColor.r * shade,
            green: paperColor.g * shade,
            blue: paperColor.b * shade,
          ).toARGB32();
        }
        final solid = ui.Vertices.raw(
          ui.VertexMode.triangles,
          pos,
          colors: paperTinted,
          indices: Uint16List.fromList(backIdx),
        );
        canvas.drawVertices(solid, BlendMode.srcOver, Paint());
        solid.dispose();
        final over = ui.Vertices.raw(
          ui.VertexMode.triangles,
          pos,
          textureCoordinates: texB,
          colors: colBOver,
          indices: Uint16List.fromList(backIdx),
        );
        canvas.drawVertices(
          over,
          BlendMode.modulate,
          Paint()..shader = _shader(front),
        );
        over.dispose();
      }
    }
  }

  void _paintSlide(Canvas canvas, Size size, double t) {
    final w = size.width;
    final h = size.height;
    final full = Rect.fromLTWH(0, 0, w, h);
    // Halaman berikutnya (back) berada di bawah; halaman aktif (front) bergeser.
    _drawRegion(canvas, back, full, full);
    final dx = t * w;
    _drawRegion(canvas, front, full, full.shift(Offset(dx, 0)));
    canvas.drawRect(
      Rect.fromLTWH(dx - 14, 0, 14, h),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(dx - 14, 0),
          Offset(dx, 0),
          [
            Colors.black.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0.22),
          ],
        ),
    );
  }

  int _grey(double v) {
    final c = (v.clamp(0.0, 1.0) * 255).round();
    return Color.fromARGB(255, c, c, c).toARGB32();
  }

  @override
  bool shouldRepaint(covariant _CurlPainter old) =>
      old.front != front ||
      old.back != back ||
      old.landscape != landscape ||
      old.slide != slide ||
      old.paperColor != paperColor;
}
