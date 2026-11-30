import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tahfidz_ceria/core/utils/arabic_tajwid_analyzer.dart';

/// Generator Offline Juz 30 (Halaman 582–604 Mushaf 15 Baris Standar Indonesia)
/// beserta koordinat bounding-box ayat presisi (`assets/mushaf/juz30_pages.json`)
/// dan efek suara kertas / fallback audio offline (`assets/audio/`).
///
/// Jalankan dengan:
///   flutter test tool/generate_juz30_assets.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Generate Juz 30 15-line pages (582-604), JSON coordinates, and WAVs', () async {
    await _loadBundledFonts();

    final pagesDir = Directory('assets/mushaf/pages');
    final tajwidLightDir = Directory('assets/mushaf/pages_tajwid');
    final tajwidDarkDir = Directory('assets/mushaf/pages_tajwid_dark');
    final sfxDir = Directory('assets/audio/sfx');
    final murottalDir = Directory('assets/audio/murottal');
    await pagesDir.create(recursive: true);
    await tajwidLightDir.create(recursive: true);
    await tajwidDarkDir.create(recursive: true);
    await sfxDir.create(recursive: true);
    await murottalDir.create(recursive: true);

    // 1. Generate WAV SFX balik kertas & audio fallback offline
    await File('assets/audio/sfx/paper_flip.wav')
        .writeAsBytes(_buildPaperFlipWav());
    await File('assets/audio/murottal/fallback_child.wav')
        .writeAsBytes(_buildGentleTilawahChimeWav(baseFreq: 523.25));
    await File('assets/audio/murottal/fallback_adult.wav')
        .writeAsBytes(_buildGentleTilawahChimeWav(baseFreq: 392.00));

    // 2. Bangun definisi 23 halaman Juz 30 (582..604) 15 baris (Klasik + Tajwid Warna)
    final specs = _buildJuz30PageSpecs();
    final jsonPages = <Map<String, dynamic>>[];

    for (final spec in specs) {
      final classic = await _renderMushafPage(
        spec,
        tajwidColored: false,
        darkModeInk: false,
      );
      await File('assets/mushaf/pages/page_${spec.pageNumber}.png')
          .writeAsBytes(classic.pngBytes);

      final tajwidLight = await _renderMushafPage(
        spec,
        tajwidColored: true,
        darkModeInk: false,
      );
      await File('assets/mushaf/pages_tajwid/page_${spec.pageNumber}.png')
          .writeAsBytes(tajwidLight.pngBytes);

      final tajwidDark = await _renderMushafPage(
        spec,
        tajwidColored: true,
        darkModeInk: true,
      );
      await File('assets/mushaf/pages_tajwid_dark/page_${spec.pageNumber}.png')
          .writeAsBytes(tajwidDark.pngBytes);

      jsonPages.add(classic.pageJson);
    }

    final manifest = <String, dynamic>{
      'schemaVersion': 1,
      'mushafStandard': '15_baris_ayat_pojok_indonesia',
      'totalMushafPages': 604,
      'bundledRange': {'startPage': 582, 'endPage': 604},
      'pages': jsonPages,
    };

    final jsonFile = File('assets/mushaf/juz30_pages.json');
    await jsonFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert(manifest),
    );
  });
}

Future<void> _loadBundledFonts() async {
  Future<ByteData> readFont(String path) async {
    final bytes = await File(path).readAsBytes();
    return ByteData.view(Uint8List.fromList(bytes).buffer);
  }

  final amiriLoader = FontLoader('Amiri')
    ..addFont(readFont('assets/fonts/Amiri-Regular.ttf'))
    ..addFont(readFont('assets/fonts/Amiri-Bold.ttf'));
  await amiriLoader.load();

  final fredokaLoader = FontLoader('Fredoka')
    ..addFont(readFont('assets/fonts/Fredoka-Variable.ttf'));
  await fredokaLoader.load();
}

enum _LineKind { surahHeader, basmalah, ayahs }

class _AyahSegment {
  const _AyahSegment({
    required this.surahNumber,
    required this.surahNameLatin,
    required this.ayahNumber,
    required this.arabicText,
  });

  final int surahNumber;
  final String surahNameLatin;
  final int ayahNumber;
  final String arabicText;
}

class _LineSpec {
  const _LineSpec.header({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.surahNameLatin,
    required this.ayahCount,
  }) : kind = _LineKind.surahHeader,
       ayahs = const [];

  const _LineSpec.basmalah()
    : kind = _LineKind.basmalah,
      surahNumber = 0,
      surahNameArabic = '',
      surahNameLatin = '',
      ayahCount = 0,
      ayahs = const [];

  const _LineSpec.ayahs(this.ayahs)
    : kind = _LineKind.ayahs,
      surahNumber = 0,
      surahNameArabic = '',
      surahNameLatin = '',
      ayahCount = 0;

  final _LineKind kind;
  final int surahNumber;
  final String surahNameArabic;
  final String surahNameLatin;
  final int ayahCount;
  final List<_AyahSegment> ayahs;
}

class _PageSpec {
  const _PageSpec({
    required this.pageNumber,
    required this.juzNumber,
    required this.primarySurahLatin,
    required this.primarySurahArabic,
    required this.lines,
  });

  final int pageNumber;
  final int juzNumber;
  final String primarySurahLatin;
  final String primarySurahArabic;
  final List<_LineSpec> lines; // Tepat 15 baris
}

class _RenderedPageResult {
  const _RenderedPageResult({
    required this.pngBytes,
    required this.pageJson,
  });

  final Uint8List pngBytes;
  final Map<String, dynamic> pageJson;
}

String _toArabicDigits(int number) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return number
      .toString()
      .split('')
      .map((ch) => digits[int.parse(ch)])
      .join();
}

