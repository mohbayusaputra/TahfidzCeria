import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/mushaf_page_model.dart';

/// Pilihan Qari ramah anak & dewasa (PRD Bab 3.4).
enum QariProfile {
  /// Default: Talaqqi bersama suara murid anak agar mudah ditiru anak SD.
  childFriendly(
    id: 'child_qari',
    displayName: 'Qari & Suara Anak (Talaqqi)',
    subtitle: 'Irama jelas & diikuti suara anak — cocok untuk SD',
  ),

  /// Opsi Qari dewasa populer.
  adultMurattal(
    id: 'adult_qari',
    displayName: 'Syaikh Mishary Alafasy',
    subtitle: 'Murottal dewasa merdu & fasih',
  );

  const QariProfile({
    required this.id,
    required this.displayName,
    required this.subtitle,
  });

  final String id;
  final String displayName;
  final String subtitle;
}

/// Repository Mushaf Offline-First yang mendukung penuh indeks halaman 1–604.
class MushafRepository {
  MushafRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const int minMushafPage = 1;
  static const int maxMushafPage = 604;
  static const int juz30StartPage = 582;
  static const int juz30EndPage = 604;

  final AssetBundle _bundle;
  static Map<int, MushafPageData>? _sharedDefaultCache;
  Map<int, MushafPageData>? _bundledCache;

  /// Daftar kode `SSSAAA` yang dibundel sebagai MP3 murottal asli offline.
  static const Set<String> _bundledRealMp3Codes = {
    // An-Naba' 1-8 (Hal. 582)
    '078001', '078002', '078003', '078004',
    '078005', '078006', '078007', '078008',
    // Al-Kafirun 1-6 (Hal. 603)
    '109001', '109002', '109003', '109004', '109005', '109006',
    // An-Nashr 1-3 (Hal. 603)
    '110001', '110002', '110003',
    // Al-Masad 1-5 (Hal. 603)
    '111001', '111002', '111003', '111004', '111005',
    // Al-Ikhlas 1-4 (Hal. 604)
    '112001', '112002', '112003', '112004',
    // Al-Falaq 1-5 (Hal. 604)
    '113001', '113002', '113003', '113004', '113005',
    // An-Nas 1-6 (Hal. 604)
    '114001', '114002', '114003', '114004', '114005', '114006',
  };

  /// Memuat metadata & koordinat ayat Juz 30 dari aset lokal sekali saja.
  Future<void> ensureInitialized() async {
    if (_bundledCache != null) return;
    if (identical(_bundle, rootBundle) && _sharedDefaultCache != null) {
      _bundledCache = _sharedDefaultCache;
      return;
    }
    final rawJson = await _bundle.loadString('assets/mushaf/juz30_pages.json');
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final pagesList = decoded['pages'] as List<dynamic>;

    final map = <int, MushafPageData>{};
    for (final item in pagesList) {
      final page = MushafPageData.fromBundledJson(item as Map<String, dynamic>);
      map[page.pageNumber] = page;
    }
    _bundledCache = map;
    if (identical(_bundle, rootBundle)) {
      _sharedDefaultCache = map;
    }
  }

  /// Mengambil data halaman untuk nomor halaman apa pun dalam rentang `1..604`.
  Future<MushafPageData> getPage(int pageNumber) async {
    final clamped = pageNumber.clamp(minMushafPage, maxMushafPage);
    await ensureInitialized();
    return _bundledCache![clamped] ??
        MushafPageData.onDemandPlaceholder(clamped);
  }

  /// Mengambil halaman secara sinkron setelah `ensureInitialized()` selesai.
  MushafPageData getPageSync(int pageNumber) {
    final clamped = pageNumber.clamp(minMushafPage, maxMushafPage);
    final cache = _bundledCache;
    if (cache != null && cache.containsKey(clamped)) {
      return cache[clamped]!;
    }
    return MushafPageData.onDemandPlaceholder(clamped);
  }

  /// Mengembalikan seluruh halaman yang sudah dibundel offline (582–604).
  List<MushafPageData> getBundledJuz30PagesSync() {
    final cache = _bundledCache;
    if (cache == null) return const [];
    final list = cache.values.toList()
      ..sort((a, b) => a.pageNumber.compareTo(b.pageNumber));
    return list;
  }

  /// Menentukan path aset audio offline untuk suatu ayat dan profil Qari.
  String resolveAyahAudioAsset({
    required QariProfile qari,
    required int surahNumber,
    required int ayahNumber,
  }) {
    final code =
        '${surahNumber.toString().padLeft(3, '0')}${ayahNumber.toString().padLeft(3, '0')}';
    if (_bundledRealMp3Codes.contains(code)) {
      return 'assets/audio/murottal/${qari.id}/$code.mp3';
    }
    return qari == QariProfile.childFriendly
        ? 'assets/audio/murottal/fallback_child.wav'
        : 'assets/audio/murottal/fallback_adult.wav';
  }

  /// Mengecek apakah ayat memiliki rekaman suara MP3 penuh di bundel sampel.
  bool hasFullRecitationSample(int surahNumber, int ayahNumber) {
    final code =
        '${surahNumber.toString().padLeft(3, '0')}${ayahNumber.toString().padLeft(3, '0')}';
    return _bundledRealMp3Codes.contains(code);
  }
}
