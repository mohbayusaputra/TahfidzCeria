import 'dart:math' as math;
import 'package:flutter/foundation.dart';

/// Preset kota besar di Indonesia sebagai fallback instan jika GPS di dalam
/// ruangan lemah atau dimatikan oleh orang tua.
@immutable
class IndonesianCityPreset {
  const IndonesianCityPreset({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final double latitude;
  final double longitude;
}

/// Perhitungan geodesik presisi arah Kiblat (Ka'bah, Masjidil Haram) & jarak.
abstract final class QiblaMath {
  static const double kaabaLatitude = 21.422487;
  static const double kaabaLongitude = 39.826206;

  static const List<IndonesianCityPreset> cityPresets = [
    IndonesianCityPreset(
      name: 'Jakarta',
      latitude: -6.2088,
      longitude: 106.8456,
    ),
    IndonesianCityPreset(
      name: 'Pekanbaru',
      latitude: 0.5071,
      longitude: 101.4478,
    ),
    IndonesianCityPreset(
      name: 'Medan',
      latitude: 3.5952,
      longitude: 98.6722,
    ),
    IndonesianCityPreset(
      name: 'Bandung',
      latitude: -6.9175,
      longitude: 107.6191,
    ),
    IndonesianCityPreset(
      name: 'Yogyakarta',
      latitude: -7.7956,
      longitude: 110.3695,
    ),
    IndonesianCityPreset(
      name: 'Surabaya',
      latitude: -7.2575,
      longitude: 112.7521,
    ),
    IndonesianCityPreset(
      name: 'Balikpapan',
      latitude: -1.2379,
      longitude: 116.8529,
    ),
    IndonesianCityPreset(
      name: 'Makassar',
      latitude: -5.1477,
      longitude: 119.4327,
    ),
    IndonesianCityPreset(
      name: 'Denpasar',
      latitude: -8.6705,
      longitude: 115.2126,
    ),
    IndonesianCityPreset(
      name: 'Jayapura',
      latitude: -2.5916,
      longitude: 140.6690,
    ),
  ];

  static double _degToRad(double deg) => deg * (math.pi / 180.0);
  static double _radToDeg(double rad) => rad * (180.0 / math.pi);

  /// Menghitung sudut Kiblat (0°–360° searah jarum jam dari Utara Sejati).
  static double calculateQiblaBearing({
    required double latitude,
    required double longitude,
  }) {
    final latU = _degToRad(latitude);
    final lonU = _degToRad(longitude);
    final latK = _degToRad(kaabaLatitude);
    final lonK = _degToRad(kaabaLongitude);

    final dLon = lonK - lonU;
    final y = math.sin(dLon) * math.cos(latK);
    final x =
        math.cos(latU) * math.sin(latK) -
        math.sin(latU) * math.cos(latK) * math.cos(dLon);

    final rawBearing = _radToDeg(math.atan2(y, x));
    return normalizeDegrees(rawBearing);
  }

  /// Menghitung jarak garis lengkung bumi (Haversine) ke Ka'bah dalam kilometer.
  static double calculateDistanceToKaabaKm({
    required double latitude,
    required double longitude,
  }) {
    const double earthRadiusKm = 6371.0;
    final dLat = _degToRad(kaabaLatitude - latitude);
    final dLon = _degToRad(kaabaLongitude - longitude);

    final lat1 = _degToRad(latitude);
    final lat2 = _degToRad(kaabaLatitude);

    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLon / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  /// Menormalisasi sudut sembarang ke rentang `[0, 360)`.
  static double normalizeDegrees(double degrees) {
    final mod = degrees % 360.0;
    return mod < 0 ? mod + 360.0 : mod;
  }

  /// Selisih sudut terpendek bertanda `[-180, +180]` dari `currentHeading` ke `targetBearing`.
  static double shortestSignedDelta({
    required double currentHeading,
    required double targetBearing,
  }) {
    final diff = normalizeDegrees(targetBearing - currentHeading);
    return diff > 180.0 ? diff - 360.0 : diff;
  }

  /// Smoothing sudut dengan memperhatikan batas 0°/360° agar jarum tidak berputar balik.
  static double smoothAngle({
    required double previous,
    required double next,
    double alpha = 0.22,
  }) {
    final delta = shortestSignedDelta(
      currentHeading: previous,
      targetBearing: next,
    );
    return normalizeDegrees(previous + (delta * alpha));
  }
}