Future<_RenderedPageResult> _renderMushafPage(
  _PageSpec spec, {
  required bool tajwidColored,
  required bool darkModeInk,
}) async {
  const double width = 900.0;
  const double height = 1440.0;
  final Color inkColor = darkModeInk
      ? const Color(0xFFF1ECE1)
      : const Color(0xFF1D2130);
  final Color ornamentTeal = darkModeInk
      ? const Color(0xFF4FD1C5)
      : const Color(0xFF1F7A70);
  const Color ornamentGold = Color(0xFFC58B2A);

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, width, height));

  // Bingkai ganda Mushaf klasik
  final outerFrame = RRect.fromRectAndRadius(
    const Rect.fromLTWH(34, 62, width - 68, height - 132),
    const Radius.circular(18),
  );
  final innerFrame = RRect.fromRectAndRadius(
    const Rect.fromLTWH(46, 74, width - 92, height - 156),
    const Radius.circular(12),
  );

  canvas.drawRRect(
    outerFrame,
    Paint()
      ..color = ornamentTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0,
  );
  canvas.drawRRect(
    innerFrame,
    Paint()
      ..color = ornamentGold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0,
  );

  // Ornamen sudut bingkai
  for (final corner in const [
    Offset(40, 68),
    Offset(width - 40, 68),
    Offset(40, height - 76),
    Offset(width - 40, height - 76),
  ]) {
    canvas.drawCircle(corner, 8, Paint()..color = ornamentGold);
    canvas.drawCircle(corner, 4, Paint()..color = ornamentTeal);
  }

  // Header atas: Juz di kiri, Nama Surah di kanan
  _paintText(
    canvas,
    text: 'الجزء ٣٠',
    rect: const Rect.fromLTWH(56, 16, 240, 40),
    align: TextAlign.left,
    direction: TextDirection.rtl,
    style: TextStyle(
      fontFamily: 'Amiri',
      fontSize: 25,
      fontWeight: FontWeight.w700,
      color: ornamentTeal,
    ),
  );
  _paintText(
    canvas,
    text: 'سُورَةُ ${spec.primarySurahArabic}',
    rect: const Rect.fromLTWH(width - 340, 16, 284, 40),
    align: TextAlign.right,
    direction: TextDirection.rtl,
    style: TextStyle(
      fontFamily: 'Amiri',
      fontSize: 25,
      fontWeight: FontWeight.w700,
      color: ornamentTeal,
    ),
  );

  // Area 15 baris Mushaf
  const double contentLeft = 66.0;
  const double contentRight = width - 66.0;
  const double contentWidth = contentRight - contentLeft;
  const double contentTop = 92.0;
  const double contentBottom = height - 96.0;
  const double lineHeight = (contentBottom - contentTop) / 15.0;

  // Garis bantu tipis lembut antar 15 baris seperti mushaf latihan tahfidz
  final guidePaint = Paint()
    ..color = ornamentGold.withValues(alpha: 0.16)
    ..strokeWidth = 1.0;

  final hotspotsJson = <Map<String, dynamic>>[];

  for (int i = 0; i < 15; i++) {
    final double rowTop = contentTop + (i * lineHeight);
    final double rowBottom = rowTop + lineHeight;
    final Rect rowRect = Rect.fromLTRB(
      contentLeft,
      rowTop,
      contentRight,
      rowBottom,
    );

    if (i > 0) {
      canvas.drawLine(
        Offset(contentLeft + 8, rowTop),
        Offset(contentRight - 8, rowTop),
        guidePaint,
      );
    }

    if (i >= spec.lines.length) continue;
    final line = spec.lines[i];

    switch (line.kind) {
      case _LineKind.surahHeader:
        final bannerRect = RRect.fromRectAndRadius(
          rowRect.deflate(6),
          const Radius.circular(12),
        );
        canvas.drawRRect(
          bannerRect,
          Paint()..color = ornamentTeal.withValues(alpha: 0.10),
        );
        canvas.drawRRect(
          bannerRect,
          Paint()
            ..color = ornamentTeal
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        _paintText(
          canvas,
          text:
              'سُورَةُ ${line.surahNameArabic}  •  ${line.surahNameLatin} (${line.ayahCount} Ayat)',
          rect: rowRect.deflate(10),
          align: TextAlign.center,
          direction: TextDirection.rtl,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 27,
            fontWeight: FontWeight.w700,
            color: ornamentTeal,
          ),
        );
      case _LineKind.basmalah:
        _paintText(
          canvas,
          text: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
          rect: rowRect,
          align: TextAlign.center,
          direction: TextDirection.rtl,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 33,
            fontWeight: FontWeight.w700,
            color: inkColor,
          ),
        );
      case _LineKind.ayahs:
        final count = line.ayahs.length;
        if (count == 0) continue;
        final segWidth = contentWidth / count;

        for (int s = 0; s < count; s++) {
          // RTL: segmen ke-0 berada paling kanan, segmen berikutnya di kirinya!
          final segRight = contentRight - (s * segWidth);
          final segLeft = segRight - segWidth;
          final segRect = Rect.fromLTRB(
            segLeft + 4,
            rowTop + 3,
            segRight - 4,
            rowBottom - 3,
          );
          final ayah = line.ayahs[s];
          final ayahDigits = _toArabicDigits(ayah.ayahNumber);

          // Lencana nomor ayat di ujung kiri kotak ayat (akhir ayat RTL)
          final badgeCenter = Offset(segRect.left + 22, segRect.center.dy);
          canvas.drawCircle(
            badgeCenter,
            17,
            Paint()..color = ornamentGold.withValues(alpha: 0.18),
          );
          canvas.drawCircle(
            badgeCenter,
            17,
            Paint()
              ..color = ornamentGold
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.0,
          );
          _paintText(
            canvas,
            text: ayahDigits,
            rect: Rect.fromCenter(center: badgeCenter, width: 32, height: 32),
            align: TextAlign.center,
            direction: TextDirection.rtl,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: inkColor,
              height: 1.1,
            ),
          );

          // Teks Arab ayat di sebelah kanan lencana nomor ayat
          final textRect = Rect.fromLTRB(
            segRect.left + 44,
            segRect.top,
            segRect.right - 6,
            segRect.bottom,
          );
          _paintFittedArabicLine(
            canvas,
            text: ayah.arabicText,
            rect: textRect,
            color: inkColor,
            tajwidColored: tajwidColored,
            isDarkTheme: darkModeInk,
          );

          hotspotsJson.add({
            'id':
                'p${spec.pageNumber}_s${ayah.surahNumber}_a${ayah.ayahNumber}_l${i + 1}',
            'surahNumber': ayah.surahNumber,
            'surahNameLatin': ayah.surahNameLatin,
            'ayahNumber': ayah.ayahNumber,
            'lineNumber': i + 1,
            'arabicSnippet': ayah.arabicText,
            'box': {
              'left': _round4(segRect.left / width),
              'top': _round4(segRect.top / height),
              'right': _round4(segRect.right / width),
              'bottom': _round4(segRect.bottom / height),
            },
            'badgeBox': {
              'left': _round4((badgeCenter.dx - 18) / width),
              'top': _round4((badgeCenter.dy - 18) / height),
              'right': _round4((badgeCenter.dx + 18) / width),
              'bottom': _round4((badgeCenter.dy + 18) / height),
            },
          });
        }
    }
  }

  // Nomor halaman di bagian bawah tengah
  _paintText(
    canvas,
    text: '${_toArabicDigits(spec.pageNumber)}  •  Hal. ${spec.pageNumber}',
    rect: const Rect.fromLTWH(width / 2 - 140, height - 56, 280, 38),
    align: TextAlign.center,
    direction: TextDirection.ltr,
    style: TextStyle(
      fontFamily: 'Fredoka',
      fontSize: 21,
      fontWeight: FontWeight.w600,
      color: ornamentTeal,
    ),
  );

  final picture = recorder.endRecording();
  final img = await picture.toImage(width.toInt(), height.toInt());
  final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
  final pngBytes = byteData!.buffer.asUint8List();

  return _RenderedPageResult(
    pngBytes: pngBytes,
    pageJson: {
      'pageNumber': spec.pageNumber,
      'juzNumber': spec.juzNumber,
      'surahNameLatin': spec.primarySurahLatin,
      'surahNameArabic': spec.primarySurahArabic,
      'imageAsset': 'assets/mushaf/pages/page_${spec.pageNumber}.png',
      'hotspots': hotspotsJson,
    },
  );
}

