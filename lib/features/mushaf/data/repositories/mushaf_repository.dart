import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/ayah_hotspot_model.dart';
import '../models/mushaf_page_model.dart';
import '../models/quran_page_model.dart';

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

/// Repository Mushaf Offline-First untuk seluruh 604 halaman (30 Juz).
///
/// Data berasal dari `assets/quran/pages/page_XXX.json` (dihasilkan oleh
/// `tool/fetch_quran_data.dart`) dan dimuat malas (lazy) per halaman.
class MushafRepository {
  MushafRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  static const int minMushafPage = 1;
  static const int maxMushafPage = 604;
  static const int juz30StartPage = 582;
  static const int juz30EndPage = 604;

  /// Halaman pertama tiap Juz (indeks 0 = Juz 1).
  static const List<int> juzStartPages = [
    1, 22, 42, 62, 82, 102, 122, 142, 162, 182, //
    202, 222, 242, 262, 282, 302, 322, 342, 362, 382,
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
  ];

  static int juzForPage(int page) {
    var juz = 1;
    for (var i = 0; i < juzStartPages.length; i++) {
      if (page >= juzStartPages[i]) juz = i + 1;
    }
    return juz;
  }

  final AssetBundle _bundle;
  final Map<int, MushafPageData> _pages = {};
  final Map<int, Future<MushafPageData>> _inflight = {};
  List<SurahInfo> _surahs = const [];
  Future<void>? _initFuture;

  /// Naik setiap kali ada halaman baru selesai dimuat (untuk rebuild UI).
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  List<SurahInfo> get surahs => _surahs;

  SurahInfo? surahByNumber(int number) {
    if (number < 1 || number > _surahs.length) return null;
    return _surahs[number - 1];
  }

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

  /// Cache global lintas instance agar pembukaan Mushaf instan (0 I/O ulang).
  static List<SurahInfo>? _sharedSurahs;
  static Map<int, MushafPageData>? _sharedJuz30Pages;

  /// Memuat daftar surah dan seluruh halaman Juz 30 (dipakai mini-game & Ustadz).
  Future<void> ensureInitialized() {
    if (identical(_bundle, rootBundle) &&
        _sharedSurahs != null &&
        _sharedJuz30Pages != null) {
      if (_surahs.isEmpty) {
        _surahs = _sharedSurahs!;
        _pages.addAll(_sharedJuz30Pages!);
      }
      return _initFuture ??= Future<void>.value();
    }
    return _initFuture ??= _initialize();
  }

  Future<void> _initialize() async {
    final raw = await _bundle.loadString('assets/quran/surahs.json');
    _surahs = [
      for (final item in jsonDecode(raw) as List<dynamic>)
        SurahInfo.fromJson(item as Map<String, dynamic>),
    ]..sort((a, b) => a.number.compareTo(b.number));

    final raws = await Future.wait([
      for (var p = juz30StartPage; p <= juz30EndPage; p++) _loadRaw(p),
    ]);
    // Gabungkan teks ayat yang terpotong lintas halaman (hanya Juz 30).
    final pieces = <String, List<String>>{};
    for (final page in raws) {
      for (final entry in _ayahTexts(page).entries) {
        (pieces[entry.key] ??= []).add(entry.value);
      }
    }
    final full = pieces.map((k, v) => MapEntry(k, v.join(' ')));
    final juz30Built = <int, MushafPageData>{};
    for (final page in raws) {
      final built = _buildPage(page, fullText: full);
      _pages[page.pageNumber] = built;
      juz30Built[page.pageNumber] = built;
    }
    if (identical(_bundle, rootBundle)) {
      _sharedSurahs = _surahs;
      _sharedJuz30Pages = juz30Built;
    }
    revision.value++;
  }

