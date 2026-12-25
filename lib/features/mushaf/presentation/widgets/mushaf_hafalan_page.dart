import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/arabic_tajwid_analyzer.dart';
import '../../data/models/ayah_hotspot_model.dart';
import '../../data/models/mushaf_page_model.dart';
import '../../data/models/quran_page_model.dart';
import '../../data/repositories/mushaf_repository.dart';
import '../../domain/mushaf_session_state.dart';

const String kMushafFont = 'UthmanicHafs';
const String _basmalah = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ';
const int _kRows = 15;
const double _refFont = 40.0;

/// Warna pastel 3 blok halaman hafalan (baris 1–5, 6–10, 11–15).
List<Color> mushafBlockColors(bool isDark) => isDark
    ? const [Color(0xFF1F2E2B), Color(0xFF2E2B1F), Color(0xFF2C2234)]
    : const [Color(0xFFE3F5EC), Color(0xFFFFF3D4), Color(0xFFF7E6F1)];

/// Warna tajwid dari kelas Quran.com.
Color? mushafTajwidColor(String? rule, bool isDark) {
  if (rule == null) return null;
  switch (rule) {
    case 'ghunnah':
      return isDark
          ? ArabicTajwidAnalyzer.darkGhunnah
          : ArabicTajwidAnalyzer.lightGhunnah;
    case 'ikhafa':
    case 'ikhafa_shafawi':
    case 'iqlab':
    case 'idgham_ghunnah':
    case 'idgham_shafawi':
    case 'idgham_mutajanisayn':
    case 'idgham_mutaqaribayn':
      return isDark
          ? ArabicTajwidAnalyzer.darkIkhfaIdgham
          : ArabicTajwidAnalyzer.lightIkhfaIdgham;
    case 'qalaqah':
      return isDark
          ? ArabicTajwidAnalyzer.darkQalqalah
          : ArabicTajwidAnalyzer.lightQalqalah;
    case 'madda_normal':
    case 'madda_permissible':
    case 'madda_obligatory':
    case 'madda_necessary':
      return isDark
          ? ArabicTajwidAnalyzer.darkMad
          : ArabicTajwidAnalyzer.lightMad;
    case 'ham_wasl':
    case 'slnt':
    case 'laam_shamsiyah':
    case 'idgham_wo_ghunnah':
      return isDark ? const Color(0xFF8D93AB) : const Color(0xFF9AA0B5);
  }
  return null;
}

String _toArabicDigits(int n) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return n.toString().split('').map((c) => d[int.parse(c)]).join();
}

enum _RowKind { empty, text, header, basmalah }

class _RowInfo {
  const _RowInfo(this.kind, {this.index = 0, this.surah = 0});
  final _RowKind kind;
  final int index;
  final int surah;
}

/// Cache lebar kata (pada ukuran referensi) per halaman; lebar skala linear.
final Map<int, List<List<double>>> _widthCache = {};

List<List<double>> _measurePage(QuranPage page) {
  return _widthCache.putIfAbsent(page.pageNumber, () {
    final result = <List<double>>[];
    for (final line in page.lines) {
      final widths = <double>[];
      for (final w in line) {
        if (w.isEnd) {
          widths.add(_refFont * 1.10);
          continue;
        }
        final tp = TextPainter(
          text: TextSpan(
            text: w.text,
            style: const TextStyle(
              fontFamily: kMushafFont,
              fontSize: _refFont,
              height: 1.0,
            ),
          ),
          textDirection: TextDirection.rtl,
          textScaler: TextScaler.noScaling,
        )..layout();
        widths.add(tp.width + 0.6);
        tp.dispose();
      }
      result.add(widths);
    }
    if (_widthCache.length > 40) {
      _widthCache.remove(_widthCache.keys.first);
    }
    return result;
  });
}

/// Satu halaman Mushaf Hafalan 15 baris:
/// - Font Uthmanic Hafs besar & tajam, Tajwid Warna per kata.
/// - Bingkai ornamen tipis agar area teks 15 baris tampil maksimal di portrait.
/// - 3 blok latar pastel (awal, tengah, akhir).
/// - Ketuk ayat untuk audio, ketuk area kosong/header untuk tap-to-toggle kontrol.
class MushafHafalanPage extends StatelessWidget {
  const MushafHafalanPage({
    super.key,
    required this.pageData,
    required this.paperTheme,
    required this.tajwidColorMode,
    required this.hideVersesMode,
    required this.showKeywordColumn,
    required this.peekedHotspotIds,
    required this.memorizedAyahKeys,
    required this.onTapHotspot,
    required this.surahResolver,
    this.selectedAyahKey,
    this.onTapEmptyArea,
  });

