import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/avatar_catalog.dart';

enum AvatarFrame { circle, rounded, none }

// ===== Palet & anchor global (kanvas logis 100 x 100, rasio 1:1) =====
const Color _outline = Color(0xFF3A2E52);
const Color _hair = Color(0xFF4A2F27);
const Color _eyeDark = Color(0xFF2D2548);
const Color _gold = Color(0xFFFFC83D);

/// Anchor tunggal: SEMUA layer memakai titik ini agar proporsi tidak meleset.
abstract final class AvatarAnchors {
  static const Offset head = Offset(50, 41);
  static const double headRx = 29;
  static const double headRy = 27.5;
  static const Offset neck = Offset(50, 66);
  static const Offset eyeL = Offset(39, 46);
  static const Offset eyeR = Offset(61, 46);
  static const Offset mouth = Offset(50, 57.5);
  static const Offset shoulderL = Offset(33, 74);
  static const Offset shoulderR = Offset(67, 74);
  static const Offset groundPivot = Offset(50, 99);
}

final Path _headPath = Path()
  ..addOval(
    Rect.fromCenter(
      center: AvatarAnchors.head,
      width: AvatarAnchors.headRx * 2,
      height: AvatarAnchors.headRy * 2,
    ),
  );
final Path _headShade = Path.combine(
  PathOperation.difference,
  _headPath,
  _headPath.shift(const Offset(-3.6, -4.2)),
);
final Path _bodyPath = Path()
  ..addRRect(RRect.fromLTRBR(29, 63, 71, 99.5, const Radius.circular(17)));
final Path _bodyShade = Path.combine(
  PathOperation.difference,
  _bodyPath,
  _bodyPath.shift(const Offset(-4.5, -3.5)),
);
final Path _hijabOuter = Path.combine(
  PathOperation.union,
  Path()..addOval(const Rect.fromLTRB(16, 8, 84, 74)),
  Path()..addRRect(RRect.fromLTRBR(21, 56, 79, 78, const Radius.circular(13))),
);
final Path _hijabHole = Path()
  ..addOval(
    Rect.fromCenter(center: const Offset(50, 45), width: 49, height: 46.6),
  );
final Path _hijabFrame = Path.combine(
  PathOperation.difference,
  _hijabOuter,
  _hijabHole,
);
final Path _peciPath = Path()
  ..moveTo(24.5, 27)
  ..lineTo(27, 12)
  ..quadraticBezierTo(50, 4.5, 73, 12)
  ..lineTo(75.5, 27)
  ..quadraticBezierTo(50, 32.5, 24.5, 27)
  ..close();
final Path _hairBoy = Path()
  ..moveTo(10, 0)
  ..lineTo(90, 0)
  ..lineTo(90, 43)
  ..lineTo(77, 43)
  ..quadraticBezierTo(76, 32, 66, 31)
  ..quadraticBezierTo(60, 36.5, 52, 29)
  ..quadraticBezierTo(44, 35.5, 36, 30)
  ..quadraticBezierTo(26, 33, 23, 43)
  ..lineTo(10, 43)
  ..close();

Path _star4(Offset c, double r) {
  final p = Path();
  for (var i = 0; i < 8; i++) {
    final rr = i.isEven ? r : r * 0.36;
    final a = -math.pi / 2 + i * math.pi / 4;
    final pt = Offset(c.dx + math.cos(a) * rr, c.dy + math.sin(a) * rr);
    i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
  }
  return p..close();
}

Path _star5(Offset c, double outer, double inner) {
  final p = Path();
  for (var i = 0; i < 10; i++) {
    final rr = i.isEven ? outer : inner;
    final a = -math.pi / 2 + i * math.pi / 5;
    final pt = Offset(c.dx + math.cos(a) * rr, c.dy + math.sin(a) * rr);
    i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
  }
  return p..close();
}

Path _octagram(Offset c, double r) {
  final p = Path();
  for (var i = 0; i < 16; i++) {
    final rr = i.isEven ? r : r * 0.62;
    final a = i * math.pi / 8;
    final pt = Offset(c.dx + math.cos(a) * rr, c.dy + math.sin(a) * rr);
    i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
  }
  return p..close();
}

Path _crescent(Offset c, double r) => Path.combine(
  PathOperation.difference,
  Path()..addOval(Rect.fromCircle(center: c, radius: r)),
  Path()
    ..addOval(
      Rect.fromCircle(
        center: c + Offset(r * 0.45, -r * 0.1),
        radius: r * 0.82,
      ),
    ),
);

class AvatarPainter extends CustomPainter {
  AvatarPainter({
    required this.config,
    this.t = 0,
    this.breath = 0,
    this.sway = 0,
    this.blink = 0,
    this.happy = 0,
    this.jump = 0,
    this.squash = 0,
    this.sparkleT = -1,
    this.frame = AvatarFrame.circle,
    this.showBackground = true,
  });

  final AvatarConfig config;
  final double t;
  final double breath;
  final double sway;
  final double blink;
  final double happy;
  final double jump;
  final double squash;
  final double sparkleT;
  final AvatarFrame frame;
  final bool showBackground;

  late final AvatarItem _skin = AvatarCatalog.require(config.skinId);
  late final AvatarItem _outfit = AvatarCatalog.require(config.outfitId);
  late final AvatarItem _headwear = AvatarCatalog.require(config.headwearId);
  late final bool _girl = config.gender == AvatarGender.girl;

  Color get _skinC => _skin.colors[0];
  Color get _skinShade => _skin.colors[1];
  Color get _blush => _skin.colors[2];

  Paint _fill(Color c) => Paint()
    ..color = c
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    if (s <= 0) return;
    canvas.translate((size.width - s) / 2, (size.height - s) / 2);
    canvas.scale(s / 100);

    if (showBackground) _background(canvas);

