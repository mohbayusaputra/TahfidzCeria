import 'package:flutter/foundation.dart';

/// Potongan teks satu kata dengan aturan tajwid (jika ada) dari Quran.com.
@immutable
class QuranSegment {
  const QuranSegment(this.text, [this.rule]);

  final String text;
  final String? rule;
}

/// Satu kata (atau penanda akhir ayat) pada baris Mushaf.
@immutable
class QuranWord {
  const QuranWord({
    required this.surah,
    required this.ayah,
    required this.position,
    required this.isEnd,
    required this.segments,
  });

  final int surah;
  final int ayah;
  final int position;
  final bool isEnd;
  final List<QuranSegment> segments;

  String get ayahKey => '$surah:$ayah';

  String get text => segments.map((s) => s.text).join();

  factory QuranWord.fromJson(Map<String, dynamic> json) {
    final rawSegments = json['t'] as List<dynamic>;
    return QuranWord(
      surah: json['s'] as int,
      ayah: json['a'] as int,
      position: json['i'] as int,
      isEnd: (json['e'] as int?) == 1,
      segments: [
        for (final seg in rawSegments)
          QuranSegment(
            (seg as List<dynamic>)[0] as String,
            seg.length > 1 ? seg[1] as String : null,
          ),
      ],
    );
  }
}

/// Satu halaman Mushaf 15 baris (indeks 1–604) hasil unduhan Quran.com.
@immutable
class QuranPage {
  const QuranPage({
    required this.pageNumber,
    required this.juz,
    required this.lineNumbers,
    required this.lines,
    required this.translations,
  });

  final int pageNumber;
  final int juz;

  /// Nomor baris mushaf (1–15) untuk setiap entri pada [lines]. Nomor yang
  /// loncat berarti baris tersebut berisi judul surah / basmalah.
  final List<int> lineNumbers;
  final List<List<QuranWord>> lines;

  /// Terjemahan Indonesia (Kemenag) per kunci ayat `surah:ayah`.
  final Map<String, String> translations;

  factory QuranPage.fromJson(Map<String, dynamic> json) {
    final rawLines = json['l'] as List<dynamic>;
    final rawTr = json['tr'] as Map<String, dynamic>;
    return QuranPage(
      pageNumber: json['p'] as int,
      juz: json['j'] as int,
      lineNumbers: (json['ln'] as List<dynamic>).cast<int>(),
      lines: [
        for (final line in rawLines)
          [
            for (final w in line as List<dynamic>)
              QuranWord.fromJson(w as Map<String, dynamic>),
          ],
      ],
      translations: rawTr.map((k, v) => MapEntry(k, v as String)),
    );
  }

  /// Surah pertama yang tampil pada halaman ini.
  int get firstSurah => lines.isEmpty ? 1 : lines.first.first.surah;
}

/// Metadata surah dari `assets/quran/surahs.json`.
@immutable
class SurahInfo {
  const SurahInfo({
    required this.number,
    required this.latin,
    required this.arabic,
    required this.meaningId,
    required this.verses,
    required this.startPage,
    required this.endPage,
  });

  final int number;
  final String latin;
  final String arabic;
  final String meaningId;
  final int verses;
  final int startPage;
  final int endPage;

  factory SurahInfo.fromJson(Map<String, dynamic> json) {
    final pages = (json['p'] as List<dynamic>).cast<int>();
    return SurahInfo(
      number: json['n'] as int,
      latin: json['lat'] as String,
      arabic: json['ar'] as String,
      meaningId: json['id'] as String,
      verses: json['v'] as int,
      startPage: pages.first,
      endPage: pages.last,
    );
  }
}
