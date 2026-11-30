import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/streak_date_helper.dart';

/// Catatan riwayat ayat yang dihafal oleh anak lengkap dengan tanggalnya,
/// digunakan untuk memprioritaskan soal murajaah pada Mini-Games (Fase 5A).
@immutable
class MemorizationRecord {
  const MemorizationRecord({
    required this.ayahKey,
    required this.surahNumber,
    required this.surahNameLatin,
    required this.ayahNumber,
    required this.memorizedDateIso,
  });

  final String ayahKey;
  final int surahNumber;
  final String surahNameLatin;
  final int ayahNumber;

  /// Tanggal kalender lokal saat ayat dihafal (`YYYY-MM-DD`).
  final String memorizedDateIso;

  bool isMemorizedOn(DateTime date) =>
      memorizedDateIso == StreakDateHelper.toIsoDate(date);

  Map<String, dynamic> toJson() => {
    'ayahKey': ayahKey,
    'surahNumber': surahNumber,
    'surahNameLatin': surahNameLatin,
    'ayahNumber': ayahNumber,
    'memorizedDateIso': memorizedDateIso,
  };

  factory MemorizationRecord.fromJson(Map<String, dynamic> json) {
    return MemorizationRecord(
      ayahKey: json['ayahKey'] as String,
      surahNumber: json['surahNumber'] as int,
      surahNameLatin: (json['surahNameLatin'] as String?) ?? '',
      ayahNumber: json['ayahNumber'] as int,
      memorizedDateIso: (json['memorizedDateIso'] as String?) ?? '',
    );
  }
}

/// Penyimpanan offline riwayat hafalan ayat anak berbasis `SharedPreferences`.
class MemorizationHistoryService {
  static const String recordsStorageKey = 'hafidz_ceria_memorization_records_v5';
  static const String legacyKeysStorageKey = 'mushaf_memorized_ayahs';

  const MemorizationHistoryService();

  Future<Map<String, MemorizationRecord>> loadRecordsMap() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final result = <String, MemorizationRecord>{};

      final rawJson = prefs.getString(recordsStorageKey);
      if (rawJson != null && rawJson.isNotEmpty) {
        final list = jsonDecode(rawJson) as List<dynamic>;
        for (final item in list) {
          final rec = MemorizationRecord.fromJson(
            item as Map<String, dynamic>,
          );
          result[rec.ayahKey] = rec;
        }
      }

      // Kompatibilitas mundur dengan daftar kunci hafalan dari Fase 2–4
      final legacyKeys =
          prefs.getStringList(legacyKeysStorageKey) ?? const <String>[];
      for (final key in legacyKeys) {
        if (!result.containsKey(key)) {
          final parts = key.split(':');
          if (parts.length == 2) {
            final sNum = int.tryParse(parts[0]) ?? 112;
            final aNum = int.tryParse(parts[1]) ?? 1;
            result[key] = MemorizationRecord(
              ayahKey: key,
              surahNumber: sNum,
              surahNameLatin: 'Surah $sNum',
              ayahNumber: aNum,
              memorizedDateIso: '2026-01-01', // Riwayat lama
            );
          }
        }
      }
      return result;
    } catch (_) {
      return <String, MemorizationRecord>{};
    }
  }

  Future<void> upsertRecord(MemorizationRecord record) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = await loadRecordsMap();
      current[record.ayahKey] = record;

      final encoded = jsonEncode(
        current.values.map((r) => r.toJson()).toList(),
      );
      await prefs.setString(recordsStorageKey, encoded);
      await prefs.setStringList(legacyKeysStorageKey, current.keys.toList());
    } catch (_) {}
  }

  Future<void> removeRecord(String ayahKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = await loadRecordsMap();
      current.remove(ayahKey);

      final encoded = jsonEncode(
        current.values.map((r) => r.toJson()).toList(),
      );
      await prefs.setString(recordsStorageKey, encoded);
      await prefs.setStringList(legacyKeysStorageKey, current.keys.toList());
    } catch (_) {}
  }
}
