import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../domain/qibla_math.dart';
import '../../providers/qibla_provider.dart';

/// Layar Kompas Arah Kiblat berbasis sensor magnetik HP & GPS Android.
class QiblaCompassScreen extends ConsumerWidget {
  const QiblaCompassScreen({super.key, this.embeddedInHub = false});

  final bool embeddedInHub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(qiblaProvider);
    final notifier = ref.read(qiblaProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    final heading = state.compassHeading ?? 0.0;
    final isAligned = state.isAlignedWithQibla;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Row(
          children: [
            if (!embeddedInHub) ...[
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
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                'Kompas Arah Kiblat',
                style: textTheme.headlineMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            BouncyTapWrapper(
                semanticLabel: 'Pilih Kota Lokasi',
                onTap: () => _showCityPickerSheet(context, notifier),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder, width: 1.5),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_city_rounded,
                        size: 18,
                        color: AppColors.primaryDark,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Kota',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Kartu Lokasi & Tombol Aktifkan GPS
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: state.isUsingGps
                            ? AppColors.primary
                            : AppColors.cardBorder,
                        width: 1.6,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              state.isUsingGps
                                  ? Icons.my_location_rounded
                                  : Icons.place_rounded,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    state.locationLabel,
                                    style: textTheme.titleMedium,
                                  ),
                                  Text(
                                    'Sudut Kiblat: ${state.qiblaBearing.toStringAsFixed(1)}° • Jarak Ka\'bah: ${state.distanceKm.round()} km',
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: state.isLoadingLocation
                                  ? null
                                  : () => notifier.refreshGpsLocation(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                              ),
                              icon: const Icon(
                                Icons.gps_fixed_rounded,
                                size: 17,
                              ),
                              label: Text(
                                state.isLoadingLocation ? 'Mencari...' : 'GPS',
                              ),
                            ),
                          ],
                        ),
                        if (state.statusMessage != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            state.statusMessage!,
                            style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Status Lurus Menghadap Kiblat
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isAligned
                          ? const Color(0xFFD8F8E8)
                          : AppColors.secondarySoft,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isAligned
                            ? AppColors.primary
                            : AppColors.secondary,
                        width: 1.8,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isAligned
                              ? Icons.check_circle_rounded
                              : Icons.explore_rounded,
                          color: isAligned
                              ? AppColors.primaryDark
                              : AppColors.accentDark,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            state.compassHeading == null
                                ? 'Pegang HP mendatar & gerakkan membentuk angka 8 bila perlu kalibrasi'
                                : isAligned
                                ? 'Alhamdulillah! Kamu sudah tepat menghadap Kiblat!'
                                : 'Putar HP hingga ikon Ka\'bah lurus di tanda panah atas (${heading.round()}°)',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Dial Vektor Kompas Kiblat
                  Center(
                    child: SizedBox(
                      width: 288,
                      height: 288,
                      child: CustomPaint(
                        painter: _QiblaCompassDialPainter(
                          compassHeadingDeg: heading,
                          qiblaBearingDeg: state.qiblaBearing,
                          isAligned: isAligned,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Slider bantu jika perangkat tanpa sensor magnetik / untuk edukasi sudut
                  if (!state.hasCompassSensor || state.compassHeading == null)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Simulasi Putar Arah Utara HP (Bila Sensor Belum Aktif):',
                            style: textTheme.bodyMedium,
                          ),
                          Slider(
                            value: heading.clamp(0.0, 359.0),
                            min: 0,
                            max: 359,
                            activeColor: AppColors.primary,
                            onChanged: notifier.setSimulatedHeading,
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      );

    if (embeddedInHub) return content;
    return CurvedSafeScaffold(
      verticalPadding: CurvedSafePadding.verticalStandard,
      body: content,
    );
  }

  void _showCityPickerSheet(BuildContext context, QiblaNotifier notifier) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CurvedSafePadding.horizontalMin,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Kota Lokasi di Indonesia',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    itemCount: QiblaMath.cityPresets.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) {
                      final city = QiblaMath.cityPresets[i];
                      final bearing = QiblaMath.calculateQiblaBearing(
                        latitude: city.latitude,
                        longitude: city.longitude,
                      );
                      return ListTile(
                        tileColor: AppColors.surfaceCard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: AppColors.cardBorder),
                        ),
                        leading: const Icon(
                          Icons.location_on_rounded,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          city.name,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: Text(
                          '${bearing.toStringAsFixed(1)}°',
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            color: AppColors.primaryDark,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(sheetCtx).pop();
                          notifier.selectCityPreset(city);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QiblaCompassDialPainter extends CustomPainter {
  const _QiblaCompassDialPainter({
    required this.compassHeadingDeg,
    required this.qiblaBearingDeg,
    required this.isAligned,
  });

  final double compassHeadingDeg;
  final double qiblaBearingDeg;
  final bool isAligned;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.45;

    // Lingkaran dasar piringan kompas
    canvas.drawCircle(
      center,
      outerRadius + 8,
      Paint()
        ..color = isAligned
            ? AppColors.primary.withValues(alpha: 0.22)
            : AppColors.secondary.withValues(alpha: 0.20),
    );
    canvas.drawCircle(
      center,
      outerRadius,
      Paint()..color = AppColors.surfaceCard,
    );
    canvas.drawCircle(
      center,
      outerRadius,
      Paint()
        ..color = isAligned ? AppColors.primary : AppColors.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0,
    );

    // Indikator panah tetap di puncak atas HP (arah hadap perangkat)
    final topMarkerPath = Path()
      ..moveTo(center.dx, center.dy - outerRadius - 12)
      ..lineTo(center.dx - 9, center.dy - outerRadius + 2)
      ..lineTo(center.dx + 9, center.dy - outerRadius + 2)
      ..close();
    canvas.drawPath(
      topMarkerPath,
      Paint()..color = isAligned ? AppColors.primary : AppColors.streakFlame,
    );

    // Putar piringan mata angin berlawanan arah heading HP
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-compassHeadingDeg * (math.pi / 180.0));

    // Garis derajat kelipatan 15°
    final tickPaint = Paint()
      ..color = AppColors.textSecondary.withValues(alpha: 0.35)
      ..strokeWidth = 1.5;
    for (int deg = 0; deg < 360; deg += 15) {
      final rad = deg * (math.pi / 180.0);
      final inner = deg % 90 == 0 ? outerRadius - 18 : outerRadius - 10;
      canvas.drawLine(
        Offset(math.sin(rad) * inner, -math.cos(rad) * inner),
        Offset(
          math.sin(rad) * (outerRadius - 3),
          -math.cos(rad) * (outerRadius - 3),
        ),
        tickPaint,
      );
    }

    // Huruf mata angin U (Utara), T, S, B
    const cardinals = <(String, double, Color)>[
      ('U', 0, AppColors.streakFlame),
      ('T', 90, AppColors.textPrimary),
      ('S', 180, AppColors.textPrimary),
      ('B', 270, AppColors.textPrimary),
    ];
    for (final c in cardinals) {
      final rad = c.$2 * (math.pi / 180.0);
      final pos = Offset(
        math.sin(rad) * (outerRadius - 34),
        -math.cos(rad) * (outerRadius - 34),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: c.$1,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: c.$3,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }

    // Jarum emas penunjuk arah Kiblat (Ka'bah)
    canvas.save();
    canvas.rotate(qiblaBearingDeg * (math.pi / 180.0));

    final needlePaint = Paint()
      ..color = isAligned ? AppColors.primary : AppColors.accent
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      const Offset(0, 18),
      Offset(0, -(outerRadius - 42)),
      needlePaint,
    );

    // Ikon kotak Ka'bah hitam berpita emas di ujung jarum Kiblat
    final kaabaCenter = Offset(0, -(outerRadius - 26));
    final kaabaRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: kaabaCenter, width: 26, height: 26),
      const Radius.circular(5),
    );
    canvas.drawRRect(kaabaRect, Paint()..color = const Color(0xFF1F2430));
    canvas.drawLine(
      Offset(kaabaCenter.dx - 11, kaabaCenter.dy - 4),
      Offset(kaabaCenter.dx + 11, kaabaCenter.dy - 4),
      Paint()
        ..color = AppColors.starGold
        ..strokeWidth = 3.2,
    );

    canvas.restore();
    canvas.restore();

    // Poros tengah kompas
    canvas.drawCircle(center, 10, Paint()..color = AppColors.textPrimary);
    canvas.drawCircle(center, 5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _QiblaCompassDialPainter oldDelegate) {
    return oldDelegate.compassHeadingDeg != compassHeadingDeg ||
        oldDelegate.qiblaBearingDeg != qiblaBearingDeg ||
        oldDelegate.isAligned != isAligned;
  }
}