double _round4(double v) => (v * 10000).roundToDouble() / 10000.0;

void _paintText(
  Canvas canvas, {
  required String text,
  required Rect rect,
  required TextAlign align,
  required TextDirection direction,
  required TextStyle style,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textAlign: align,
    textDirection: direction,
    maxLines: 1,
  )..layout(minWidth: rect.width, maxWidth: rect.width);

  final dy = rect.top + (rect.height - painter.height) / 2;
  painter.paint(canvas, Offset(rect.left, dy));
}

void _paintFittedArabicLine(
  Canvas canvas, {
  required String text,
  required Rect rect,
  required Color color,
  bool tajwidColored = false,
  bool isDarkTheme = false,
}) {
  double fontSize = 33.0;
  late TextPainter painter;

  while (fontSize >= 18.0) {
    final baseStyle = TextStyle(
      fontFamily: 'Amiri',
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      color: color,
      height: 1.15,
    );
    final span = tajwidColored
        ? TextSpan(
            children: ArabicTajwidAnalyzer.buildColoredTajwidSpans(
              arabicText: text,
              baseStyle: baseStyle,
              isDarkTheme: isDarkTheme,
            ),
          )
        : TextSpan(text: text, style: baseStyle);

    painter = TextPainter(
      text: span,
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout();

    if (painter.width <= rect.width) {
      break;
    }
    fontSize -= 1.5;
  }

  // Ratakan ke sisi kanan kotak (RTL autentik)
  final dx = rect.right - painter.width;
  final dy = rect.top + (rect.height - painter.height) / 2;
  canvas.save();
  canvas.clipRect(rect.inflate(4));
  painter.paint(canvas, Offset(math.max(rect.left, dx), dy));
  canvas.restore();
}

List<_PageSpec> _buildJuz30PageSpecs() {
  final pages = <_PageSpec>[];

  // === HALAMAN 582: Surah An-Naba' (78) — Pembuka Juz 30 ===
  pages.add(
    const _PageSpec(
      pageNumber: 582,
      juzNumber: 30,
      primarySurahLatin: 'An-Naba\'',
      primarySurahArabic: 'النَّبَإِ',
      lines: [
        _LineSpec.header(
          surahNumber: 78,
          surahNameArabic: 'النَّبَإِ',
          surahNameLatin: 'An-Naba\'',
          ayahCount: 40,
        ),
        _LineSpec.basmalah(),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 1,
            arabicText: 'عَمَّ يَتَسَاءَلُونَ',
          ),
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 2,
            arabicText: 'عَنِ النَّبَإِ الْعَظِيمِ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 3,
            arabicText: 'الَّذِي هُمْ فِيهِ مُخْتَلِفُونَ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 4,
            arabicText: 'كَلَّا سَيَعْلَمُونَ',
          ),
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 5,
            arabicText: 'ثُمَّ كَلَّا سَيَعْلَمُونَ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 6,
            arabicText: 'أَلَمْ نَجْعَلِ الْأَرْضَ مِهَادًا',
          ),
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 7,
            arabicText: 'وَالْجِبَالَ أَوْتَادًا',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 8,
            arabicText: 'وَخَلَقْنَاكُمْ أَزْوَاجًا',
          ),
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 9,
            arabicText: 'وَجَعَلْنَا نَوْمَكُمْ سُبَاتًا',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 10,
            arabicText: 'وَجَعَلْنَا اللَّيْلَ لِبَاسًا',
          ),
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 11,
            arabicText: 'وَجَعَلْنَا النَّهَارَ مَعَاشًا',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 12,
            arabicText: 'وَبَنَيْنَا فَوْقَكُمْ سَبْعًا شِدَادًا',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 13,
            arabicText: 'وَجَعَلْنَا سِرَاجًا وَهَّاجًا',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 14,
            arabicText: 'وَأَنْزَلْنَا مِنَ الْمُعْصِرَاتِ مَاءً ثَجَّاجًا',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 15,
            arabicText: 'لِنُخْرِجَ بِهِ حَبًّا وَنَبَاتًا',
          ),
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 16,
            arabicText: 'وَجَنَّاتٍ أَلْفَافًا',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 17,
            arabicText: 'إِنَّ يَوْمَ الْفَصْلِ كَانَ مِيقَاتًا',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 18,
            arabicText: 'يَوْمَ يُنْفَخُ فِي الصُّورِ فَتَأْتُونَ أَفْوَاجًا',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 78,
            surahNameLatin: 'An-Naba\'',
            ayahNumber: 19,
            arabicText: 'وَفُتِحَتِ السَّمَاءُ فَكَانَتْ أَبْوَابًا',
          ),
        ]),
      ],
    ),
  );

  // === HALAMAN 583..602: Pemetaan autentik Surah Juz 30 Mushaf 15 Baris ===
  const middlePagesMeta = <(int, int, String, String, int, List<String>)>[
    (583, 79, 'An-Nazi\'at', 'النَّازِعَاتِ', 46, [
      'وَالنَّازِعَاتِ غَرْقًا',
      'وَالنَّاشِطَاتِ نَشْطًا',
      'وَالسَّابِحَاتِ سَبْحًا',
      'فَالسَّابِقَاتِ سَبْقًا',
      'فَالْمُدَبِّرَاتِ أَمْرًا',
      'يَوْمَ تَرْجُفُ الرَّاجِفَةُ',
      'تَتْبَعُهَا الرَّادِفَةُ',
      'قُلُوبٌ يَوْمَئِذٍ وَاجِفَةٌ',
      'أَبْصَارُهَا خَاشِعَةٌ',
      'يَقُولُونَ أَإِنَّا لَمَرْدُودُونَ فِي الْحَافِرَةِ',
      'أَإِذَا كُنَّا عِظَامًا نَخِرَةً',
      'قَالُوا تِلْكَ إِذًا كَرَّةٌ خَاسِرَةٌ',
      'فَإِنَّمَا هِيَ زَجْرَةٌ وَاحِدَةٌ',
    ]),
    (584, 79, 'An-Nazi\'at', 'النَّازِعَاتِ', 46, [
      'هَلْ أَتَاكَ حَدِيثُ مُوسَىٰ',
      'إِذْ نَادَاهُ رَبُّهُ بِالْوَادِ الْمُقَدَّسِ طُوًى',
      'اذْهَبْ إِلَىٰ فِرْعَوْنَ إِنَّهُ طَغَىٰ',
      'فَقُلْ هَلْ لَكَ إِلَىٰ أَنْ تَزَكَّىٰ',
      'وَأَهْدِيَكَ إِلَىٰ رَبِّكَ فَتَخْشَىٰ',
      'فَأَرَاهُ الْآيَةَ الْكُبْرَىٰ',
      'فَكَذَّبَ وَعَصَىٰ',
      'ثُمَّ أَدْبَرَ يَسْعَىٰ',
      'فَحَشَرَ فَنَادَىٰ',
      'فَقَالَ أَنَا رَبُّكُمُ الْأَعْلَىٰ',
      'فَأَخَذَهُ اللَّهُ نَكَالَ الْآخِرَةِ وَالْأُولَىٰ',
      'إِنَّ فِي ذَٰلِكَ لَعِبْرَةً لِمَنْ يَخْشَىٰ',
      'أَأَنْتُمْ أَشَدُّ خَلْقًا أَمِ السَّمَاءُ بَنَاهَا',
    ]),
    (585, 80, '\'Abasa', 'عَبَسَ', 42, [
      'عَبَسَ وَتَوَلَّىٰ',
      'أَنْ جَاءَهُ الْأَعْمَىٰ',
      'وَمَا يُدْرِيكَ لَعَلَّهُ يَزَّكَّىٰ',
      'أَوْ يَذَّكَّرُ فَتَنْفَعَهُ الذِّكْرَىٰ',
      'أَمَّا مَنِ اسْتَغْنَىٰ',
      'فَأَنْتَ لَهُ تَصَدَّىٰ',
      'وَمَا عَلَيْكَ أَلَّا يَزَّكَّىٰ',
      'وَأَمَّا مَنْ جَاءَكَ يَسْعَىٰ',
      'وَهُوَ يَخْشَىٰ',
      'فَأَنْتَ عَنْهُ تَلَهَّىٰ',
      'كَلَّا إِنَّهَا تَذْكِرَةٌ',
      'فَمَنْ شَاءَ ذَكَرَهُ',
      'فِي صُحُفٍ مُكَرَّمَةٍ',
    ]),
    (586, 81, 'At-Takwir', 'التَّكْوِيرِ', 29, [
      'إِذَا الشَّمْسُ كُوِّرَتْ',
      'وَإِذَا النُّجُومُ انْكَدَرَتْ',
      'وَإِذَا الْجِبَالُ سُيِّرَتْ',
      'وَإِذَا الْعِشَارُ عُطِّلَتْ',
      'وَإِذَا الْوُحُوشُ حُشِرَتْ',
      'وَإِذَا الْبِحَارُ سُجِّرَتْ',
      'وَإِذَا النُّفُوسُ زُوِّجَتْ',
      'وَإِذَا الْمَوْءُودَةُ سُئِلَتْ',
      'بِأَيِّ ذَنْبٍ قُتِلَتْ',
      'وَإِذَا الصُّحُفُ نُشِرَتْ',
      'وَإِذَا السَّمَاءُ كُشِطَتْ',
      'وَإِذَا الْجَحِيمُ سُعِّرَتْ',
      'وَإِذَا الْجَنَّةُ أُزْلِفَتْ',
    ]),
    (587, 82, 'Al-Infitar', 'الانْفِطَارِ', 19, [
      'إِذَا السَّمَاءُ انْفَطَرَتْ',
      'وَإِذَا الْكَوَاكِبُ انْتَثَرَتْ',
      'وَإِذَا الْبِحَارُ فُجِّرَتْ',
      'وَإِذَا الْقُبُورُ بُعْثِرَتْ',
      'عَلِمَتْ نَفْسٌ مَا قَدَّمَتْ وَأَخَّرَتْ',
      'يَا أَيُّهَا الْإِنْسَانُ مَا غَرَّكَ بِرَبِّكَ الْكَرِيمِ',
      'الَّذِي خَلَقَكَ فَسَوَّاكَ فَعَدَلَكَ',
      'فِي أَيِّ صُورَةٍ مَا شَاءَ رَكَّبَكَ',
      'كَلَّا بَلْ تُكَذِّبُونَ بِالدِّينِ',
      'وَإِنَّ عَلَيْكُمْ لَحَافِظِينَ',
      'كِرَامًا كَاتِبِينَ',
      'يَعْلَمُونَ مَا تَفْعَلُونَ',
      'إِنَّ الْأَبْرَارَ لَفِي نَعِيمٍ',
    ]),
    (588, 83, 'Al-Mutaffifin', 'المُطَفِّفِينَ', 36, [
      'وَيْلٌ لِلْمُطَفِّفِينَ',
      'الَّذِينَ إِذَا اكْتَالُوا عَلَى النَّاسِ يَسْتَوْفُونَ',
      'وَإِذَا كَالُوهُمْ أَوْ وَزَنُوهُمْ يُخْسِرُونَ',
      'أَلَا يَظُنُّ أُولَٰئِكَ أَنَّهُمْ مَبْعُوثُونَ',
      'لِيَوْمٍ عَظِيمٍ',
      'يَوْمَ يَقُومُ النَّاسُ لِرَبِّ الْعَالَمِينَ',
      'كَلَّا إِنَّ كِتَابَ الْفُجَّارِ لَفِي سِجِّينٍ',
      'وَمَا أَدْرَاكَ مَا سِجِّينٌ',
      'كِتَابٌ مَرْقُومٌ',
      'وَيْلٌ يَوْمَئِذٍ لِلْمُكَذِّبِينَ',
      'الَّذِينَ يُكَذِّبُونَ بِيَوْمِ الدِّينِ',
      'وَمَا يُكَذِّبُ بِهِ إِلَّا كُلُّ مُعْتَدٍ أَثِيمٍ',
      'كَلَّا إِنَّ كِتَابَ الْأَبْرَارِ لَفِي عِلِّيِّينَ',
    ]),
    (589, 84, 'Al-Insyiqaq', 'الانْشِقَاقِ', 25, [
      'إِذَا السَّمَاءُ انْشَقَّتْ',
      'وَأَذِنَتْ لِرَبِّهَا وَحُقَّتْ',
      'وَإِذَا الْأَرْضُ مُدَّتْ',
      'وَأَلْقَتْ مَا فِيهَا وَتَخَلَّتْ',
      'وَأَذِنَتْ لِرَبِّهَا وَحُقَّتْ',
      'يَا أَيُّهَا الْإِنْسَانُ إِنَّكَ كَادِحٌ إِلَىٰ رَبِّكَ كَدْحًا',
      'فَأَمَّا مَنْ أُوتِيَ كِتَابَهُ بِيَمِينِهِ',
      'فَسَوْفَ يُحَاسَبُ حِسَابًا يَسِيرًا',
      'وَيَنْقَلِبُ إِلَىٰ أَهْلِهِ مَسْرُورًا',
      'وَأَمَّا مَنْ أُوتِيَ كِتَابَهُ وَرَاءَ ظَهْرِهِ',
      'فَسَوْفَ يَدْعُو ثُبُورًا',
      'وَيَصْلَىٰ سَعِيرًا',
      'إِنَّهُ كَانَ فِي أَهْلِهِ مَسْرُورًا',
    ]),
    (590, 85, 'Al-Buruj', 'البُرُوجِ', 22, [
      'وَالسَّمَاءِ ذَاتِ الْبُرُوجِ',
      'وَالْيَوْمِ الْمَوْعُودِ',
      'وَشَاهِدٍ وَمَشْهُودٍ',
      'قُتِلَ أَصْحَابُ الْأُخْدُودِ',
      'النَّارِ ذَاتِ الْوَقُودِ',
      'إِذْ هُمْ عَلَيْهَا قُعُودٌ',
      'وَهُمْ عَلَىٰ مَا يَفْعَلُونَ بِالْمُؤْمِنِينَ شُهُودٌ',
      'إِنَّ بَطْشَ رَبِّكَ لَشَدِيدٌ',
      'إِنَّهُ هُوَ يُبْدِئُ وَيُعِيدُ',
      'وَهُوَ الْغَفُورُ الْوَدُودُ',
      'ذُو الْعَرْشِ الْمَجِيدُ',
      'بَلْ هُوَ قُرْآنٌ مَجِيدٌ',
      'فِي لَوْحٍ مَحْفُوظٍ',
    ]),
    (591, 86, 'At-Tariq', 'الطَّارِقِ', 17, [
      'وَالسَّمَاءِ وَالطَّارِقِ',
      'وَمَا أَدْرَاكَ مَا الطَّارِقُ',
      'النَّجْمُ الثَّاقِبُ',
      'إِنْ كُلُّ نَفْسٍ لَمَّا عَلَيْهَا حَافِظٌ',
      'فَلْيَنْظُرِ الْإِنْسَانُ مِمَّ خُلِقَ',
      'خُلِقَ مِنْ مَاءٍ دَافِقٍ',
      'يَخْرُجُ مِنْ بَيْنِ الصُّلْبِ وَالتَّرَائِبِ',
      'إِنَّهُ عَلَىٰ رَجْعِهِ لَقَادِرٌ',
      'يَوْمَ تُبْلَى السَّرَائِرُ',
      'وَالسَّمَاءِ ذَاتِ الرَّجْعِ',
      'وَالْأَرْضِ ذَاتِ الصَّدْعِ',
      'إِنَّهُ لَقَوْلٌ فَصْلٌ',
      'وَمَا هُوَ بِالْهَزْلِ',
    ]),
    (592, 87, 'Al-A\'la', 'الأَعْلَىٰ', 19, [
      'سَبِّحِ اسْمَ رَبِّكَ الْأَعْلَى',
      'الَّذِي خَلَقَ فَسَوَّىٰ',
      'وَالَّذِي قَدَّرَ فَهَدَىٰ',
      'وَالَّذِي أَخْرَجَ الْمَرْعَىٰ',
      'فَجَعَلَهُ غُثَاءً أَحْوَىٰ',
      'سَنُقْرِئُكَ فَلَا تَنْسَىٰ',
      'إِلَّا مَا شَاءَ اللَّهُ إِنَّهُ يَعْلَمُ الْجَهْرَ وَمَا يَخْفَىٰ',
      'وَنُيَسِّرُكَ لِلْيُسْرَىٰ',
      'فَذَكِّرْ إِنْ نَفَعَتِ الذِّكْرَىٰ',
      'قَدْ أَفْلَحَ مَنْ تَزَكَّىٰ',
      'وَذَكَرَ اسْمَ رَبِّهِ فَصَلَّىٰ',
      'بَلْ تُؤْثِرُونَ الْحَيَاةَ الدُّنْيَا',
      'وَالْآخِرَةُ خَيْرٌ وَأَبْقَىٰ',
    ]),
    (593, 89, 'Al-Fajr', 'الفَجْرِ', 30, [
      'وَالْفَجْرِ',
      'وَلَيَالٍ عَشْرٍ',
      'وَالشَّفْعِ وَالْوَتْرِ',
      'وَاللَّيْلِ إِذَا يَسْرِ',
      'هَلْ فِي ذَٰلِكَ قَسَمٌ لِذِي حِجْرٍ',
      'أَلَمْ تَرَ كَيْفَ فَعَلَ رَبُّكَ بِعَادٍ',
      'إِرَمَ ذَاتِ الْعِمَادِ',
      'الَّتِي لَمْ يُخْلَقْ مِثْلُهَا فِي الْبِلَادِ',
      'يَا أَيَّتُهَا النَّفْسُ الْمُطْمَئِنَّةُ',
      'ارْجِعِي إِلَىٰ رَبِّكِ رَاضِيَةً مَرْضِيَّةً',
      'فَادْخُلِي فِي عِبَادِي',
      'وَادْخُلِي جَنَّتِي',
      'وَجَاءَ رَبُّكَ وَالْمَلَكُ صَفًّا صَفًّا',
    ]),
    (594, 90, 'Al-Balad', 'البَلَدِ', 20, [
      'لَا أُقْسِمُ بِهَٰذَا الْبَلَدِ',
      'وَأَنْتَ حِلٌّ بِهَٰذَا الْبَلَدِ',
      'وَوَالِدٍ وَمَا وَلَدَ',
      'لَقَدْ خَلَقْنَا الْإِنْسَانَ فِي كَبَدٍ',
      'أَيَحْسَبُ أَنْ لَنْ يَقْدِرَ عَلَيْهِ أَحَدٌ',
      'أَلَمْ نَجْعَلْ لَهُ عَيْنَيْنِ',
      'وَلِسَانًا وَشَفَتَيْنِ',
      'وَهَدَيْنَاهُ النَّجْدَيْنِ',
      'فَلَا اقْتَحَمَ الْعَقَبَةَ',
      'وَمَا أَدْرَاكَ مَا الْعَقَبَةُ',
      'فَكُّ رَقَبَةٍ',
      'أَوْ إِطْعَامٌ فِي يَوْمٍ ذِي مَسْغَبَةٍ',
      'ثُمَّ كَانَ مِنَ الَّذِينَ آمَنُوا وَتَوَاصَوْا بِالصَّبْرِ',
    ]),
    (595, 91, 'Asy-Syams', 'الشَّمْسِ', 15, [
      'وَالشَّمْسِ وَضُحَاهَا',
      'وَالْقَمَرِ إِذَا تَلَاهَا',
      'وَالنَّهَارِ إِذَا جَلَّاهَا',
      'وَاللَّيْلِ إِذَا يَغْشَاهَا',
      'وَالسَّمَاءِ وَمَا بَنَاهَا',
      'وَالْأَرْضِ وَمَا طَحَاهَا',
      'وَنَفْسٍ وَمَا سَوَّاهَا',
      'فَأَلْهَمَهَا فُجُورَهَا وَتَقْوَاهَا',
      'قَدْ أَفْلَحَ مَنْ زَكَّاهَا',
      'وَقَدْ خَابَ مَنْ دَسَّاهَا',
      'كَذَّبَتْ ثَمُودُ بِطَغْوَاهَا',
      'فَقَالَ لَهُمْ رَسُولُ اللَّهِ نَاقَةَ اللَّهِ وَسُقْيَاهَا',
      'وَلَا يَخَافُ عُقْبَاهَا',
    ]),
    (596, 93, 'Ad-Duha', 'الضُّحَىٰ', 11, [
      'وَالضُّحَىٰ',
      'وَاللَّيْلِ إِذَا سَجَىٰ',
      'مَا وَدَّعَكَ رَبُّكَ وَمَا قَلَىٰ',
      'وَلَلْآخِرَةُ خَيْرٌ لَكَ مِنَ الْأُولَىٰ',
      'وَلَسَوْفَ يُعْطِيكَ رَبُّكَ فَتَرْضَىٰ',
      'أَلَمْ يَجِدْكَ يَتِيمًا فَآوَىٰ',
      'وَوَجَدَكَ ضَالًّا فَهَدَىٰ',
      'وَوَجَدَكَ عَائِلًا فَأَغْنَىٰ',
      'فَأَمَّا الْيَتِيمَ فَلَا تَقْهَرْ',
      'وَأَمَّا السَّائِلَ فَلَا تَنْهَرْ',
      'وَأَمَّا بِنِعْمَةِ رَبِّكَ فَحَدِّثْ',
      'أَلَمْ نَشْرَحْ لَكَ صَدْرَكَ',
      'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا',
    ]),
    (597, 95, 'At-Tin', 'التِّينِ', 8, [
      'وَالتِّينِ وَالزَّيْتُونِ',
      'وَطُورِ سِينِينَ',
      'وَهَٰذَا الْبَلَدِ الْأَمِينِ',
      'لَقَدْ خَلَقْنَا الْإِنْسَانَ فِي أَحْسَنِ تَقْوِيمٍ',
      'ثُمَّ رَدَدْنَاهُ أَسْفَلَ سَافِلِينَ',
      'إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ',
      'فَمَا يُكَذِّبُكَ بَعْدُ بِالدِّينِ',
      'أَلَيْسَ اللَّهُ بِأَحْكَمِ الْحَاكِمِينَ',
      'اقْرَأْ بِاسْمِ رَبِّكَ الَّذِي خَلَقَ',
      'خَلَقَ الْإِنْسَانَ مِنْ عَلَقٍ',
      'اقْرَأْ وَرَبُّكَ الْأَكْرَمُ',
      'الَّذِي عَلَّمَ بِالْقَلَمِ',
      'عَلَّمَ الْإِنْسَانَ مَا لَمْ يَعْلَمْ',
    ]),
    (598, 97, 'Al-Qadr', 'القَدْرِ', 5, [
      'إِنَّا أَنْزَلْنَاهُ فِي لَيْلَةِ الْقَدْرِ',
      'وَمَا أَدْرَاكَ مَا لَيْلَةُ الْقَدْرِ',
      'لَيْلَةُ الْقَدْرِ خَيْرٌ مِنْ أَلْفِ شَهْرٍ',
      'تَنَزَّلُ الْمَلَائِكَةُ وَالرُّوحُ فِيهَا بِإِذْنِ رَبِّهِمْ',
      'سَلَامٌ هِيَ حَتَّىٰ مَطْلَعِ الْفَجْرِ',
      'لَمْ يَكُنِ الَّذِينَ كَفَرُوا مِنْ أَهْلِ الْكِتَابِ',
      'رَسُولٌ مِنَ اللَّهِ يَتْلُو صُحُفًا مُطَهَّرَةً',
      'فِيهَا كُتُبٌ قَيِّمَةٌ',
      'وَمَا أُمِرُوا إِلَّا لِيَعْبُدُوا اللَّهَ مُخْلِصِينَ لَهُ الدِّينَ',
      'إِنَّ الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ أُولَٰئِكَ هُمْ خَيْرُ الْبَرِيَّةِ',
      'جَزَاؤُهُمْ عِنْدَ رَبِّهِمْ جَنَّاتُ عَدْنٍ',
      'رَضِيَ اللَّهُ عَنْهُمْ وَرَضُوا عَنْهُ',
      'ذَٰلِكَ لِمَنْ خَشِيَ رَبَّهُ',
    ]),
    (599, 99, 'Az-Zalzalah', 'الزَّلْزَلَةِ', 8, [
      'إِذَا زُلْزِلَتِ الْأَرْضُ زِلْزَالَهَا',
      'وَأَخْرَجَتِ الْأَرْضُ أَثْقَالَهَا',
      'وَقَالَ الْإِنْسَانُ مَا لَهَا',
      'يَوْمَئِذٍ تُحَدِّثُ أَخْبَارَهَا',
      'بِأَنَّ رَبَّكَ أَوْحَىٰ لَهَا',
      'يَوْمَئِذٍ يَصْدُرُ النَّاسُ أَشْتَاتًا لِيُرَوْا أَعْمَالَهُمْ',
      'فَمَنْ يَعْمَلْ مِثْقَالَ ذَرَّةٍ خَيْرًا يَرَهُ',
      'وَمَنْ يَعْمَلْ مِثْقَالَ ذَرَّةٍ شَرًّا يَرَهُ',
      'وَالْعَادِيَاتِ ضَبْحًا',
      'فَالْمُورِيَاتِ قَدْحًا',
      'فَالْمُغِيرَاتِ صُبْحًا',
      'فَأَثَرْنَ بِهِ نَقْعًا',
      'فَوَسَطْنَ بِهِ جَمْعًا',
    ]),
    (600, 101, 'Al-Qari\'ah', 'القَارِعَةِ', 11, [
      'الْقَارِعَةُ',
      'مَا الْقَارِعَةُ',
      'وَمَا أَدْرَاكَ مَا الْقَارِعَةُ',
      'يَوْمَ يَكُونُ النَّاسُ كَالْفَرَاشِ الْمَبْثُوثِ',
      'وَتَكُونُ الْجِبَالُ كَالْعِهْنِ الْمَنْفُوشِ',
      'فَأَمَّا مَنْ ثَقُلَتْ مَوَازِينُهُ',
      'فَهُوَ فِي عِيشَةٍ رَاضِيَةٍ',
      'وَأَمَّا مَنْ خَفَّتْ مَوَازِينُهُ',
      'فَأُمُّهُ هَاوِيَةٌ',
      'أَلْهَاكُمُ التَّكَاثُرُ',
      'حَتَّىٰ زُرْتُمُ الْمَقَابِرَ',
      'كَلَّا سَوْفَ تَعْلَمُونَ',
      'ثُمَّ لَتُسْأَلُنَّ يَوْمَئِذٍ عَنِ النَّعِيمِ',
    ]),
    (601, 103, 'Al-\'Asr & Al-Fil', 'العَصْرِ وَالفِيلِ', 3, [
      'وَالْعَصْرِ',
      'إِنَّ الْإِنْسَانَ لَفِي خُسْرٍ',
      'إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ',
      'وَيْلٌ لِكُلِّ هُمَزَةٍ لُمَزَةٍ',
      'الَّذِي جَمَعَ مَالًا وَعَدَّدَهُ',
      'أَيَحْسَبُ أَنَّ مَالَهُ أَخْلَدَهُ',
      'أَلَمْ تَرَ كَيْفَ فَعَلَ رَبُّكَ بِأَصْحَابِ الْفِيلِ',
      'أَلَمْ يَجْعَلْ كَيْدَهُمْ فِي تَضْلِيلٍ',
      'وَأَرْسَلَ عَلَيْهِمْ طَيْرًا أَبَابِيلَ',
      'تَرْمِيهِمْ بِحِجَارَةٍ مِنْ سِجِّيلٍ',
      'فَجَعَلَهُمْ كَعَصْفٍ مَأْكُولٍ',
      'لِإِيلَافِ قُرَيْشٍ',
      'فَلْيَعْبُدُوا رَبَّ هَٰذَا الْبَيْتِ',
    ]),
    (602, 108, 'Al-Ma\'un & Al-Kautsar', 'المَاعُونِ وَالكَوْثَرِ', 3, [
      'أَرَأَيْتَ الَّذِي يُكَذِّبُ بِالدِّينِ',
      'فَذَٰلِكَ الَّذِي يَدُعُّ الْيَتِيمَ',
      'وَلَا يَحُضُّ عَلَىٰ طَعَامِ الْمِسْكِينِ',
      'فَوَيْلٌ لِلْمُصَلِّينَ',
      'الَّذِينَ هُمْ عَنْ صَلَاتِهِمْ سَاهُونَ',
      'الَّذِينَ هُمْ يُرَاءُونَ',
      'وَيَمْنَعُونَ الْمَاعُونَ',
      'إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ',
      'فَصَلِّ لِرَبِّكَ وَانْحَرْ',
      'إِنَّ شَانِئَكَ هُوَ الْأَبْتَرُ',
      'الَّذِي أَطْعَمَهُمْ مِنْ جُوعٍ',
      'وَآمَنَهُمْ مِنْ خَوْفٍ',
      'سُبْحَانَ رَبِّكَ رَبِّ الْعِزَّةِ عَمَّا يَصِفُونَ',
    ]),
  ];

  for (final meta in middlePagesMeta) {
    final lines = <_LineSpec>[
      _LineSpec.header(
        surahNumber: meta.$2,
        surahNameArabic: meta.$4,
        surahNameLatin: meta.$3,
        ayahCount: meta.$5,
      ),
      const _LineSpec.basmalah(),
    ];
    for (int idx = 0; idx < meta.$6.length; idx++) {
      lines.add(
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: meta.$2,
            surahNameLatin: meta.$3,
            ayahNumber: idx + 1,
            arabicText: meta.$6[idx],
          ),
        ]),
      );
    }
    pages.add(
      _PageSpec(
        pageNumber: meta.$1,
        juzNumber: 30,
        primarySurahLatin: meta.$3,
        primarySurahArabic: meta.$4,
        lines: lines,
      ),
    );
  }

  // === HALAMAN 603: Al-Kafirun (109), An-Nashr (110), Al-Masad (111) ===
  pages.add(
    const _PageSpec(
      pageNumber: 603,
      juzNumber: 30,
      primarySurahLatin: 'Al-Kafirun • An-Nashr • Al-Masad',
      primarySurahArabic: 'الكَافِرُونَ • النَّصْرُ • المَسَدُ',
      lines: [
        _LineSpec.header(
          surahNumber: 109,
          surahNameArabic: 'الكَافِرُونَ',
          surahNameLatin: 'Al-Kafirun',
          ayahCount: 6,
        ),
        _LineSpec.basmalah(),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 109,
            surahNameLatin: 'Al-Kafirun',
            ayahNumber: 1,
            arabicText: 'قُلْ يَا أَيُّهَا الْكَافِرُونَ',
          ),
          _AyahSegment(
            surahNumber: 109,
            surahNameLatin: 'Al-Kafirun',
            ayahNumber: 2,
            arabicText: 'لَا أَعْبُدُ مَا تَعْبُدُونَ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 109,
            surahNameLatin: 'Al-Kafirun',
            ayahNumber: 3,
            arabicText: 'وَلَا أَنْتُمْ عَابِدُونَ مَا أَعْبُدُ',
          ),
          _AyahSegment(
            surahNumber: 109,
            surahNameLatin: 'Al-Kafirun',
            ayahNumber: 4,
            arabicText: 'وَلَا أَنَا عَابِدٌ مَا عَبَدْتُمْ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 109,
            surahNameLatin: 'Al-Kafirun',
            ayahNumber: 5,
            arabicText: 'وَلَا أَنْتُمْ عَابِدُونَ مَا أَعْبُدُ',
          ),
          _AyahSegment(
            surahNumber: 109,
            surahNameLatin: 'Al-Kafirun',
            ayahNumber: 6,
            arabicText: 'لَكُمْ دِينُكُمْ وَلِيَ دِينِ',
          ),
        ]),
        _LineSpec.header(
          surahNumber: 110,
          surahNameArabic: 'النَّصْرُ',
          surahNameLatin: 'An-Nashr',
          ayahCount: 3,
        ),
        _LineSpec.basmalah(),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 110,
            surahNameLatin: 'An-Nashr',
            ayahNumber: 1,
            arabicText: 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 110,
            surahNameLatin: 'An-Nashr',
            ayahNumber: 2,
            arabicText: 'وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 110,
            surahNameLatin: 'An-Nashr',
            ayahNumber: 3,
            arabicText: 'فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ إِنَّهُ كَانَ تَوَّابًا',
          ),
        ]),
        _LineSpec.header(
          surahNumber: 111,
          surahNameArabic: 'المَسَدُ',
          surahNameLatin: 'Al-Masad',
          ayahCount: 5,
        ),
        _LineSpec.basmalah(),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 111,
            surahNameLatin: 'Al-Masad',
            ayahNumber: 1,
            arabicText: 'تَبَّتْ يَدَا أَبِي لَهَبٍ وَتَبَّ',
          ),
          _AyahSegment(
            surahNumber: 111,
            surahNameLatin: 'Al-Masad',
            ayahNumber: 2,
            arabicText: 'مَا أَغْنَىٰ عَنْهُ مَالُهُ وَمَا كَسَبَ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 111,
            surahNameLatin: 'Al-Masad',
            ayahNumber: 3,
            arabicText: 'سَيَصْلَىٰ نَارًا ذَاتَ لَهَبٍ',
          ),
          _AyahSegment(
            surahNumber: 111,
            surahNameLatin: 'Al-Masad',
            ayahNumber: 4,
            arabicText: 'وَامْرَأَتُهُ حَمَّالَةَ الْحَطَبِ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 111,
            surahNameLatin: 'Al-Masad',
            ayahNumber: 5,
            arabicText: 'فِي جِيدِهَا حَبْلٌ مِنْ مَسَدٍ',
          ),
        ]),
      ],
    ),
  );

  // === HALAMAN 604: Al-Ikhlas (112), Al-Falaq (113), An-Nas (114) ===
  pages.add(
    const _PageSpec(
      pageNumber: 604,
      juzNumber: 30,
      primarySurahLatin: 'Al-Ikhlas • Al-Falaq • An-Nas',
      primarySurahArabic: 'الإِخْلَاصُ • الفَلَقُ • النَّاسُ',
      lines: [
        _LineSpec.header(
          surahNumber: 112,
          surahNameArabic: 'الإِخْلَاصُ',
          surahNameLatin: 'Al-Ikhlas',
          ayahCount: 4,
        ),
        _LineSpec.basmalah(),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 112,
            surahNameLatin: 'Al-Ikhlas',
            ayahNumber: 1,
            arabicText: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
          ),
          _AyahSegment(
            surahNumber: 112,
            surahNameLatin: 'Al-Ikhlas',
            ayahNumber: 2,
            arabicText: 'اللَّهُ الصَّمَدُ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 112,
            surahNameLatin: 'Al-Ikhlas',
            ayahNumber: 3,
            arabicText: 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
          ),
          _AyahSegment(
            surahNumber: 112,
            surahNameLatin: 'Al-Ikhlas',
            ayahNumber: 4,
            arabicText: 'وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ',
          ),
        ]),
        _LineSpec.header(
          surahNumber: 113,
          surahNameArabic: 'الفَلَقُ',
          surahNameLatin: 'Al-Falaq',
          ayahCount: 5,
        ),
        _LineSpec.basmalah(),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 113,
            surahNameLatin: 'Al-Falaq',
            ayahNumber: 1,
            arabicText: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
          ),
          _AyahSegment(
            surahNumber: 113,
            surahNameLatin: 'Al-Falaq',
            ayahNumber: 2,
            arabicText: 'مِنْ شَرِّ مَا خَلَقَ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 113,
            surahNameLatin: 'Al-Falaq',
            ayahNumber: 3,
            arabicText: 'وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ',
          ),
          _AyahSegment(
            surahNumber: 113,
            surahNameLatin: 'Al-Falaq',
            ayahNumber: 4,
            arabicText: 'وَمِنْ شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 113,
            surahNameLatin: 'Al-Falaq',
            ayahNumber: 5,
            arabicText: 'وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ',
          ),
        ]),
        _LineSpec.header(
          surahNumber: 114,
          surahNameArabic: 'النَّاسُ',
          surahNameLatin: 'An-Nas',
          ayahCount: 6,
        ),
        _LineSpec.basmalah(),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 114,
            surahNameLatin: 'An-Nas',
            ayahNumber: 1,
            arabicText: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
          ),
          _AyahSegment(
            surahNumber: 114,
            surahNameLatin: 'An-Nas',
            ayahNumber: 2,
            arabicText: 'مَلِكِ النَّاسِ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 114,
            surahNameLatin: 'An-Nas',
            ayahNumber: 3,
            arabicText: 'إِلَٰهِ النَّاسِ',
          ),
          _AyahSegment(
            surahNumber: 114,
            surahNameLatin: 'An-Nas',
            ayahNumber: 4,
            arabicText: 'مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 114,
            surahNameLatin: 'An-Nas',
            ayahNumber: 5,
            arabicText: 'الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ',
          ),
        ]),
        _LineSpec.ayahs([
          _AyahSegment(
            surahNumber: 114,
            surahNameLatin: 'An-Nas',
            ayahNumber: 6,
            arabicText: 'مِنَ الْجِنَّةِ وَالنَّاسِ',
          ),
        ]),
      ],
    ),
  );

  return pages;
}

