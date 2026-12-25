import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/avatar_catalog.dart';
import '../../providers/avatar_provider.dart';
import '../painters/avatar_painter.dart';

/// Avatar maskot Muslim 100% kode (CustomPainter) dengan animasi hidup:
/// napas (breathing + squash/stretch), kedip otomatis 3–4 dtk, miring lembut,
/// serta lompat + mata `^ ^` + partikel bintang emas saat diketuk / [celebrate].
///
/// Bila [config] null, avatar mengikuti pilihan tersimpan (sinkron seluruh app).
class AnimatedMuslimAvatar extends ConsumerStatefulWidget {
  const AnimatedMuslimAvatar({
    super.key,
    this.config,
    this.size = 96,
    this.celebrate = false,
    this.celebrateTrigger = 0,
    this.interactive = true,
    this.frame = AvatarFrame.circle,
    this.showBackground = true,
    this.onTap,
  });

  final AvatarConfig? config;
  final double size;

  /// `true` => melompat gembira + bintang (diulang berkala selama true).
  final bool celebrate;

  /// Ubah nilainya (mis. +1) untuk memicu lompatan satu kali dari luar.
  final int celebrateTrigger;
  final bool interactive;
  final AvatarFrame frame;
  final bool showBackground;
  final VoidCallback? onTap;

  @override
  ConsumerState<AnimatedMuslimAvatar> createState() =>
      _AnimatedMuslimAvatarState();
}

class _AnimatedMuslimAvatarState extends ConsumerState<AnimatedMuslimAvatar>
    with TickerProviderStateMixin {
  late final AnimationController _idle;
  late final AnimationController _tap;
  late final AnimationController _blink;
  final math.Random _rng = math.Random();
  Timer? _blinkTimer;
  Timer? _celebrateTimer;

  @override
  void initState() {
    super.initState();
    _idle = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6400),
    )..repeat();
    _tap = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
    _blink = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scheduleBlink();
    if (widget.celebrate) _startCelebrate();
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer(
      Duration(milliseconds: 3000 + _rng.nextInt(1000)),
      () async {
        if (!mounted) return;
        await _blink.forward();
        if (!mounted) return;
        await _blink.reverse();
        if (mounted) _scheduleBlink();
      },
    );
  }

  void _startCelebrate() {
    _celebrateTimer?.cancel();
    _play();
    _celebrateTimer = Timer.periodic(const Duration(milliseconds: 2600), (_) {
      if (mounted) _play();
    });
  }

  void _play() {
    _tap.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant AnimatedMuslimAvatar old) {
    super.didUpdateWidget(old);
    if (widget.celebrateTrigger != old.celebrateTrigger) _play();
    if (widget.celebrate && !old.celebrate) {
      _startCelebrate();
    } else if (!widget.celebrate && old.celebrate) {
      _celebrateTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _celebrateTimer?.cancel();
    _idle.dispose();
    _tap.dispose();
    _blink.dispose();
    super.dispose();
  }

  void _onTap() {
    HapticFeedback.lightImpact();
    _play();
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.config ?? ref.watch(avatarProvider).config;

    final avatar = RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_idle, _tap, _blink]),
        builder: (context, _) {
          final t = _idle.value;
          final tc = _tap.value;
          final running = _tap.isAnimating || (tc > 0 && tc < 1);
          double jump = 0, squash = 0, happy = 0, sparkle = -1;
          if (running) {
            final s = math.sin(2 * math.pi * tc).abs();
            jump = 15 * s * (1 - 0.45 * tc);
            squash = 0.5 * s - 0.7 * math.pow(1 - s, 8) * (1 - tc);
            happy = tc < 0.85 ? math.min(1.0, tc * 8) : (1 - (tc - 0.85) / 0.15);
            sparkle = tc;
          }
          return CustomPaint(
            size: Size.square(widget.size),
            painter: AvatarPainter(
              config: cfg,
              t: t,
              breath: math.sin(t * math.pi * 4),
              sway: math.sin(t * math.pi * 2),
              blink: Curves.easeInOut.transform(_blink.value),
              happy: happy.clamp(0.0, 1.0),
              jump: jump,
              squash: squash,
              sparkleT: sparkle,
              frame: widget.frame,
              showBackground: widget.showBackground,
            ),
          );
        },
      ),
    );

    final sized = SizedBox.square(dimension: widget.size, child: avatar);
    if (!widget.interactive) return sized;
    return Semantics(
      button: true,
      label: 'Avatar ceria, ketuk untuk melompat',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: sized,
      ),
    );
  }
}
