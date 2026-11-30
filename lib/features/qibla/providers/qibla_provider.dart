import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../domain/qibla_math.dart';

@immutable
class QiblaState {
  const QiblaState({
    required this.latitude,
    required this.longitude,
    required this.locationLabel,
    required this.isUsingGps,
    required this.isLoadingLocation,
    required this.qiblaBearing,
    required this.distanceKm,
    required this.compassHeading,
    required this.hasCompassSensor,
    this.statusMessage,
  });

  final double latitude;
  final double longitude;
  final String locationLabel;
  final bool isUsingGps;
  final bool isLoadingLocation;
  final double qiblaBearing;
  final double distanceKm;
  final double? compassHeading;
  final bool hasCompassSensor;
  final String? statusMessage;

  /// Selisih absolut arah hadap HP terhadap arah Kiblat (`0°..180°`).
  double get deltaToQiblaAbs {
    if (compassHeading == null) return 180.0;
    return QiblaMath.shortestSignedDelta(
      currentHeading: compassHeading!,
      targetBearing: qiblaBearing,
    ).abs();
  }

  /// Bernilai `true` bila bagian atas HP sudah lurus menghadap Kiblat (`<= 5°`).
  bool get isAlignedWithQibla =>
      compassHeading != null && deltaToQiblaAbs <= 5.0;

  factory QiblaState.initial() {
    final defaultCity = QiblaMath.cityPresets.first; // Jakarta
    return QiblaState(
      latitude: defaultCity.latitude,
      longitude: defaultCity.longitude,
      locationLabel: '${defaultCity.name} (Default)',
      isUsingGps: false,
      isLoadingLocation: false,
      qiblaBearing: QiblaMath.calculateQiblaBearing(
        latitude: defaultCity.latitude,
        longitude: defaultCity.longitude,
      ),
      distanceKm: QiblaMath.calculateDistanceToKaabaKm(
        latitude: defaultCity.latitude,
        longitude: defaultCity.longitude,
      ),
      compassHeading: null,
      hasCompassSensor: true,
      statusMessage: 'Ketuk "Perbarui Lokasi GPS" untuk akurasi titik Anda.',
    );
  }

  QiblaState copyWith({
    double? latitude,
    double? longitude,
    String? locationLabel,
    bool? isUsingGps,
    bool? isLoadingLocation,
    double? qiblaBearing,
    double? distanceKm,
    double? compassHeading,
    bool? hasCompassSensor,
    String? statusMessage,
  }) {
    return QiblaState(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationLabel: locationLabel ?? this.locationLabel,
      isUsingGps: isUsingGps ?? this.isUsingGps,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      qiblaBearing: qiblaBearing ?? this.qiblaBearing,
      distanceKm: distanceKm ?? this.distanceKm,
      compassHeading: compassHeading ?? this.compassHeading,
      hasCompassSensor: hasCompassSensor ?? this.hasCompassSensor,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }
}

final qiblaProvider = NotifierProvider<QiblaNotifier, QiblaState>(
  QiblaNotifier.new,
);

class QiblaNotifier extends Notifier<QiblaState> {
  StreamSubscription<CompassEvent>? _compassSub;
  bool _wasAligned = false;

  @override
  QiblaState build() {
    ref.onDispose(() {
      unawaited(_compassSub?.cancel());
    });
    Future.microtask(() {
      if (!ref.mounted) return;
      _startCompassListener();
      unawaited(refreshGpsLocation(silentIfDenied: true));
    });
    return QiblaState.initial();
  }