    final sh = (1 - (jump / 40)).clamp(0.5, 1.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(50, 98.6),
        width: 44 * sh,
        height: 4.4,
      ),
      _fill(const Color(0xFF2B2D42).withValues(alpha: 0.14 * sh)),
    );

    canvas.save();
    canvas.translate(0, -jump);
    final sx = 1 - 0.012 * breath - 0.05 * squash;
    final sy = 1 + 0.02 * breath + 0.08 * squash;
    canvas.translate(
      AvatarAnchors.groundPivot.dx,
      AvatarAnchors.groundPivot.dy,
    );
    canvas.scale(sx, sy);
    canvas.translate(
      -AvatarAnchors.groundPivot.dx,
      -AvatarAnchors.groundPivot.dy,
    );

    _bodyLayer(canvas);

    canvas.save();
    canvas.translate(0, -1.0 * breath);
    canvas.translate(AvatarAnchors.neck.dx, AvatarAnchors.neck.dy);
    canvas.rotate(sway * 0.05);
    canvas.translate(-AvatarAnchors.neck.dx, -AvatarAnchors.neck.dy);
    _headLayer(canvas);
    canvas.restore();

    canvas.restore();

    if (sparkleT >= 0) _sparkles(canvas);
  }

  // ===================== BACKGROUND (12 Gaya Vector) =====================
  void _background(Canvas canvas) {
    if (frame == AvatarFrame.none) return;
    final bg = AvatarCatalog.require(config.backgroundId);
    final c = bg.colors;
    const rect = Rect.fromLTWH(0, 0, 100, 100);
    final clip = frame == AvatarFrame.circle
        ? (Path()..addOval(rect.deflate(0.8)))
        : (Path()
            ..addRRect(
              RRect.fromRectAndRadius(
                rect.deflate(0.8),
                const Radius.circular(20),
              ),
            ));
    canvas.save();
    canvas.clipPath(clip);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c[0], c[1]],
        ).createShader(rect),
    );
    double tw(int k, double ph) =>
        0.55 + 0.45 * math.sin(t * math.pi * 2 * k + ph);
    const starsPos = <Offset>[
      Offset(16, 20),
      Offset(80, 14),
      Offset(88, 40),
      Offset(10, 52),
      Offset(70, 30),
      Offset(30, 10),
      Offset(92, 66),
      Offset(8, 76),
    ];

    switch (bg.id) {
      case 'bg_morning':
        for (final cl in [
          (const Offset(22, 24), 1.0, 0.0),
          (const Offset(78, 16), 0.8, 1.5),
        ]) {
          final o = cl.$1 + Offset(math.sin(t * math.pi * 2 + cl.$3) * 2.5, 0);
          _drawCloud(canvas, o, cl.$2);
        }

      case 'bg_rainbow':
        const rainbowColors = [
          Color(0xFFFF8FA3),
          Color(0xFFFFC07F),
          Color(0xFFFFE66D),
          Color(0xFF80ED99),
          Color(0xFF72EFDD),
        ];
        for (var i = 0; i < rainbowColors.length; i++) {
          canvas.drawArc(
            Rect.fromCircle(center: const Offset(50, 74), radius: 52 - i * 3.4),
            math.pi,
            math.pi,
            false,
            _stroke(rainbowColors[i].withValues(alpha: 0.55), 3.2),
          );
        }
        _drawCloud(canvas, const Offset(16, 36), 0.8);
        _drawCloud(canvas, const Offset(84, 34), 0.8);

      case 'bg_mint':
        final p = _fill(c[2].withValues(alpha: 0.28));
        canvas.drawOval(const Rect.fromLTWH(-20, 78, 80, 40), p);
        canvas.drawOval(const Rect.fromLTWH(40, 82, 80, 40), p);
        for (var i = 0; i < 6; i++) {
          final o = starsPos[i];
          canvas.drawCircle(
            o,
            1.6 + 0.4 * tw(2, i.toDouble()),
            _fill(Colors.white.withValues(alpha: 0.8)),
          );
        }

      case 'bg_sunset':
        canvas.drawCircle(
          const Offset(50, 82),
          30,
          _fill(Colors.white.withValues(alpha: 0.3)),
        );
        canvas.drawCircle(
          const Offset(50, 82),
          20,
          _fill(Colors.white.withValues(alpha: 0.3)),
        );
        for (var i = 0; i < 5; i++) {
          canvas.drawPath(
            _star4(starsPos[i], 2.6 * tw(1, i * 1.3)),
            _fill(Colors.white.withValues(alpha: 0.9)),
          );
        }

      case 'bg_ocean':
        for (var k = 0; k < 2; k++) {
          final w = Path()..moveTo(0, 100);
          for (var x = 0.0; x <= 100; x += 4) {
            w.lineTo(
              x,
              78 +
                  k * 7 +
                  math.sin(x / 100 * math.pi * 4 + t * math.pi * 2 * (k + 1)) *
                      2.4,
            );
          }
          w.lineTo(100, 100);
          w.close();
          canvas.drawPath(w, _fill(Colors.white.withValues(alpha: 0.28)));
        }

      case 'bg_library':
        // Lengkung mihrab kayu perpustakaan & deretan buku warna-warni
        final arch = Path()
          ..moveTo(10, 100)
          ..lineTo(10, 34)
          ..quadraticBezierTo(50, 4, 90, 34)
          ..lineTo(90, 100);
        canvas.drawPath(arch, _stroke(c[2].withValues(alpha: 0.32), 2.4));
        const bookPalette = [
          Color(0xFF2EC4B6),
          Color(0xFFE76F51),
          Color(0xFF457B9D),
          Color(0xFFE9C46A),
        ];
        for (final shelfY in [36.0, 56.0, 76.0]) {
          canvas.drawRect(
            Rect.fromLTWH(8, shelfY, 84, 2.2),
            _fill(c[2].withValues(alpha: 0.38)),
          );
          for (var b = 0; b < 5; b++) {
            final bxL = 11.0 + b * 4.2;
            final bxR = 70.0 + b * 4.2;
            final col = bookPalette[(b + shelfY.toInt()) % bookPalette.length]
                .withValues(alpha: 0.55);
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(bxL, shelfY - 10, 3.3, 10),
                const Radius.circular(0.8),
              ),
              _fill(col),
            );
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(bxR, shelfY - 10, 3.3, 10),
                const Radius.circular(0.8),
              ),
              _fill(col),
            );
          }
        }

      case 'bg_calligraphy':
        // Ornamen bintang segi-8 Arabesque geometris Islami
        final arabesque = _stroke(c[2].withValues(alpha: 0.32), 1.2);
        canvas.drawPath(_octagram(const Offset(50, 46), 40), arabesque);
        canvas.drawPath(_octagram(const Offset(50, 46), 31), arabesque);
        for (final pt in const [
          Offset(18, 22),
          Offset(82, 22),
          Offset(18, 78),
          Offset(82, 78),
        ]) {
          canvas.drawPath(_octagram(pt, 7), _fill(c[2].withValues(alpha: 0.22)));
        }

      case 'bg_ramadan':
        canvas.drawPath(_crescent(const Offset(24, 24), 9), _fill(_gold));
        for (var i = 0; i < starsPos.length; i++) {
          canvas.drawPath(
            _star4(
              starsPos[i] + const Offset(6, 4),
              2.4 * tw(1 + i % 2, i * 0.9),
            ),
            _fill(Colors.white.withValues(alpha: 0.95)),
          );
        }

      case 'bg_paradise_garden':
        final hill1 = _fill(const Color(0xFF40916C).withValues(alpha: 0.36));
        final hill2 = _fill(const Color(0xFF52B788).withValues(alpha: 0.42));
        canvas.drawOval(const Rect.fromLTWH(-18, 70, 82, 42), hill1);
        canvas.drawOval(const Rect.fromLTWH(36, 74, 82, 40), hill2);
        for (final fp in const [
          Offset(16, 78),
          Offset(84, 80),
          Offset(22, 88),
          Offset(78, 90),
          Offset(14, 30),
          Offset(86, 26),
        ]) {
          for (var k = 0; k < 4; k++) {
            final a = k * math.pi / 2 + t * math.pi * 2 * 0.2;
            canvas.drawCircle(
              fp + Offset(math.cos(a) * 2.3, math.sin(a) * 2.3),
              1.9,
              _fill(c[2].withValues(alpha: 0.85)),
            );
          }
          canvas.drawCircle(fp, 1.3, _fill(_gold));
        }

      case 'bg_nabawi':
        // Siluet Kubah Hijau Masjid Nabawi & menara putih di latar belakang
        final minaret = _fill(Colors.white.withValues(alpha: 0.72));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(13, 30, 7, 55),
            const Radius.circular(2),
          ),
          minaret,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(80, 30, 7, 55),
            const Radius.circular(2),
          ),
          minaret,
        );
        final domeL = Path()
          ..moveTo(6, 82)
          ..quadraticBezierTo(24, 52, 42, 82)
          ..close();
        final domeR = Path()
          ..moveTo(58, 82)
          ..quadraticBezierTo(76, 52, 94, 82)
          ..close();
        final greenDome = _fill(c[2].withValues(alpha: 0.45));
        canvas.drawPath(domeL, greenDome);
        canvas.drawPath(domeR, greenDome);
        canvas.drawPath(_crescent(const Offset(16.5, 25), 2.8), _fill(_gold));
        canvas.drawPath(_crescent(const Offset(83.5, 25), 2.8), _fill(_gold));

      case 'bg_makkah':
        // Siluet cahaya Haram & kiswah emas Ka'bah di latar kiri-kanan
        for (var i = 0; i < 6; i++) {
          canvas.drawPath(
            _star4(starsPos[i], 2.2 * tw(1, i * 0.8)),
            _fill(_gold.withValues(alpha: 0.85)),
          );
        }
        final kaabaRect = RRect.fromRectAndRadius(
          const Rect.fromLTWH(9, 44, 22, 34),
          const Radius.circular(2),
        );
        canvas.drawRRect(kaabaRect, _fill(const Color(0xFF1A1D24)));
        canvas.drawRect(const Rect.fromLTWH(9, 51, 22, 3.6), _fill(_gold));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(21, 61, 4.5, 9),
            const Radius.circular(0.8),
          ),
          _fill(_gold),
        );
        // Menara Masjidil Haram di sisi kanan
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(80, 32, 7, 52),
            const Radius.circular(2),
          ),
          _fill(Colors.white.withValues(alpha: 0.35)),
        );
        canvas.drawPath(_crescent(const Offset(83.5, 27), 2.8), _fill(_gold));

      case 'bg_golden':
        canvas.save();
        canvas.translate(50, 45);
        canvas.rotate(t * math.pi * 2 / 3);
        for (var i = 0; i < 12; i++) {
          canvas.rotate(math.pi / 6);
          canvas.drawPath(
            Path()
              ..moveTo(0, 0)
              ..lineTo(-5, -70)
              ..lineTo(5, -70)
              ..close(),
            _fill(Colors.white.withValues(alpha: 0.26)),
          );
        }
        canvas.restore();
        canvas.drawPath(
          _crescent(const Offset(21, 24), 8.5),
          _fill(Colors.white.withValues(alpha: 0.88)),
        );
        for (var i = 0; i < 6; i++) {
          canvas.drawPath(
            _star4(starsPos[i], 3 * tw(2, i * 1.1)),
            _fill(Colors.white.withValues(alpha: 0.95)),
          );
        }
    }
    canvas.restore();
    canvas.drawPath(
      clip,
      _stroke(
        bg.id == 'bg_golden' ? _gold : Colors.white.withValues(alpha: 0.85),
        bg.id == 'bg_golden' ? 2.4 : 1.6,
      ),
    );
  }

  void _drawCloud(Canvas canvas, Offset o, double sc) {
    final p = _fill(Colors.white.withValues(alpha: 0.85));
    canvas.drawCircle(o, 6 * sc, p);
    canvas.drawCircle(o + Offset(7 * sc, 1.5), 4.6 * sc, p);
    canvas.drawCircle(o + Offset(-6 * sc, 2), 4 * sc, p);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: o + Offset(0, 4 * sc),
          width: 22 * sc,
          height: 6 * sc,
        ),
        Radius.circular(3 * sc),
      ),
      p,
    );
  }

  // ===================== BODY & OUTFITS (13 Gaya Vector) =====================
  void _bodyLayer(Canvas canvas) {
    final o = _outfit.colors;
    canvas.save();
    canvas.clipPath(_bodyPath);
    canvas.drawPath(_bodyPath, _fill(o[0]));
    canvas.drawPath(_bodyShade, _fill(o[1].withValues(alpha: 0.55)));
    _outfitDetails(canvas);
    canvas.restore();
    canvas.drawPath(_bodyPath, _stroke(_outline, 1.4));

    final acc = config.accessoryId;
    if (acc == 'acc_scarf') {
      _scarf(canvas);
    } else if (acc == 'acc_star_pin') {
      _starPin(canvas);
    } else if (acc == 'acc_crescent_medal') {
      _crescentMedal(canvas);
    }

    if (acc == 'acc_mushaf') {
      _mushaf(canvas);
      _armTo(canvas, AvatarAnchors.shoulderL, const Offset(40.5, 88));
      _armTo(canvas, AvatarAnchors.shoulderR, const Offset(59.5, 88));
    } else if (acc == 'acc_lantern') {
      _armFree(canvas, left: true);
      _lantern(canvas);
      _armTo(canvas, AvatarAnchors.shoulderR, const Offset(77.5, 78));
    } else if (acc == 'acc_tasbih_glow') {
      _armFree(canvas, left: true);
      _armTo(canvas, AvatarAnchors.shoulderR, const Offset(68.5, 84));
      _tasbihGlow(canvas, const Offset(68.5, 87));
    } else {
      _armFree(canvas, left: true);
      _armFree(canvas, left: false);
    }

    if (acc == 'acc_shoulder_dove') {
      _shoulderDove(canvas);
    }
  }

  void _outfitDetails(Canvas canvas) {
    final o = _outfit.colors;
    final id = config.outfitId;
    final trim = _fill(o[2]);

    switch (id) {
      case 'outfit_champion':
        final sash = Path()
          ..moveTo(31, 64)
          ..lineTo(40, 64)
          ..lineTo(74, 99)
          ..lineTo(62, 99)
          ..close();
        canvas.drawPath(sash, _fill(const Color(0xFFE5566B)));
        canvas.drawPath(sash, _stroke(_gold, 1.4));

      case 'outfit_ramadan':
        for (final p in const [
          Offset(38, 84),
          Offset(60, 79),
          Offset(63, 92),
          Offset(40, 95),
        ]) {
          canvas.drawPath(_star4(p, 3.0), trim);
        }
        canvas.drawPath(_crescent(const Offset(50, 90), 3.6), trim);

      case 'outfit_bright':
      case 'outfit_pastel_rose':
        canvas.drawRect(
          const Rect.fromLTWH(26, 93.5, 50, 2.4),
          _fill(o[2].withValues(alpha: 0.85)),
        );

      case 'outfit_koko_modern':
        // Panel vertikal modern di sisi kiri-kanan dada + saku
        canvas.drawRect(
          const Rect.fromLTWH(34, 65, 5.5, 35),
          _fill(o[2].withValues(alpha: 0.65)),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(56, 76, 8, 7),
            const Radius.circular(1.8),
          ),
          _stroke(o[2], 1.1),
        );

      case 'outfit_kurta':
        // Plaket dada panjang khas kurta + saku kecil
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(46.5, 66, 7, 19),
            const Radius.circular(2.5),
          ),
          _fill(o[2].withValues(alpha: 0.88)),
        );
        for (final y in [71.0, 76.0, 81.0]) {
          canvas.drawCircle(Offset(50, y), 1.1, _fill(o[1]));
        }

      case 'outfit_kurung_melayu':
        // Lis songket emas di kerah & sabuk bawah
        canvas.drawRect(const Rect.fromLTWH(26, 90, 48, 4.5), _fill(o[2]));
        for (var x = 31.0; x <= 69.0; x += 6.0) {
          canvas.drawPath(_star4(Offset(x, 92.2), 1.8), _fill(o[1]));
        }

      case 'outfit_sarung_set':
        // Selempang sarung tenun kotak-kotak di bahu & pinggang bawah
        final sarung = Path()
          ..moveTo(28, 86)
          ..lineTo(72, 86)
          ..lineTo(72, 100)
          ..lineTo(28, 100)
          ..close();
        canvas.drawPath(sarung, _fill(o[2]));
        final gridP = _stroke(const Color(0xFFFDE047).withValues(alpha: 0.7), 0.9);
        for (var x = 32.0; x <= 68.0; x += 6.0) {
          canvas.drawLine(Offset(x, 86), Offset(x, 100), gridP);
        }
        canvas.drawLine(const Offset(28, 91), const Offset(72, 91), gridP);
        canvas.drawLine(const Offset(28, 96), const Offset(72, 96), gridP);

      case 'outfit_rompi_santri':
        // Kemeja putih di bagian tengah dalam + rompi cokelat di kiri & kanan
        final shirtInner = Path()
          ..moveTo(41, 64)
          ..lineTo(59, 64)
          ..lineTo(54, 99.5)
          ..lineTo(46, 99.5)
          ..close();
        canvas.drawPath(shirtInner, _fill(o[2]));
        canvas.drawLine(
          const Offset(41, 64),
          const Offset(46, 99.5),
          _stroke(_gold, 1.1),
        );
        canvas.drawLine(
          const Offset(59, 64),
          const Offset(54, 99.5),
          _stroke(_gold, 1.1),
        );

      case 'outfit_batik_ceria':
        // Motif bunga kawung batik emas
        for (final y in [76.0, 86.0, 95.0]) {
          for (final x in [36.0, 45.0, 55.0, 64.0]) {
            canvas.drawCircle(
              Offset(x, y),
              2.2,
              _stroke(o[2].withValues(alpha: 0.8), 0.9),
            );
            canvas.drawCircle(Offset(x, y), 0.7, trim);
          }
        }

      case 'outfit_nabawi_emerald':
      case 'outfit_jubah_white':
        // Bordir bisht/jubah vertikal emas di kedua sisi tengah
        canvas.drawLine(
          const Offset(45.5, 66),
          const Offset(45.5, 99),
          _stroke(o[2], 1.6),
        );
        canvas.drawLine(
          const Offset(54.5, 66),
          const Offset(54.5, 99),
          _stroke(o[2], 1.6),
        );
    }

    // Kerah standar
    if (_girl) {
      final collar = Path()
        ..moveTo(40, 66)
        ..quadraticBezierTo(50, 75, 60, 66)
        ..close();
      canvas.drawPath(
        collar,
        _fill(o[2].withValues(alpha: id == 'outfit_champion' ? 1 : 0.85)),
      );
      canvas.drawPath(collar, _stroke(_outline.withValues(alpha: 0.5), 0.8));
      if (id != 'outfit_rompi_santri' && id != 'outfit_kurta') {
        final bow = Path()
          ..moveTo(50, 80)
          ..lineTo(44.5, 76.8)
          ..lineTo(44.5, 83.2)
          ..close()
          ..moveTo(50, 80)
          ..lineTo(55.5, 76.8)
          ..lineTo(55.5, 83.2)
          ..close();
        canvas.drawPath(bow, _fill(o[2]));
        canvas.drawPath(bow, _stroke(_outline.withValues(alpha: 0.55), 0.8));
        canvas.drawCircle(const Offset(50, 80), 1.5, _fill(o[1]));
      }
    } else {
      canvas.drawRRect(
        RRect.fromLTRBR(42, 65.5, 58, 70.5, const Radius.circular(2.4)),
        _fill(o[2].withValues(alpha: 0.9)),
      );
      if (id != 'outfit_kurta') {
        canvas.drawLine(
          const Offset(50, 70),
          const Offset(50, 99),
          _stroke(o[1], 1.1),
        );
        for (final y in const [75.5, 83.0, 90.5]) {
          canvas.drawCircle(Offset(54, y), 1.4, _fill(o[2]));
          canvas.drawCircle(
            Offset(54, y),
            1.4,
            _stroke(_outline.withValues(alpha: 0.6), 0.6),
          );
        }
      }
    }
  }

  void _armTo(Canvas canvas, Offset from, Offset to) {
    final sleeve = _outfit.colors[0];
    canvas.drawLine(from, to, _stroke(_outline, 11.4));
    canvas.drawLine(from, to, _stroke(sleeve, 9.2));
    canvas.drawCircle(to, 4.6, _fill(_outline));
    canvas.drawCircle(to, 3.6, _fill(_skinC));
  }

  void _armFree(Canvas canvas, {required bool left}) {
    final a = 0.42 + happy * 1.9;
    final dir = left ? -1.0 : 1.0;
    final from = left ? AvatarAnchors.shoulderL : AvatarAnchors.shoulderR;
    const len = 13.0;
    final to = from + Offset(dir * math.sin(a) * len, math.cos(a) * len);
    _armTo(canvas, from, to);
  }

  // ===================== BODY ACCESSORIES =====================
  void _mushaf(Canvas canvas) {
    final g = AvatarCatalog.require('acc_mushaf').colors[0];
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(50, 86), width: 25, height: 17),
      const Radius.circular(2.6),
    );
    canvas.drawRRect(r.shift(const Offset(0, 1.2)), _fill(Colors.white));
    canvas.drawRRect(r, _fill(g));
    canvas.drawRRect(r.deflate(1.8), _stroke(_gold, 0.9));
    canvas.drawPath(_star5(const Offset(50, 86), 3.6, 1.6), _fill(_gold));
    canvas.drawRRect(r, _stroke(_outline, 1.2));
  }

  void _lantern(Canvas canvas) {
    final pulse = 0.8 + 0.2 * math.sin(t * math.pi * 2 * 2);
    const c = Offset(78, 89.5);
    canvas.drawCircle(
      c,
      17,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFE27A).withValues(alpha: 0.65 * pulse),
            const Color(0x00FFE27A),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: 17)),
    );
    canvas.drawCircle(const Offset(78, 80.5), 2.6, _stroke(_gold, 1.3));
    final cap = RRect.fromLTRBR(
      74.5,
      81.2,
      81.5,
      83.6,
      const Radius.circular(1.2),
    );
    canvas.drawRRect(cap, _fill(_gold));
    final body = RRect.fromLTRBR(
      72.5,
      83.6,
      83.5,
      95.2,
      const Radius.circular(4),
    );
    canvas.drawRRect(
      body,
      _fill(
        Color.lerp(
          const Color(0xFFFFD45E),
          const Color(0xFFFFF3B0),
          pulse - 0.6,
        )!,
      ),
    );
    canvas.drawLine(
      const Offset(76.2, 84),
      const Offset(76.2, 95),
      _stroke(_gold, 0.9),
    );
    canvas.drawLine(
      const Offset(79.8, 84),
      const Offset(79.8, 95),
      _stroke(_gold, 0.9),
    );
    canvas.drawRRect(body, _stroke(_outline, 1.1));
    canvas.drawRRect(
      RRect.fromLTRBR(74.5, 95.2, 81.5, 97.6, const Radius.circular(1.2)),
      _fill(_gold),
    );
  }

  void _scarf(Canvas canvas) {
    final c = AvatarCatalog.require('acc_scarf').colors;
    final wrap = RRect.fromLTRBR(36, 65, 64, 73.5, const Radius.circular(4.5));
    final tail = RRect.fromLTRBR(53, 71, 61, 88, const Radius.circular(3.5));
    canvas.drawRRect(tail, _fill(c[0]));
    canvas.drawRect(const Rect.fromLTWH(53, 83, 8, 2.2), _fill(c[1]));
    canvas.drawRRect(tail, _stroke(_outline, 1.1));
    canvas.drawRRect(wrap, _fill(c[0]));
    canvas.drawLine(
      const Offset(38, 69.2),
      const Offset(62, 69.2),
      _stroke(c[1], 1.6),
    );
    canvas.drawRRect(wrap, _stroke(_outline, 1.2));
  }

  void _starPin(Canvas canvas) {
    const pos = Offset(59, 77);
    final star = _star5(pos, 5.2, 2.4);
    canvas.drawPath(star, _fill(_gold));
    canvas.drawPath(star, _stroke(_outline, 1.0));
    canvas.drawCircle(pos, 1.2, _fill(Colors.white));
  }

  void _crescentMedal(Canvas canvas) {
    final cols = AvatarCatalog.require('acc_crescent_medal').colors;
    final ribbon = Path()
      ..moveTo(42, 66)
      ..lineTo(50, 79)
      ..lineTo(58, 66);
    canvas.drawPath(ribbon, _stroke(cols[1], 2.8));
    const c = Offset(50, 82);
    canvas.drawCircle(c, 5.6, _fill(cols[0]));
    canvas.drawCircle(c, 5.6, _stroke(_outline, 1.1));
    canvas.drawPath(_crescent(c, 3.2), _fill(Colors.white));
  }

  void _tasbihGlow(Canvas canvas, Offset handCenter) {
    final cols = AvatarCatalog.require('acc_tasbih_glow').colors;
    final pulse = 0.75 + 0.25 * math.sin(t * math.pi * 4);
    final loopCenter = handCenter + const Offset(2, 4.5);
    canvas.drawCircle(
      loopCenter,
      11,
      Paint()
        ..shader = RadialGradient(
          colors: [
            cols[1].withValues(alpha: 0.55 * pulse),
            const Color(0x00FFE066),
          ],
        ).createShader(Rect.fromCircle(center: loopCenter, radius: 11)),
    );
    for (var i = 0; i < 10; i++) {
      final a = i * math.pi * 2 / 10;
      final p = loopCenter + Offset(math.cos(a) * 4.8, math.sin(a) * 6.0);
      canvas.drawCircle(p, 1.5, _fill(i == 5 ? cols[1] : cols[0]));
      canvas.drawCircle(p, 1.5, _stroke(_outline, 0.5));
    }
  }

  void _shoulderDove(Canvas canvas) {
    const base = Offset(25.5, 67.5);
    final body = Path()
      ..addOval(Rect.fromCenter(center: base, width: 10.5, height: 7.2));
    canvas.drawPath(body, _fill(Colors.white));
    canvas.drawPath(body, _stroke(_outline, 1.0));
    canvas.drawCircle(base + const Offset(3.8, -3.2), 3.4, _fill(Colors.white));
    canvas.drawCircle(
      base + const Offset(3.8, -3.2),
      3.4,
      _stroke(_outline, 1.0),
    );
    // paruh kecil & mata
    canvas.drawCircle(base + const Offset(4.8, -3.5), 0.7, _fill(_eyeDark));
    canvas.drawPath(
      Path()
        ..moveTo(base.dx + 6.8, base.dy - 3.6)
        ..lineTo(base.dx + 9.2, base.dy - 2.8)
        ..lineTo(base.dx + 6.8, base.dy - 2.1)
        ..close(),
      _fill(_gold),
    );
  }

  // ===================== HEAD =====================
  void _headLayer(Canvas canvas) {
    final skin = _skinC;
    for (final x in const [21.4, 78.6]) {
      canvas.drawCircle(Offset(x, 47), 4.4, _fill(skin));
      canvas.drawCircle(Offset(x, 47), 4.4, _stroke(_outline, 1.1));
      canvas.drawCircle(
        Offset(x, 47.4),
        2.0,
        _fill(_skinShade.withValues(alpha: 0.6)),
      );
    }
    canvas.drawPath(_headPath, _fill(skin));
    canvas.save();
    canvas.clipPath(_headPath);
    canvas.drawPath(_headShade, _fill(_skinShade.withValues(alpha: 0.5)));
    canvas.restore();

    if (!_girl) {
      canvas.save();
      canvas.clipPath(_headPath);
      canvas.drawPath(_hairBoy, _fill(_hair));
      canvas.drawPath(_hairBoy, _stroke(const Color(0xFF2F1D1A), 1.0));
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(40, 24), width: 14, height: 4.2),
        _fill(Colors.white.withValues(alpha: 0.14)),
      );
      canvas.restore();
    }

    _face(canvas);
    canvas.drawPath(_headPath, _stroke(_outline, 1.4));

    if (_girl) {
      _hijab(canvas);
    } else {
      _peci(canvas);
    }
    if (config.accessoryId == 'acc_hijab_butterfly') {
      _headButterflyFlower(canvas);
    }
    _glasses(canvas);
  }

  void _face(Canvas canvas) {
    final expr = config.expressionId;
    final excited = expr == 'expr_excited';
    final sweet = expr == 'expr_sweet';
    final calm = expr == 'expr_calm';
    final starry = expr == 'expr_starry';
    final isHappy = happy > 0.5;

    final blushA = sweet || starry ? 0.8 : 0.58;
    for (final x in const [31.5, 68.5]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 55.5), width: 9.6, height: 5.8),
        _fill(_blush.withValues(alpha: blushA)),
      );
    }

    double dy = (excited || starry) ? -1.6 : (sweet || calm ? 0.4 : 0.0);
    if (isHappy) dy = -1.2;
    final brow = _stroke(const Color(0xFF5A3E36), 1.7);
    canvas.drawPath(
      Path()
        ..moveTo(33.5, 37 + dy)
        ..quadraticBezierTo(39, 34 + dy, 44.5, 36.8 + dy),
      brow,
    );
    canvas.drawPath(
      Path()
        ..moveTo(55.5, 36.8 + dy)
        ..quadraticBezierTo(61, 34 + dy, 66.5, 37 + dy),
      brow,
    );

    _eye(
      canvas,
      AvatarAnchors.eyeL,
      excited: excited || starry,
      sweet: sweet,
      calm: calm,
      starry: starry,
      isHappy: isHappy,
      side: -1,
    );
    _eye(
      canvas,
      AvatarAnchors.eyeR,
      excited: excited || starry,
      sweet: sweet,
      calm: calm,
      starry: starry,
      isHappy: isHappy,
      side: 1,
    );

    canvas.drawPath(
      Path()
        ..moveTo(48.6, 52)
        ..quadraticBezierTo(50, 53.2, 51.4, 52),
      _stroke(_skinShade, 1.1),
    );

    _mouth(canvas, excited || isHappy || starry, (sweet || calm) && !isHappy);
  }

  void _eye(
    Canvas canvas,
    Offset c, {
    required bool excited,
    required bool sweet,
    required bool calm,
    required bool starry,
    required bool isHappy,
    required double side,
  }) {
    if (isHappy) {
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - 5.4, c.dy + 2.4)
          ..quadraticBezierTo(c.dx, c.dy - 6.2, c.dx + 5.4, c.dy + 2.4),
        _stroke(_eyeDark, 2.4),
      );
      return;
    }
    if (calm && blink < 0.5) {
      // Mata tenang melengkung lembut penuh kekhusyukan
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - 5.0, c.dy - 0.5)
          ..quadraticBezierTo(c.dx, c.dy + 4.2, c.dx + 5.0, c.dy - 0.5),
        _stroke(_eyeDark, 2.1),
      );
      return;
    }
    final open = (1 - 0.93 * blink).clamp(0.07, 1.0);
    final rx = excited ? 5.8 : (sweet ? 5.0 : 5.3);
    final ry = (excited ? 7.6 : (sweet ? 6.3 : 6.8)) * open;
    final rect = Rect.fromCenter(center: c, width: rx * 2, height: ry * 2);
    canvas.drawOval(rect, _fill(_eyeDark));
    if (open > 0.4) {
      canvas.save();
      canvas.clipPath(Path()..addOval(rect));
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(0, ry * 0.45),
          width: rx * 1.7,
          height: ry * 1.1,
        ),
        _fill(const Color(0xFF7A67C4).withValues(alpha: 0.75)),
      );
      canvas.restore();
      if (starry) {
        canvas.drawPath(
          _star4(c + Offset(-rx * 0.22, -ry * 0.25), 3.1),
          _fill(_gold),
        );
      } else {
        canvas.drawCircle(
          c + Offset(-rx * 0.34, -ry * 0.38),
          2.0,
          _fill(Colors.white),
        );
      }
      canvas.drawCircle(
        c + Offset(rx * 0.36, ry * 0.36),
        1.0,
        _fill(Colors.white),
      );
    }
    if (_girl) {
      canvas.drawLine(
        c + Offset(side * (rx - 0.4), -ry * 0.55),
        c + Offset(side * (rx + 2.0), -ry * 0.55 - 1.6),
        _stroke(_eyeDark, 1.3),
      );
    }
  }

  void _mouth(Canvas canvas, bool wide, bool sweetLine) {
    if (sweetLine) {
      canvas.drawPath(
        Path()
          ..moveTo(44.8, 57)
          ..quadraticBezierTo(50, 62, 55.2, 57),
        _stroke(_outline, 1.9),
      );
      return;
    }
    final w = wide ? 8.0 : 6.6;
    final h = wide ? 9.0 : 6.4;
    final y0 = AvatarAnchors.mouth.dy - 2.2;
    final m = Path()
      ..moveTo(50 - w, y0)
      ..quadraticBezierTo(50, y0 + 1.6, 50 + w, y0)
      ..quadraticBezierTo(50 + w - 1.4, y0 + h, 50, y0 + h)
      ..quadraticBezierTo(50 - w + 1.4, y0 + h, 50 - w, y0)
      ..close();
    canvas.drawPath(m, _fill(const Color(0xFF8E2F4A)));
    canvas.save();
    canvas.clipPath(m);
    canvas.drawRect(Rect.fromLTWH(40, y0 - 0.5, 20, 2.4), _fill(Colors.white));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(50, y0 + h),
        width: w * 1.3,
        height: h * 0.6,
      ),
      _fill(const Color(0xFFFF8FA6)),
    );
    canvas.restore();
    canvas.drawPath(m, _stroke(_outline, 1.2));
  }

  // ===================== HEADWEAR PUTRA (11 Gaya Vector) =====================
  void _peci(Canvas canvas) {
    final c = _headwear.colors;
    final id = config.headwearId;

    if (id == 'peci_sorban') {
      // Kubah kufi hijau di tengah + lilitan sorban putih berlipat
      final dome = Path()
        ..moveTo(31, 21)
        ..quadraticBezierTo(50, 3, 69, 21)
        ..close();
      canvas.drawPath(dome, _fill(c[2]));
      canvas.drawPath(dome, _stroke(_outline, 1.2));
      final turban = RRect.fromLTRBR(
        21.5,
        14.5,
        78.5,
        29.5,
        const Radius.circular(8),
      );
      canvas.drawRRect(turban, _fill(c[0]));
      final foldP = _stroke(c[1], 1.3);
      canvas.drawPath(
        Path()
          ..moveTo(24, 20)
          ..quadraticBezierTo(50, 25, 76, 18),
        foldP,
      );
      canvas.drawPath(
        Path()
          ..moveTo(24, 25)
          ..quadraticBezierTo(50, 17, 76, 24),
        foldP,
      );
      canvas.drawRRect(turban, _stroke(_outline, 1.4));
      return;
    }

    canvas.drawPath(_peciPath, _fill(c[0]));
    canvas.save();
    canvas.clipPath(_peciPath);
    canvas.drawRect(const Rect.fromLTWH(0, 21.5, 100, 20), _fill(c[1]));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(40, 14), width: 16, height: 4),
      _fill(Colors.white.withValues(alpha: 0.25)),
    );

    switch (id) {
      case 'peci_white_gold':
        canvas.drawRect(const Rect.fromLTWH(0, 22.5, 100, 1.6), _fill(c[2]));
        for (var i = 0; i < 5; i++) {
          canvas.drawPath(_star4(Offset(34 + i * 8.0, 17), 2.3), _fill(c[2]));
        }
      case 'peci_kufi_knit':
        final knit = _stroke(c[2].withValues(alpha: 0.45), 0.9);
        for (var x = 24.0; x <= 78.0; x += 5.0) {
          canvas.drawLine(Offset(x, 6), Offset(x - 6, 30), knit);
          canvas.drawLine(Offset(x - 6, 6), Offset(x, 30), knit);
        }
      case 'peci_batik':
        canvas.drawRect(const Rect.fromLTWH(0, 23, 100, 1.4), _fill(c[2]));
        for (var x = 31.0; x <= 69.0; x += 7.6) {
          canvas.drawCircle(Offset(x, 17.5), 2.4, _stroke(c[2], 0.9));
          canvas.drawCircle(Offset(x, 17.5), 0.8, _fill(c[2]));
        }
      case 'peci_blangkon':
        // Lipatan silang ikat kepala tradisional Nusantara
        final fold = _stroke(c[2], 1.5);
        canvas.drawLine(const Offset(26, 26), const Offset(54, 11), fold);
        canvas.drawLine(const Offset(74, 26), const Offset(46, 11), fold);
      case 'peci_hafidz_crown':
      case 'peci_black':
        canvas.drawRect(const Rect.fromLTWH(0, 22.5, 100, 1.6), _fill(c[2]));
    }
    canvas.restore();
    canvas.drawPath(_peciPath, _stroke(_outline, 1.4));

    if (id == 'peci_blangkon') {
      // Simpul mondolan kecil di sisi kanan belakang
      canvas.drawCircle(const Offset(75.5, 22), 3.6, _fill(c[0]));
      canvas.drawCircle(const Offset(75.5, 22), 3.6, _stroke(_outline, 1.1));
    }

    if (id == 'peci_hafidz_crown') {
      final crown = Path()
        ..moveTo(36, 13)
        ..lineTo(34, 3.5)
        ..lineTo(42, 8)
        ..lineTo(50, 1)
        ..lineTo(58, 8)
        ..lineTo(66, 3.5)
        ..lineTo(64, 13)
        ..quadraticBezierTo(50, 15.5, 36, 13)
        ..close();
      canvas.drawPath(crown, _fill(_gold));
      canvas.drawPath(crown, _stroke(_outline, 1.2));
      canvas.drawCircle(
        const Offset(50, 9),
        1.8,
        _fill(const Color(0xFFE5566B)),
      );
      canvas.drawCircle(
        const Offset(41.5, 10.4),
        1.2,
        _fill(const Color(0xFF4FC3F7)),
      );
      canvas.drawCircle(
        const Offset(58.5, 10.4),
        1.2,
        _fill(const Color(0xFF4FC3F7)),
      );
    }
  }

  // ===================== HEADWEAR PUTRI (9 Gaya Vector) =====================
  void _hijab(Canvas canvas) {
    final c = _headwear.colors;
    final id = config.headwearId;
    canvas.drawPath(_hijabFrame, _fill(c[0]));
    canvas.save();
    canvas.clipPath(_hijabFrame);
    canvas.drawPath(_hijabHole, _stroke(c[1].withValues(alpha: 0.85), 4.4));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(66, 70), width: 44, height: 18),
      _fill(c[1].withValues(alpha: 0.35)),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(36, 15), width: 16, height: 4.4),
      _fill(Colors.white.withValues(alpha: 0.35)),
    );

    // Pet / visor bergo ceria di dahi atas
    if (id == 'hijab_sky' || id == 'hijab_peach') {
      final visor = Path()
        ..moveTo(28, 30)
        ..quadraticBezierTo(50, 17, 72, 30)
        ..quadraticBezierTo(50, 23.5, 28, 30)
        ..close();
      canvas.drawPath(visor, _fill(c[2].withValues(alpha: 0.7)));
    }

    // Lipatan drape pashmina
    final fold = _stroke(c[1].withValues(alpha: 0.75), 1.1);
    canvas.drawPath(
      Path()
        ..moveTo(31, 62)
        ..quadraticBezierTo(29, 70, 27, 77),
      fold,
    );
    canvas.drawPath(
      Path()
        ..moveTo(69, 62)
        ..quadraticBezierTo(71, 70, 73, 77),
      fold,
    );
    if (id == 'hijab_lavender' || id == 'hijab_sage') {
      canvas.drawPath(
        Path()
          ..moveTo(23, 66)
          ..quadraticBezierTo(50, 77, 77, 64),
        _stroke(c[1], 1.5),
      );
      const dots = [
        Offset(24, 40),
        Offset(76, 36),
        Offset(30, 24),
        Offset(70, 22),
        Offset(50, 12),
      ];
      for (final d in dots) {
        canvas.drawCircle(d, 1.4, _fill(Colors.white.withValues(alpha: 0.85)));
      }
    }
    if (id == 'hijab_maroon_velvet') {
      canvas.drawPath(_hijabOuter.shift(const Offset(0, -1.5)), _stroke(_gold, 1.5));
    }
    canvas.restore();
    canvas.drawPath(_hijabHole, _stroke(_outline.withValues(alpha: 0.75), 1.1));
    canvas.drawPath(_hijabOuter, _stroke(_outline, 1.4));

    switch (id) {
      case 'hijab_mint':
      case 'hijab_maroon_velvet':
        final cr = _crescent(const Offset(68, 63.5), 4.2);
        canvas.drawPath(cr, _fill(_gold));
        canvas.drawPath(cr, _stroke(_outline, 0.8));
        canvas.drawPath(_star4(const Offset(71.5, 61), 1.8), _fill(_gold));
      case 'hijab_white_gold':
        const bc = Offset(71, 20);
        final bow = Path()
          ..moveTo(bc.dx, bc.dy)
          ..lineTo(bc.dx - 9, bc.dy - 5)
          ..lineTo(bc.dx - 8, bc.dy + 5.5)
          ..close()
          ..moveTo(bc.dx, bc.dy)
          ..lineTo(bc.dx + 9, bc.dy - 5)
          ..lineTo(bc.dx + 8, bc.dy + 5.5)
          ..close();
        canvas.drawPath(bow, _fill(_gold));
        canvas.drawPath(bow, _stroke(_outline, 1.0));
        canvas.drawCircle(bc, 2.6, _fill(const Color(0xFFFFE08A)));
        canvas.drawCircle(bc, 2.6, _stroke(_outline, 0.9));
      case 'hijab_tiara':
        canvas.drawPath(
          Path()
            ..moveTo(27, 29)
            ..quadraticBezierTo(50, 12.5, 73, 29),
          _stroke(_outline, 4.4),
        );
        canvas.drawPath(
          Path()
            ..moveTo(27, 29)
            ..quadraticBezierTo(50, 12.5, 73, 29),
          _stroke(_gold, 2.6),
        );
        for (final p in [
          [
            const Offset(45.5, 17.2),
            const Offset(50, 6),
            const Offset(54.5, 17.2),
          ],
          [
            const Offset(33.5, 22.2),
            const Offset(37, 13.5),
            const Offset(41.5, 19.2),
          ],
          [
            const Offset(58.5, 19.2),
            const Offset(63, 13.5),
            const Offset(66.5, 22.2),
          ],
        ]) {
          final tri = Path()
            ..moveTo(p[0].dx, p[0].dy)
            ..lineTo(p[1].dx, p[1].dy)
            ..lineTo(p[2].dx, p[2].dy)
            ..close();
          canvas.drawPath(tri, _fill(_gold));
          canvas.drawPath(tri, _stroke(_outline, 1.0));
        }
        canvas.drawCircle(
          const Offset(50, 14),
          1.9,
          _fill(const Color(0xFFFF6FA5)),
        );
        canvas.drawCircle(
          const Offset(37.4, 18.6),
          1.2,
          _fill(const Color(0xFF4FC3F7)),
        );
        canvas.drawCircle(
          const Offset(62.6, 18.6),
          1.2,
          _fill(const Color(0xFF4FC3F7)),
        );
    }
  }

  void _headButterflyFlower(Canvas canvas) {
    final cols = AvatarCatalog.require('acc_hijab_butterfly').colors;
    const pos = Offset(72, 24);
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * 2 / 5;
      canvas.drawCircle(
        pos + Offset(math.cos(a) * 3.1, math.sin(a) * 3.1),
        2.5,
        _fill(cols[0]),
      );
    }
    canvas.drawCircle(pos, 1.8, _fill(cols[1]));
    canvas.drawCircle(pos, 1.8, _stroke(_outline, 0.7));
  }

  void _glasses(Canvas canvas) {
    final acc = config.accessoryId;
    if (acc != 'acc_round_glasses' && acc != 'acc_star_glasses') return;
    final col = AvatarCatalog.require(acc).colors[0];
    final lens = _fill(Colors.white.withValues(alpha: 0.2));
    final frameP = _stroke(col, 1.8);
    final eyes = [AvatarAnchors.eyeL, AvatarAnchors.eyeR];
    if (acc == 'acc_round_glasses') {
      for (final e in eyes) {
        canvas.drawCircle(e, 8.4, lens);
        canvas.drawCircle(e, 8.4, frameP);
        canvas.drawArc(
          Rect.fromCircle(center: e, radius: 5.8),
          math.pi * 1.1,
          math.pi * 0.35,
          false,
          _stroke(Colors.white.withValues(alpha: 0.8), 1.1),
        );
      }
      canvas.drawPath(
        Path()
          ..moveTo(47.4, 45)
          ..quadraticBezierTo(50, 43, 52.6, 45),
        frameP,
      );
      canvas.drawLine(
        const Offset(30.6, 44.5),
        const Offset(25.5, 42.8),
        frameP,
      );
      canvas.drawLine(
        const Offset(69.4, 44.5),
        const Offset(74.5, 42.8),
        frameP,
      );
    } else {
      for (final e in eyes) {
        final star = _star5(e + const Offset(0, 0.8), 11.4, 7.6);
        canvas.drawPath(star, lens);
        canvas.drawPath(star, _stroke(_outline, 3.6));
        canvas.drawPath(star, frameP);
      }
      canvas.drawLine(const Offset(48.5, 45), const Offset(51.5, 45), frameP);
    }
  }

  void _sparkles(Canvas canvas) {
    const n = 14;
    for (var i = 0; i < n; i++) {
      final delay = (i % 4) * 0.08;
      final lt = ((sparkleT - delay) / 0.7).clamp(0.0, 1.0);
      if (lt <= 0 || lt >= 1) continue;
      final e = Curves.easeOutCubic.transform(lt);
      final ang = i / n * math.pi * 2 + (i % 3) * 0.2;
      final r0 = 12 + (i % 4) * 2.5;
      final dist = 12 + (i % 5) * 3.0;
      final pos = Offset(
        50 + math.cos(ang) * (r0 + dist * e),
        36 + math.sin(ang) * (r0 + dist * e) * 0.9 - lt * 8,
      );
      final size = (3.0 + (i % 3) * 1.2) * math.sin(math.pi * lt);
      final col = i.isEven ? const Color(0xFFFFC107) : const Color(0xFFFFE066);
      canvas.drawPath(_star4(pos, size * 1.5), _fill(col));
      canvas.drawPath(
        _star4(pos, size * 1.5),
        _stroke(const Color(0xFFE08300), 0.5),
      );
      canvas.drawCircle(pos, size * 0.28, _fill(Colors.white));
    }
  }

  @override
  bool shouldRepaint(covariant AvatarPainter old) =>
      old.config != config ||
      old.t != t ||
      old.breath != breath ||
      old.sway != sway ||
      old.blink != blink ||
      old.happy != happy ||
      old.jump != jump ||
      old.squash != squash ||
      old.sparkleT != sparkleT ||
      old.frame != frame ||
      old.showBackground != showBackground;
}