  final MushafPageData pageData;
  final MushafPaperTheme paperTheme;
  final bool tajwidColorMode;
  final bool hideVersesMode;
  final bool showKeywordColumn;
  final Set<String> peekedHotspotIds;
  final Set<String> memorizedAyahKeys;
  final ValueChanged<AyahHotspot> onTapHotspot;
  final SurahInfo? Function(int surah) surahResolver;
  final String? selectedAyahKey;
  final VoidCallback? onTapEmptyArea;

  @override
  Widget build(BuildContext context) {
    final isDark = paperTheme.isDark;
    final ornamentColor = isDark
        ? const Color(0xFF4A526E)
        : const Color(0xFFD5BE8C);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: onTapEmptyArea,
      child: Container(
        decoration: BoxDecoration(
          color: paperTheme.paperColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ornamentColor, width: 1.4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Container(
          margin: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9.5),
            border: Border.all(
              color: ornamentColor.withValues(alpha: 0.45),
              width: 0.8,
            ),
          ),
          child: pageData.isReadyOffline
              ? _buildPage(context)
              : _LoadingPage(pageNumber: pageData.pageNumber, isDark: isDark),
        ),
      ),
    );
  }

  Widget _buildPage(BuildContext context) {
    final quran = pageData.quran!;
    final isDark = paperTheme.isDark;
    final ink = isDark ? const Color(0xFFEDE9DC) : const Color(0xFF1A1D2B);
    final subInk = isDark ? Colors.white70 : AppColors.textSecondary;
    final juz = pageData.juzNumber;
    final isJuzStart = MushafRepository.juzStartPages.contains(
      pageData.pageNumber,
    );
    final juzColor = _juzColor(juz, isDark);
    final first = surahResolver(quran.firstSurah);

    return Column(
      children: [
        // Header halaman tipis seperti Mushaf cetak standar 15 baris:
        // Kanan: Juz X  •  Tengah: Nama Surah Arab  •  Kiri: Hal. XXX
        SizedBox(
          height: 22,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: juzColor.withValues(
                      alpha: isJuzStart ? 0.90 : 0.18,
                    ),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    isJuzStart ? 'Juz $juz ★' : 'Juz $juz',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: isJuzStart
                          ? Colors.white
                          : (isDark ? Colors.white : AppColors.textPrimary),
                      height: 1.1,
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        first == null ? '' : 'سُورَةُ ${first.arabic}',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: kMushafFont,
                          fontSize: 14.5,
                          color: subInk,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  'Hal. ${pageData.pageNumber}',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: subInk,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(3, 0, 3, 3),
            child: LayoutBuilder(
              builder: (context, box) {
                final totalW = box.maxWidth;
                final kwW = showKeywordColumn
                    ? (totalW * 0.18).clamp(50.0, 78.0)
                    : 0.0;
                return Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    if (showKeywordColumn) ...[
                      SizedBox(
                        width: kwW,
                        child: _buildKeywordColumn(quran, ink, subInk),
                      ),
                      const SizedBox(width: 3),
                    ],
                    Expanded(child: _buildTextArea(quran, ink)),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Color _juzColor(int juz, bool isDark) {
    const palette = [
      Color(0xFF2EC4B6),
      Color(0xFFFF9F1C),
      Color(0xFF8367C7),
      Color(0xFFFF758F),
      Color(0xFF4EA8DE),
      Color(0xFF7BC96F),
    ];
    return palette[(juz - 1) % palette.length];
  }

  /// Menyusun jenis tiap baris 1–15 (teks / judul surah / basmalah / kosong).
  Map<int, _RowInfo> _rowMap(QuranPage quran) {
    final rows = <int, _RowInfo>{};
    for (var i = 0; i < quran.lines.length; i++) {
      final ln = quran.lineNumbers[i];
      rows[ln] = _RowInfo(_RowKind.text, index: i);
      final w = quran.lines[i].first;
      if (w.position == 1 && w.ayah == 1 && w.surah != 1) {
        final prev = i == 0 ? 0 : quran.lineNumbers[i - 1];
        final gap = ln - prev - 1;
        if (gap >= 2 && w.surah != 9) {
          rows[ln - 1] = _RowInfo(_RowKind.basmalah, surah: w.surah);
          rows[ln - 2] = _RowInfo(_RowKind.header, surah: w.surah);
        } else if (gap >= 1) {
          rows[ln - 1] = _RowInfo(_RowKind.header, surah: w.surah);
        }
      }
    }
    return rows;
  }

  int _rowOffset(QuranPage quran) {
    if (pageData.pageNumber > 2 || quran.lineNumbers.isEmpty) return 0;
    return ((_kRows - quran.lineNumbers.last) / 2).floor().clamp(0, _kRows);
  }

  Widget _buildTextArea(QuranPage quran, Color ink) {
    final isDark = paperTheme.isDark;
    final blocks = mushafBlockColors(isDark);
    final rows = _rowMap(quran);
    final offset = _rowOffset(quran);
    final measured = _measurePage(quran);
    final labeledAyahs = <String>{};

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight;
        if (w <= 0 || h <= 0) return const SizedBox.shrink();
        const sidePad = 5.0;
        final availW = box.maxWidth - sidePad * 2;
        if (availW <= 4 || h <= 0) return const SizedBox.shrink();
        final rowH = h / _kRows;

        // Maksimalkan ukuran font Arab 15 baris agar penuh & tajam tanpa overflow.
        var maxNatural = 0.0;
        for (final widths in measured) {
          final total =
              widths.fold<double>(0, (a, b) => a + b) +
              (widths.length - 1) * 0.055 * _refFont;
          if (total > maxNatural) maxNatural = total;
        }
        var fontSize = rowH * 0.72;
        if (maxNatural > 0) {
          final maxFit = availW * _refFont / maxNatural;
          if (maxFit < 8.0) {
            fontSize = maxFit.clamp(2.0, 8.0);
          } else {
            fontSize = fontSize.clamp(8.0, maxFit);
          }
        }
        final scale = fontSize / _refFont;

        final children = <Widget>[
          // 3 blok latar pastel (baris 1–5, 6–10, 11–15)
          for (var b = 0; b < 3; b++)
            Positioned(
              left: 0,
              right: 0,
              top: b * 5 * rowH + 0.5,
              height: 5 * rowH - 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: blocks[b],
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
        ];

        rows.forEach((ln, info) {
          final top = (ln - 1 + offset) * rowH;
          if (ln - 1 + offset < 0 || ln - 1 + offset >= _kRows) return;
          switch (info.kind) {
            case _RowKind.text:
              children.add(
                _buildTextLine(
                  quran: quran,
                  lineIndex: info.index,
                  widths: measured[info.index],
                  top: top,
                  rowH: rowH,
                  availW: availW,
                  sidePad: sidePad,
                  fontSize: fontSize,
                  scale: scale,
                  ink: ink,
                  labeledAyahs: labeledAyahs,
                ),
              );
            case _RowKind.header:
              children.add(
                Positioned(
                  left: sidePad,
                  right: sidePad,
                  top: top + rowH * 0.08,
                  height: rowH * 0.84,
                  child: _SurahBanner(
                    surah: surahResolver(info.surah),
                    isDark: isDark,
                  ),
                ),
              );
            case _RowKind.basmalah:
              children.add(
                Positioned(
                  left: sidePad,
                  right: sidePad,
                  top: top,
                  height: rowH,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _basmalah,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: kMushafFont,
                          fontSize: fontSize,
                          color: ink,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            case _RowKind.empty:
              break;
          }
        });

        return Stack(clipBehavior: Clip.none, children: children);
      },
    );
  }

  Widget _buildTextLine({
    required QuranPage quran,
    required int lineIndex,
    required List<double> widths,
    required double top,
    required double rowH,
    required double availW,
    required double sidePad,
    required double fontSize,
    required double scale,
    required Color ink,
    required Set<String> labeledAyahs,
  }) {
    final line = quran.lines[lineIndex];
    final n = line.length;
    final scaled = [for (final x in widths) x * scale];
    final total = scaled.fold<double>(0, (a, b) => a + b);
    var gap = n > 1 ? (availW - total) / (n - 1) : 0.0;
    var start = 0.0;
    if (gap > fontSize * 0.85) {
      gap = fontSize * 0.28;
      start = ((availW - total - gap * (n - 1)) / 2).clamp(0.0, availW);
    }
    gap = gap.clamp(0.0, double.infinity);

    final hotspotsByKey = {for (final h in pageData.hotspots) h.ayahKey: h};
    final isDark = paperTheme.isDark;

    final xs = <double>[];
    var cursor = start;
    for (var i = 0; i < n; i++) {
      xs.add(cursor);
      cursor += scaled[i] + gap;
    }

    final children = <Widget>[];
    var i = 0;
    while (i < n) {
      final word = line[i];
      final hotspot = hotspotsByKey[word.ayahKey];
      final isSelected = selectedAyahKey == word.ayahKey;
      final peeked = hotspot != null && peekedHotspotIds.contains(hotspot.id);
      final covered = hideVersesMode && !peeked && !word.isEnd;
      final semanticLabel =
          hotspot != null && labeledAyahs.add(word.ayahKey)
              ? '${hotspot.surahNameLatin} Ayat ${hotspot.ayahNumber}'
              : null;

      Widget wrapTap(Widget child, {bool excludeChildSemantics = true}) {
        final gesture = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: hotspot == null ? null : () => onTapHotspot(hotspot),
          child: child,
        );
        if (semanticLabel == null) return gesture;
        if (!excludeChildSemantics) {
          return Semantics(
            button: true,
            label: semanticLabel,
            child: gesture,
          );
        }
        return Semantics(
          button: true,
          excludeSemantics: true,
          label: semanticLabel,
          child: gesture,
        );
      }

      if (covered) {
        var j = i;
        while (j + 1 < n &&
            !line[j + 1].isEnd &&
            line[j + 1].ayahKey == word.ayahKey) {
          j++;
        }
        final coverRight = sidePad + xs[i];
        final coverWidth = xs[j] + scaled[j] - xs[i];
        children.add(
          Positioned(
            right: coverRight,
            top: rowH * 0.1,
            width: coverWidth,
            height: rowH * 0.8,
            child: wrapTap(
              _CloudCover(
                label: 'Ketuk intip Ayat ${word.ayah}',
                isDark: isDark,
                selected: isSelected,
              ),
              excludeChildSemantics: false,
            ),
          ),
        );
        i = j + 1;
        continue;
      }

      final right = sidePad + xs[i];
      if (word.isEnd) {
        final memorized = memorizedAyahKeys.contains(word.ayahKey);
        children.add(
          Positioned(
            right: right,
            top: 0,
            width: scaled[i],
            height: rowH,
            child: wrapTap(
              Center(
                child: _AyahEndMarker(
                  number: word.ayah,
                  size: fontSize * 1.02,
                  isDark: isDark,
                  memorized: memorized,
                  selected: isSelected,
                ),
              ),
            ),
          ),
        );
      } else {
        children.add(
          Positioned(
            right: right,
            top: 0,
            width: scaled[i] + gap,
            height: rowH,
            child: wrapTap(
              DecoratedBox(
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(
                          alpha: isDark ? 0.30 : 0.22,
                        )
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: OverflowBox(
                  alignment: Alignment.center,
                  maxWidth: double.infinity,
                  maxHeight: double.infinity,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        for (final seg in word.segments)
                          TextSpan(
                            text: seg.text,
                            style: tajwidColorMode
                                ? TextStyle(
                                    color: mushafTajwidColor(seg.rule, isDark),
                                  )
                                : null,
                          ),
                      ],
                    ),
                    textDirection: TextDirection.rtl,
                    softWrap: false,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontFamily: kMushafFont,
                      fontSize: fontSize,
                      color: ink,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }
      i++;
    }

    return Positioned(
      left: 0,
      right: 0,
      top: top,
      height: rowH,
      child: Stack(clipBehavior: Clip.none, children: children),
    );
  }

  Widget _buildKeywordColumn(QuranPage quran, Color ink, Color subInk) {
    final isDark = paperTheme.isDark;
    final rows = _rowMap(quran);
    final offset = _rowOffset(quran);
    final hotspotsByKey = {for (final h in pageData.hotspots) h.ayahKey: h};

    return LayoutBuilder(
      builder: (context, box) {
        final rowH = box.maxHeight / _kRows;
        final children = <Widget>[];
        rows.forEach((ln, info) {
          if (info.kind != _RowKind.text) return;
          final starts = [
            for (final w in quran.lines[info.index])
              if (!w.isEnd && w.position == 1) w,
          ];
          if (starts.isEmpty) return;
          final entries = starts.take(2).toList();
          children.add(
            Positioned(
              left: 0,
              right: 0,
              top: (ln - 1 + offset) * rowH,
              height: rowH,
              child: Column(
                children: [
                  for (final w in entries)
                    Expanded(
                      child: _KeywordChip(
                        word: w,
                        hotspot: hotspotsByKey[w.ayahKey],
                        isDark: isDark,
                        ink: ink,
                        selected: selectedAyahKey == w.ayahKey,
                        onTap: onTapHotspot,
                      ),
                    ),
                ],
              ),
            ),
          );
        });
        return DecoratedBox(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.04)
                : Colors.black.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Stack(clipBehavior: Clip.none, children: children),
        );
      },
    );
  }
}

class _KeywordChip extends StatelessWidget {
  const _KeywordChip({
    required this.word,
    required this.hotspot,
    required this.isDark,
    required this.ink,
    required this.selected,
    required this.onTap,
  });

  final QuranWord word;
  final AyahHotspot? hotspot;
  final bool isDark;
  final Color ink;
  final bool selected;
  final ValueChanged<AyahHotspot> onTap;

  @override
  Widget build(BuildContext context) {
    final words = (hotspot?.arabicSnippet ?? word.text).split(' ');
    final snippet = words.take(3).join(' ');
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: hotspot == null ? null : () => onTap(hotspot!),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.22)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.rtl,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${word.ayah}',
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
              ),
              const SizedBox(width: 3),
              Text(
                snippet,
                textDirection: TextDirection.rtl,
                softWrap: false,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: kMushafFont,
                  fontSize: 13,
                  color: ink,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahBanner extends StatelessWidget {
  const _SurahBanner({required this.surah, required this.isDark});

  final SurahInfo? surah;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF34506B), Color(0xFF2B3F55)]
              : const [Color(0xFFCDEBF7), Color(0xFFE8F6FC)],
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? const Color(0xFF5B87AD) : const Color(0xFF7CC6FE),
          width: 1.4,
        ),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            surah == null ? '' : 'سُورَةُ ${surah!.arabic}',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: kMushafFont,
              fontSize: 22,
              color: isDark ? Colors.white : const Color(0xFF0B3C5D),
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _CloudCover extends StatelessWidget {
  const _CloudCover({
    required this.label,
    required this.isDark,
    required this.selected,
  });

  final String label;
  final bool isDark;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF2D354C), Color(0xFF252B3E)]
              : const [Color(0xFFE3F4FE), Color(0xFFD0ECFC)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected
              ? AppColors.primary
              : (isDark ? const Color(0xFF4EA8DE) : const Color(0xFF7CC6FE)),
          width: selected ? 2 : 1.3,
        ),
      ),
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_rounded,
                  size: 16,
                  color: isDark
                      ? const Color(0xFF90E0EF)
                      : const Color(0xFF0077B6),
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF023E8A),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AyahEndMarker extends StatelessWidget {
  const _AyahEndMarker({
    required this.number,
    required this.size,
    required this.isDark,
    required this.memorized,
    required this.selected,
  });

  final int number;
  final double size;
  final bool isDark;
  final bool memorized;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final border = memorized
        ? AppColors.success
        : (isDark ? const Color(0xFFD4B866) : const Color(0xFF9A7B2F));
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: memorized
            ? AppColors.success.withValues(alpha: 0.18)
            : (selected
                  ? AppColors.primary.withValues(alpha: 0.25)
                  : Colors.transparent),
        border: Border.all(color: border, width: 1.4),
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Text(
              _toArabicDigits(number),
              style: TextStyle(
                fontFamily: kMushafFont,
                fontSize: size * 0.5,
                color: border,
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingPage extends StatelessWidget {
  const _LoadingPage({required this.pageNumber, required this.isDark});

  final int pageNumber;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(height: 10),
          Text(
            'Halaman $pageNumber',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 14,
              color: isDark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