  void _startCompassListener() {
    try {
      final stream = FlutterCompass.events;
      if (stream == null) {
        state = state.copyWith(hasCompassSensor: false);
        return;
      }
      _compassSub = stream.listen(
        (event) {
          final raw = event.heading;
          if (raw == null || raw.isNaN) return;
          final normalized = QiblaMath.normalizeDegrees(raw);
          final prev = state.compassHeading;
          final smoothed = prev == null
              ? normalized
              : QiblaMath.smoothAngle(previous: prev, next: normalized);

          state = state.copyWith(
            compassHeading: smoothed,
            hasCompassSensor: true,
          );

          final alignedNow = state.isAlignedWithQibla;
          if (alignedNow && !_wasAligned) {
            HapticFeedback.mediumImpact();
          }
          _wasAligned = alignedNow;
        },
        onError: (_) {
          state = state.copyWith(hasCompassSensor: false);
        },
      );
    } on MissingPluginException {
      // Aman di lingkungan widget test.
    } catch (_) {
      state = state.copyWith(hasCompassSensor: false);
    }
  }

  /// Meminta izin lokasi Android & mengambil koordinat GPS terkini.
  Future<void> refreshGpsLocation({bool silentIfDenied = false}) async {
    state = state.copyWith(
      isLoadingLocation: true,
      statusMessage: 'Mencari sinyal lokasi GPS...',
    );

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!ref.mounted) return;
      if (!serviceEnabled) {
        state = state.copyWith(
          isLoadingLocation: false,
          statusMessage:
              'GPS HP sedang nonaktif. Menggunakan kota pilihan atau aktifkan GPS.',
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (!ref.mounted) return;
      if (permission == LocationPermission.denied && !silentIfDenied) {
        permission = await Geolocator.requestPermission();
        if (!ref.mounted) return;
      } else if (permission == LocationPermission.denied && silentIfDenied) {
        state = state.copyWith(
          isLoadingLocation: false,
          statusMessage:
              'Ketuk tombol "GPS" untuk menghitung arah Kiblat tepat dari posisimu.',
        );
        return;
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        state = state.copyWith(
          isLoadingLocation: false,
          statusMessage:
              'Izin lokasi belum diberikan. Kamu tetap bisa memilih kotamu di bawah!',
        );
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (!ref.mounted) return;

      final bearing = QiblaMath.calculateQiblaBearing(
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
      final dist = QiblaMath.calculateDistanceToKaabaKm(
        latitude: pos.latitude,
        longitude: pos.longitude,
      );

      state = state.copyWith(
        latitude: pos.latitude,
        longitude: pos.longitude,
        locationLabel:
            'GPS Aktif (${pos.latitude.toStringAsFixed(3)}, ${pos.longitude.toStringAsFixed(3)})',
        isUsingGps: true,
        isLoadingLocation: false,
        qiblaBearing: bearing,
        distanceKm: dist,
        statusMessage: 'Lokasi GPS berhasil ditemukan! Putar HP mendatar.',
      );
    } on MissingPluginException {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoadingLocation: false,
        statusMessage: 'Menggunakan preset lokasi kota.',
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoadingLocation: false,
        statusMessage:
            'Sinyal GPS di dalam ruangan lemah. Silakan pilih kota terdekat atau coba lagi.',
      );
    }
  }

  /// Memilih preset kota di Indonesia secara manual/offline.
  void selectCityPreset(IndonesianCityPreset city) {
    final bearing = QiblaMath.calculateQiblaBearing(
      latitude: city.latitude,
      longitude: city.longitude,
    );
    final dist = QiblaMath.calculateDistanceToKaabaKm(
      latitude: city.latitude,
      longitude: city.longitude,
    );
    state = state.copyWith(
      latitude: city.latitude,
      longitude: city.longitude,
      locationLabel: 'Kota ${city.name}',
      isUsingGps: false,
      qiblaBearing: bearing,
      distanceKm: dist,
      statusMessage: 'Arah Kiblat dihitung untuk wilayah ${city.name}.',
    );
  }

  /// Simulasi sudut kompas manual (berguna saat pengujian atau bila perangkat tanpa magnetometer).
  void setSimulatedHeading(double heading) {
    state = state.copyWith(
      compassHeading: QiblaMath.normalizeDegrees(heading),
    );
  }
}
