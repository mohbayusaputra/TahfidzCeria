import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../gamification/domain/reward_catalog.dart';
import '../../domain/avatar_catalog.dart';
import '../../providers/avatar_provider.dart';
import 'animated_muslim_avatar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Pembungkus `AnimatedMuslimAvatar` dengan **Bingkai Profil (Avatar Border)**
/// berbasis vector `CustomPainter` + shimmer/glow halus untuk tier Epic & Legendary.
class AvatarWithProfileBorder extends ConsumerStatefulWidget {
  const AvatarWithProfileBorder({
    super.key,
    this.size = 56,
    this.configOverride,
    this.borderOverride,
    this.interactive = false,
    this.celebrate = false,
    this.celebrateTrigger = 0,
    this.onTap,
  });

  /// Diameter luar termasuk cincin bingkai profil.
  final double size;
  final AvatarConfig? configOverride;
  final ProfileBorderSpec? borderOverride;
  final bool interactive;
  final bool celebrate;
  final int celebrateTrigger;
  final VoidCallback? onTap;

  @override
  ConsumerState<AvatarWithProfileBorder> createState() =>
      _AvatarWithProfileBorderState();
}

class _AvatarWithProfileBorderState
    extends ConsumerState<AvatarWithProfileBorder>
    with SingleTickerProviderStateMixin {
  AnimationController? _shimmerCtrl;

  void _syncAnimation(bool shouldAnimate) {
    if (shouldAnimate) {
      if (_shimmerCtrl == null) {
        _shimmerCtrl = AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 3200),
        )..repeat();
      } else if (!_shimmerCtrl!.isAnimating) {
        _shimmerCtrl!.repeat();
      }
    } else {
      _shimmerCtrl?.stop();
    }
  }

  @override
  void dispose() {
    _shimmerCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AvatarConfig cfg =
        widget.configOverride ?? ref.watch(avatarProvider).config;
    final spec = widget.borderOverride ?? AvatarCatalog.activeBorderSpecFor(cfg);
    final animate = spec?.rarity.hasShimmerGlow ?? false;
    _syncAnimation(animate);

    final ringPad = (widget.size * (spec != null ? 0.088 : 0.055)).clamp(
      2.5,
      11.0,
    );
    final innerSize = math.max(20.0, widget.size - ringPad * 2);
    final fallbackColors = AvatarCatalog.activeBorderColorsFor(cfg);

    final avatarChild = AnimatedMuslimAvatar(
      config: cfg,
      size: innerSize,
      interactive: widget.interactive,
      celebrate: widget.celebrate,
      celebrateTrigger: widget.celebrateTrigger,
      onTap: widget.onTap,
    );

    if (spec == null) {
      return Container(
        width: widget.size,
        height: widget.size,
        padding: EdgeInsets.all(ringPad),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: fallbackColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: fallbackColors.first.withValues(alpha: 0.22),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(child: avatarChild),
      );
    }

    if (!animate || _shimmerCtrl == null) {
      return SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          foregroundPainter: ProfileBorderRingPainter(
            spec: spec,
            phase: 0.15,
          ),
          child: Center(child: avatarChild),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _shimmerCtrl!,
      builder: (context, child) {
        return SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(
            foregroundPainter: ProfileBorderRingPainter(
              spec: spec,
              phase: _shimmerCtrl!.value,
            ),
            child: child,
          ),
        );
      },
      child: Center(child: avatarChild),
    );
  }
}

/// Pratinjau mini cincin Bingkai Profil (untuk kartu Pencapaian & grid Toko).
class ProfileBorderBadgeThumbnail extends StatelessWidget {
  const ProfileBorderBadgeThumbnail({
    super.key,
    required this.spec,
    this.size = 52,
    this.centerIcon,
    this.unlocked = true,
  });