/// Membuat efek suara halus lembaran kertas dibalik (~220 ms, 22050 Hz PCM 16-bit).
Uint8List _buildPaperFlipWav() {
  const int sampleRate = 22050;
  const int numSamples = 4850; // ~220 ms
  final samples = Int16List(numSamples);
  final rng = math.Random(42);

  double prev = 0.0;
  double prev2 = 0.0;
  for (int i = 0; i < numSamples; i++) {
    final t = i / numSamples;
    // Envelope lembut menyerupai gesekan kertas
    final env = math.sin(math.pi * math.pow(t, 0.72)) *
        (1.0 - 0.35 * t) *
        0.38;
    final white = (rng.nextDouble() * 2.0) - 1.0;
    // Band-pass ringan agar terdengar lembut seperti kertas tipis, bukan desis kasar
    final filtered = 0.52 * white + 0.32 * prev - 0.16 * prev2;
    prev2 = prev;
    prev = filtered;
    final val = (filtered * env * 32767.0).clamp(-32768.0, 32767.0).toInt();
    samples[i] = val;
  }
  return _encodePcm16MonoWav(samples, sampleRate);
}

/// Membuat audio fallback lembut berirama hangat (~1.3 detik) untuk sampel ayat
/// offline yang belum memiliki MP3 individual.
Uint8List _buildGentleTilawahChimeWav({required double baseFreq}) {
  const int sampleRate = 22050;
  const int numSamples = 28665; // ~1.3 detik
  final samples = Int16List(numSamples);

  for (int i = 0; i < numSamples; i++) {
    final sec = i / sampleRate;
    final progress = i / numSamples;
    final freq = progress < 0.45 ? baseFreq : baseFreq * 1.25;
    final env = math.sin(math.pi * progress) * math.exp(-1.6 * progress);
    final wave =
        0.65 * math.sin(2 * math.pi * freq * sec) +
        0.25 * math.sin(2 * math.pi * (freq * 1.5) * sec) +
        0.10 * math.sin(2 * math.pi * (freq * 2.0) * sec);
    samples[i] = (wave * env * 0.35 * 32767.0).clamp(-32768.0, 32767.0).toInt();
  }
  return _encodePcm16MonoWav(samples, sampleRate);
}

Uint8List _encodePcm16MonoWav(Int16List samples, int sampleRate) {
  final int dataSize = samples.length * 2;
  final int fileSize = 36 + dataSize;
  final buffer = ByteData(44 + dataSize);

  void writeAscii(int offset, String s) {
    for (int i = 0; i < s.length; i++) {
      buffer.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  writeAscii(0, 'RIFF');
  buffer.setUint32(4, fileSize, Endian.little);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  buffer.setUint32(16, 16, Endian.little); // PCM chunk size
  buffer.setUint16(20, 1, Endian.little); // AudioFormat = 1 (PCM)
  buffer.setUint16(22, 1, Endian.little); // NumChannels = 1 (Mono)
  buffer.setUint32(24, sampleRate, Endian.little);
  buffer.setUint32(28, sampleRate * 2, Endian.little); // ByteRate
  buffer.setUint16(32, 2, Endian.little); // BlockAlign
  buffer.setUint16(34, 16, Endian.little); // BitsPerSample
  writeAscii(36, 'data');
  buffer.setUint32(40, dataSize, Endian.little);

  for (int i = 0; i < samples.length; i++) {
    buffer.setInt16(44 + (i * 2), samples[i], Endian.little);
  }
  return buffer.buffer.asUint8List();
}
