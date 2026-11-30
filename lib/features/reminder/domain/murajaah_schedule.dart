import 'package:flutter/foundation.dart';

/// Model satu jadwal harian Pengingat Murajaah Ceria (tersimpan lokal/offline).
@immutable
class MurajaahSchedule {
  const MurajaahSchedule({
    required this.id,
    required this.label,
    required this.hour,
    required this.minute,
    required this.isEnabled,
    required this.cheerMessage,
  });

  final int id;
  final String label;
  final int hour;
  final int minute;
  final bool isEnabled;
  final String cheerMessage;

  String get formattedTime {
    final hh = hour.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  MurajaahSchedule copyWith({
    int? id,
    String? label,
    int? hour,
    int? minute,
    bool? isEnabled,
    String? cheerMessage,
  }) {
    return MurajaahSchedule(
      id: id ?? this.id,
      label: label ?? this.label,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isEnabled: isEnabled ?? this.isEnabled,
      cheerMessage: cheerMessage ?? this.cheerMessage,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'hour': hour,
    'minute': minute,
    'isEnabled': isEnabled,
    'cheerMessage': cheerMessage,
  };

  factory MurajaahSchedule.fromJson(Map<String, dynamic> json) {
    return MurajaahSchedule(
      id: json['id'] as int,
      label: json['label'] as String,
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      isEnabled: (json['isEnabled'] as bool?) ?? true,
      cheerMessage: json['cheerMessage'] as String,
    );
  }

  /// Pesan ramah anak berdasarkan jam yang dipilih.
  static String defaultCheerForHour(int hour) {
    if (hour >= 4 && hour < 11) {
      return 'Assalamu\'alaikum Juara! Udara pagi segar sekali, yuk murajaah 5 menit bersama Sahabat Hafidz!';
    } else if (hour >= 11 && hour < 16) {
      return 'Halo Hafidz Cilik! Istirahat siang sambil dengar 3 ayat Juz 30 yuk supaya hati makin tenang!';
    } else if (hour >= 16 && hour < 20) {
      return 'Semangat Sore! Yuk nyalakan Api Semangatmu hari ini dan raih Bintang baru di HafidzCeria!';
    } else {
      return 'Selamat Malam Juara! Sebelum tidur, kita murajaah surah pendek sebentar yuk biar makin hafal!';
    }
  }

  static List<MurajaahSchedule> defaultSchedules() {
    return const [
      MurajaahSchedule(
        id: 101,
        label: 'Pagi Semangat (Ba\'da Subuh)',
        hour: 5,
        minute: 30,
        isEnabled: false,
        cheerMessage:
            'Assalamu\'alaikum Juara! Udara pagi segar sekali, yuk murajaah 5 menit bersama Sahabat Hafidz!',
      ),
      MurajaahSchedule(
        id: 102,
        label: 'Sore Ceria (Ba\'da Maghrib)',
        hour: 18,
        minute: 30,
        isEnabled: false,
        cheerMessage:
            'Halo Hafidz Cilik! Yuk nyalakan Api Semangatmu sore ini dan raih Bintang baru di Juz 30!',
      ),
    ];
  }
}