  final ProfileBorderSpec spec;
  final double size;
  final IconData? centerIcon;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: unlocked ? 1.0 : 0.55,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: ProfileBorderRingPainter(
            spec: spec,
            phase: 0.2,
          ),
          child: Center(
            child: Container(
              width: size * 0.64,
              height: size * 0.64,
              decoration: BoxDecoration(
                color: unlocked ? spec.rarity.softBg : AppColors.background,
                shape: BoxShape.circle,
              ),
              child: Icon(
                unlocked
                    ? (centerIcon ?? Icons.auto_awesome_rounded)
                    : Icons.lock_outline_rounded,
                size: size * 0.34,
                color: unlocked
                    ? spec.colors.first
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Painter vector tajam untuk 50 Bingkai Profil (4 Rarity + 10 Ornamen Islami/Bintang).
class ProfileBorderRingPainter extends CustomPainter {
  const ProfileBorderRingPainter({
    required this.spec,
    this.phase = 0.0,
  });

  final ProfileBorderSpec spec;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    if (s <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = s / 2 - 1.2;
    final ringW = (s * 0.082).clamp(2.6, 9.5);
    final midR = outerR - ringW * 0.5;
    final rect = Rect.fromCircle(center: center, radius: midR);

    // 1. Pendar glow halus untuk Epic & Legendary
    if (spec.rarity.hasShimmerGlow) {
      final pulse = 0.55 + 0.45 * math.sin(phase * math.pi * 2);
      final glowPaint = Paint()
        ..color = spec.colors.first.withValues(
          alpha: spec.rarity == BorderRarity.legendary
              ? 0.28 * pulse
              : 0.20 * pulse,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringW * 1.55
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5);
      canvas.drawCircle(center, midR, glowPaint);
    }

    // 2. Cincin dasar gradien berputar
    final gradientColors = spec.colors.length >= 2
        ? [...spec.colors, spec.colors.first]
        : [spec.colors.first, spec.accentColor, spec.colors.first];
    final rotAngle = spec.rarity.hasShimmerGlow ? phase * math.pi * 2 : 0.6;
    final ringPaint = Paint()
      ..shader = SweepGradient(
        colors: gradientColors,
        transform: GradientRotation(rotAngle),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringW
      ..isAntiAlias = true;
    canvas.drawCircle(center, midR, ringPaint);

    // 3. Garis tepi dalam & luar tajam
    final borderOutline = Paint()
      ..color = const Color(0xFF2B2D42).withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (s * 0.012).clamp(0.7, 1.3)
      ..isAntiAlias = true;
    canvas.drawCircle(center, outerR, borderOutline);
    canvas.drawCircle(center, outerR - ringW, borderOutline);

    // 4. Kilau shimmer berjalan pada Epic & Legendary
    if (spec.rarity.hasShimmerGlow) {
      final shimmerAngle = phase * math.pi * 2;
      final shimmerPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = ringW * 0.45
        ..isAntiAlias = true;
      canvas.drawArc(
        rect,
        shimmerAngle,
        math.pi * 0.24,
        false,
        shimmerPaint,
      );
    }

    // 5. Ornamen Vector Islami / Bintang sesuai gaya unik bingkai
    _paintOrnament(canvas, center, midR, outerR, ringW);
  }

  void _paintOrnament(
    Canvas canvas,
    Offset center,
    double midR,
    double outerR,
    double ringW,
  ) {
    final fillAccent = Paint()
      ..color = spec.accentColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final fillPrimary = Paint()
      ..color = spec.colors.first
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final outlineP = Paint()
      ..color = const Color(0xFF2B2D42).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (ringW * 0.18).clamp(0.6, 1.2)
      ..isAntiAlias = true;

    switch (spec.ornament) {
      case BorderOrnamentStyle.islamicOctagram:
        // 4 Bintang Segi-8 (Rub el Hizb) di 4 penjuru mata angin
        for (int i = 0; i < 4; i++) {
          final a = -math.pi / 2 + i * math.pi / 2;
          final p = center + Offset(math.cos(a) * midR, math.sin(a) * midR);
          final oct = _octagramPath(p, ringW * 0.85);
          canvas.drawPath(oct, fillAccent);
          canvas.drawPath(oct, outlineP);
        }

      case BorderOrnamentStyle.crescentCrown:
        // Bulan sabit & bintang di puncak atas + bintang kecil di kanan-kiri
        final top = center + Offset(0, -midR);
        final cr = _crescentPath(top, ringW * 0.92);
        canvas.drawPath(cr, fillAccent);
        canvas.drawPath(cr, outlineP);
        for (final deg in [-35.0, 35.0, 180.0]) {
          final rad = (deg - 90) * math.pi / 180;
          final p = center + Offset(math.cos(rad) * midR, math.sin(rad) * midR);
          final st = _star4Path(p, ringW * 0.65);
          canvas.drawPath(st, fillAccent);
          canvas.drawPath(st, outlineP);
        }

      case BorderOrnamentStyle.pearlBeads:
        // 12 Butir mutiara tasbih mengelilingi bingkai
        for (int i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          final p = center + Offset(math.cos(a) * midR, math.sin(a) * midR);
          canvas.drawCircle(p, ringW * 0.34, fillAccent);
          canvas.drawCircle(p, ringW * 0.34, outlineP);
        }

      case BorderOrnamentStyle.floralGarden:
        // 6 Bunga kecil berkelopak 4
        for (int i = 0; i < 6; i++) {
          final a = -math.pi / 2 + i * math.pi / 3;
          final p = center + Offset(math.cos(a) * midR, math.sin(a) * midR);
          final r = ringW * 0.34;
          for (int k = 0; k < 4; k++) {
            final ka = k * math.pi / 2;
            canvas.drawCircle(
              p + Offset(math.cos(ka) * r * 0.9, math.sin(ka) * r * 0.9),
              r * 0.72,
              fillAccent,
            );
          }
          canvas.drawCircle(p, r * 0.55, fillPrimary);
        }

      case BorderOrnamentStyle.diamondCrest:
        // 8 Permata belah ketupat geometris
        for (int i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          final p = center + Offset(math.cos(a) * midR, math.sin(a) * midR);
          final sz = (i.isEven ? 0.78 : 0.52) * ringW;
          final dm = _diamondPath(p, sz);
          canvas.drawPath(dm, fillAccent);
          canvas.drawPath(dm, outlineP);
        }

      case BorderOrnamentStyle.lanternStars:
        // Bintang berkelip di 6 titik + medali lentera bawah
        for (int i = 0; i < 6; i++) {
          final a = -math.pi / 2 + i * math.pi / 3;
          final p = center + Offset(math.cos(a) * midR, math.sin(a) * midR);
          final st = _star4Path(p, ringW * (i == 0 || i == 3 ? 0.95 : 0.65));
          canvas.drawPath(st, fillAccent);
          canvas.drawPath(st, outlineP);
        }

      case BorderOrnamentStyle.mihrabDoubleRing:
        // Garis cincin emas tengah + kubah permata atas & bawah
        final innerLine = Paint()
          ..color = spec.accentColor.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (ringW * 0.24).clamp(0.8, 2.0);
        canvas.drawCircle(center, midR, innerLine);
        for (final a in [-math.pi / 2, math.pi / 2]) {
          final p = center + Offset(math.cos(a) * midR, math.sin(a) * midR);
          canvas.drawCircle(p, ringW * 0.58, fillAccent);
          canvas.drawCircle(p, ringW * 0.58, outlineP);
        }

      case BorderOrnamentStyle.sunburstRays:
        // 10 Bintang pancaran surya mengelilingi cincin
        for (int i = 0; i < 10; i++) {
          final a = -math.pi / 2 + i * math.pi / 5;
          final p = center + Offset(math.cos(a) * midR, math.sin(a) * midR);
          final st = _star4Path(p, ringW * (i.isEven ? 0.85 : 0.52));
          canvas.drawPath(st, fillAccent);
        }

      case BorderOrnamentStyle.royalTiara:
        // Mahkota Juara 3 puncak di atas + bintang permata di sisi & bawah
        final top = center + Offset(0, -outerR + ringW * 0.15);
        final w = ringW * 2.4;
        final h = ringW * 1.35;
        final crown = Path()
          ..moveTo(top.dx - w, top.dy + h * 0.55)
          ..lineTo(top.dx - w * 0.85, top.dy - h * 0.25)
          ..lineTo(top.dx - w * 0.38, top.dy + h * 0.18)
          ..lineTo(top.dx, top.dy - h * 0.72)
          ..lineTo(top.dx + w * 0.38, top.dy + h * 0.18)
          ..lineTo(top.dx + w * 0.85, top.dy - h * 0.25)
          ..lineTo(top.dx + w, top.dy + h * 0.55)
          ..close();
        canvas.drawPath(crown, fillAccent);
        canvas.drawPath(crown, outlineP);
        canvas.drawCircle(
          Offset(top.dx, top.dy + h * 0.1),
          ringW * 0.32,
          fillPrimary,
        );
        for (final deg in [0.0, 90.0, 180.0]) {
          final rad = deg * math.pi / 180;
          final p = center + Offset(math.cos(rad) * midR, math.sin(rad) * midR);
          final st = _star4Path(p, ringW * 0.72);
          canvas.drawPath(st, fillAccent);
          canvas.drawPath(st, outlineP);
        }

      case BorderOrnamentStyle.rosetteMedallion:
        // 8 Medali lingkaran ganda khas mushaf klasik
        for (int i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          final p = center + Offset(math.cos(a) * midR, math.sin(a) * midR);
          canvas.drawCircle(p, ringW * 0.52, fillAccent);
          canvas.drawCircle(p, ringW * 0.52, outlineP);
          canvas.drawCircle(p, ringW * 0.23, fillPrimary);
        }
    }
  }

  static Path _star4Path(Offset c, double r) {
    final p = Path();
    for (int i = 0; i < 8; i++) {
      final rr = i.isEven ? r : r * 0.38;
      final a = -math.pi / 2 + i * math.pi / 4;
      final pt = Offset(c.dx + math.cos(a) * rr, c.dy + math.sin(a) * rr);
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    return p..close();
  }

  static Path _diamondPath(Offset c, double r) {
    return Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r * 0.78, c.dy)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r * 0.78, c.dy)
      ..close();
  }

  static Path _octagramPath(Offset c, double r) {
    final p = Path();
    for (int i = 0; i < 16; i++) {
      final rr = i.isEven ? r : r * 0.62;
      final a = i * math.pi / 8;
      final pt = Offset(c.dx + math.cos(a) * rr, c.dy + math.sin(a) * rr);
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    return p..close();
  }

  static Path _crescentPath(Offset c, double r) {
    return Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: r)),
      Path()
        ..addOval(
          Rect.fromCircle(
            center: c + Offset(r * 0.42, -r * 0.14),
            radius: r * 0.80,
          ),
        ),
    );
  }

  @override
  bool shouldRepaint(covariant ProfileBorderRingPainter oldDelegate) =>
      oldDelegate.spec != spec || oldDelegate.phase != phase;
}