  Future<QuranPage> _loadRaw(int page) async {
    final name = page.toString().padLeft(3, '0');
    final raw = await _bundle.loadString('assets/quran/pages/page_$name.json');
    return QuranPage.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Teks Arab per ayat pada halaman (tanpa penanda akhir ayat).
  Map<String, String> _ayahTexts(QuranPage page) {
    final buffers = <String, List<String>>{};
    for (final line in page.lines) {
      for (final w in line) {
        if (w.isEnd) continue;
        (buffers[w.ayahKey] ??= []).add(w.text);
      }
    }
    return buffers.map((k, v) => MapEntry(k, v.join(' ')));
  }

  MushafPageData _buildPage(QuranPage page, {Map<String, String>? fullText}) {
    final texts = _ayahTexts(page);
    final seen = <String>{};
    final hotspots = <AyahHotspot>[];
    for (var i = 0; i < page.lines.length; i++) {
      for (final w in page.lines[i]) {
        if (!seen.add(w.ayahKey)) continue;
        final surah = surahByNumber(w.surah);
        hotspots.add(
          AyahHotspot(
            id: 'p${page.pageNumber}_s${w.surah}_a${w.ayah}',
            surahNumber: w.surah,
            surahNameLatin: surah?.latin ?? 'Surah ${w.surah}',
            ayahNumber: w.ayah,
            lineNumber: page.lineNumbers[i],
            arabicSnippet: fullText?[w.ayahKey] ?? texts[w.ayahKey] ?? '',
            box: NormalizedRect.zero,
            badgeBox: NormalizedRect.zero,
          ),
        );
      }
    }
    final first = surahByNumber(page.firstSurah);
    return MushafPageData(
      pageNumber: page.pageNumber,
      juzNumber: page.juz,
      surahNameLatin: first?.latin ?? '',
      surahNameArabic: first?.arabic ?? '',
      availability: MushafPageAvailability.bundledOffline,
      quran: page,
      hotspots: hotspots,
    );
  }

  /// Memuat satu halaman (1–604) dari aset lokal.
  Future<MushafPageData> getPage(int pageNumber) async {
    final clamped = pageNumber.clamp(minMushafPage, maxMushafPage);
    await ensureInitialized();
    final cached = _pages[clamped];
    if (cached != null) return cached;
    return _inflight[clamped] ??= _loadPage(clamped);
  }

  Future<MushafPageData> _loadPage(int page) async {
    try {
      final raw = await _loadRaw(page);
      final data = _buildPage(raw);
      _pages[page] = data;
      revision.value++;
      return data;
    } finally {
      _inflight.remove(page);
    }
  }

  /// Memuat halaman di sekitar [center] agar siap saat dibuka / dibalik.
  Future<void> preload(int center, {int radius = 2}) async {
    await ensureInitialized();
    await Future.wait([
      for (
        var p = (center - radius).clamp(minMushafPage, maxMushafPage);
        p <= (center + radius).clamp(minMushafPage, maxMushafPage);
        p++
      )
        getPage(p),
    ]);
  }

  /// Mengambil halaman secara sinkron; mengembalikan placeholder bila belum dimuat.
  MushafPageData getPageSync(int pageNumber) {
    final clamped = pageNumber.clamp(minMushafPage, maxMushafPage);
    final cached = _pages[clamped];
    if (cached != null) return cached;
    if (_initFuture != null) {
      unawaited(getPage(clamped));
    }
    return MushafPageData.loading(clamped, juzForPage(clamped));
  }

  bool isPageLoaded(int pageNumber) => _pages.containsKey(pageNumber);

  /// Seluruh halaman Juz 30 (582–604) untuk mini-game & Mode Ustadz.
  List<MushafPageData> getBundledJuz30PagesSync() {
    return [
      for (var p = juz30StartPage; p <= juz30EndPage; p++)
        if (_pages[p] != null) _pages[p]!,
    ];
  }

  /// Ringkasan 7 surah yang sudah memiliki rekaman MP3 Ustadz/Qari offline.
  static const String offlineBundledSurahsSummary =
      "An-Naba' (Ayat 1–8), Al-Kafirun, An-Nashr, Al-Masad, Al-Ikhlas, Al-Falaq, dan An-Nas";

  /// Pesan ramah anak saat memutar surah/ayat yang belum terbundel MP3 offline
  /// sementara perangkat sedang tidak terhubung ke internet.
  static String buildOfflineAudioNotice({
    required String surahLabel,
    required int ayahNumber,
  }) {
    return 'Yah, $surahLabel Ayat $ayahNumber belum bisa diputar karena '
        'internet sedang mati. Nyalakan internet sekali saja ya, nanti '
        'ayatnya tersimpan dan bisa didengar tanpa internet! 😊';
  }

  static String formatAyahAudioCode(int surahNumber, int ayahNumber) {
    return '${surahNumber.toString().padLeft(3, '0')}'
        '${ayahNumber.toString().padLeft(3, '0')}';
  }

  /// Mengembalikan path MP3 lokal jika ayat sudah terbundel di `assets/`,
  /// atau `null` bila harus diputar via streaming online / menampilkan info offline.
  String? resolveBundledAyahMp3({
    required QariProfile qari,
    required int surahNumber,
    required int ayahNumber,
  }) {
    final code = formatAyahAudioCode(surahNumber, ayahNumber);
    if (_bundledRealMp3Codes.contains(code)) {
      return 'assets/audio/murottal/${qari.id}/$code.mp3';
    }
    return null;
  }

  /// Jumlah ayat tiap surah (indeks 0 = Al-Fatihah), total 6.236 ayat.
  static const List<int> surahVerseCounts = [
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, //
    128, 111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60,
    34, 30, 73, 54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37,
    35, 38, 29, 18, 45, 60, 49, 62, 55, 78, 96, 29, 22, 24, 13,
    14, 11, 11, 18, 12, 12, 30, 52, 52, 44, 28, 28, 20, 56, 40,
    31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19, 26, 30, 20,
    15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5,
    4, 7, 3, 6, 3, 5, 4, 5, 6,
  ];

  /// Nomor ayat global (1–6236) untuk CDN cadangan.
  static int globalAyahNumber(int surahNumber, int ayahNumber) {
    var total = 0;
    for (var i = 0; i < surahNumber - 1 && i < surahVerseCounts.length; i++) {
      total += surahVerseCounts[i];
    }
    return total + ayahNumber;
  }

  /// URL streaming Syaikh Abdurrahman As-Sudais (114 surah / 6.236 ayat):
  /// utama EveryAyah, cadangan Islamic Network CDN.
  List<String> resolveStreamingAyahUrls({
    required QariProfile qari,
    required int surahNumber,
    required int ayahNumber,
  }) {
    final code = formatAyahAudioCode(surahNumber, ayahNumber);
    final global = globalAyahNumber(surahNumber, ayahNumber);
    return <String>[
      'https://everyayah.com/data/Abdurrahmaan_As-Sudais_64kbps/$code.mp3',
      'https://cdn.islamic.network/quran/audio/192/ar.abdurrahmaansudais/$global.mp3',
    ];
  }

  /// Memuat halaman [start]–[end] dengan teks ayat lengkap (ayat yang terpotong
  /// lintas halaman digabung) untuk soal mini-game dari riwayat hafalan.
  Future<List<MushafPageData>> getStitchedPages(int start, int end) async {
    await ensureInitialized();
    final s = (start - 1).clamp(minMushafPage, maxMushafPage);
    final e = (end + 1).clamp(minMushafPage, maxMushafPage);
    final raws = await Future.wait([for (var p = s; p <= e; p++) _loadRaw(p)]);
    final pieces = <String, List<String>>{};
    for (final page in raws) {
      for (final entry in _ayahTexts(page).entries) {
        (pieces[entry.key] ??= []).add(entry.value);
      }
    }
    final full = pieces.map((k, v) => MapEntry(k, v.join(' ')));
    return [
      for (final raw in raws)
        if (raw.pageNumber >= start && raw.pageNumber <= end)
          _buildPage(raw, fullText: full),
    ];
  }

  /// Menentukan path aset audio offline untuk suatu ayat dan profil Qari.
  String resolveAyahAudioAsset({
    required QariProfile qari,
    required int surahNumber,
    required int ayahNumber,
  }) {
    final bundled = resolveBundledAyahMp3(
      qari: qari,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
    if (bundled != null) {
      return bundled;
    }
    return qari == QariProfile.childFriendly
        ? 'assets/audio/murottal/fallback_child.wav'
        : 'assets/audio/murottal/fallback_adult.wav';
  }

  /// Mengecek apakah ayat memiliki rekaman suara MP3 penuh di bundel sampel.
  bool hasFullRecitationSample(int surahNumber, int ayahNumber) {
    final code = formatAyahAudioCode(surahNumber, ayahNumber);
    return _bundledRealMp3Codes.contains(code);
  }
}
