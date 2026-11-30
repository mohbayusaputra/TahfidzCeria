import 'package:flutter/material.dart';
import '../../features/ustadz_ngaji/data/tajwid_lessons_catalog.dart';
import '../../features/ustadz_ngaji/domain/tajwid_lesson_models.dart';

/// Kategori warna Tajwid standar Mushaf Tajwid ramah anak.
enum MushafTajwidColorRule {
  none,

  /// Ghunnah (Nun/Mim bertasydid — dengung 2 harakat) -> Oranye
  ghunnah,

  /// Ikhfa' & Idgham (Nun sukun / tanwin / Mim sukun lebur/samar) -> Hijau
  ikhfaIdgham,

  /// Qalqalah (Huruf ق ط ب ج د sukun atau waqaf di akhir ayat) -> Biru Toska
  qalqalah,

  /// Mad Panjang (Mad Wajib/Jaiz/Lazim/Aridh >= 4 harakat atau tanda gelombang) -> Ungu
  madPanjang,
}

/// Mesin analisis Tajwid & Makhraj otomatis berbasis karakter Unicode Al-Qur'an.
///
/// Mendukung:
/// 1. Pewarnaan `TextSpan` per gugus huruf-harakat tanpa memutus ligatur Arab.
/// 2. Pembuatan materi `UstadzAyahLesson` dinamis untuk **ayat mana saja** di Mushaf!
abstract final class ArabicTajwidAnalyzer {
  // Warna Tajwid untuk kertas terang (Putih & Krem/Sepia)
  static const Color lightGhunnah = Color(0xFFEA580C);
  static const Color lightIkhfaIdgham = Color(0xFF16A34A);
  static const Color lightQalqalah = Color(0xFF0D9488);
  static const Color lightMad = Color(0xFF7C3AED);

  // Warna Tajwid cerah untuk Mode Malam (#1E202B)
  static const Color darkGhunnah = Color(0xFFFB923C);
  static const Color darkIkhfaIdgham = Color(0xFF4ADE80);
  static const Color darkQalqalah = Color(0xFF2DD4BF);
  static const Color darkMad = Color(0xFFC084FC);

  static const Set<String> _qalqalahLetters = {'ق', 'ط', 'ب', 'ج', 'د'};
  static const Set<String> _ikhfaIdghamLetters = {
    'ي', 'ن', 'م', 'و', 'ل', 'ر', 'ت', 'ث', 'ج', 'د',
    'ذ', 'ز', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ', 'ف', 'ق', 'ك', 'ب',
  };

  static bool _isDiacritic(int codeUnit) {
    return (codeUnit >= 0x064B && codeUnit <= 0x065F) ||
        codeUnit == 0x0670 ||
        (codeUnit >= 0x06D6 && codeUnit <= 0x06ED);
  }

  /// Memecah string Arab menjadi gugus `(huruf dasar + seluruh harakatnya)`
  /// agar pewarnaan `TextSpan` tidak pernah memisahkan harakat dari huruf induknya.
  static List<String> splitArabicClusters(String text) {
    if (text.isEmpty) return const [];
    final clusters = <String>[];
    final buffer = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      final cu = text.codeUnitAt(i);
      if (_isDiacritic(cu) && buffer.isNotEmpty) {
        buffer.writeCharCode(cu);
      } else {
        if (buffer.isNotEmpty) {
          clusters.add(buffer.toString());
          buffer.clear();
        }
        buffer.writeCharCode(cu);
      }
    }
    if (buffer.isNotEmpty) {
      clusters.add(buffer.toString());
    }
    return clusters;
  }

  static Color _colorForRule(MushafTajwidColorRule rule, {required bool isDark}) {
    switch (rule) {
      case MushafTajwidColorRule.ghunnah:
        return isDark ? darkGhunnah : lightGhunnah;
      case MushafTajwidColorRule.ikhfaIdgham:
        return isDark ? darkIkhfaIdgham : lightIkhfaIdgham;
      case MushafTajwidColorRule.qalqalah:
        return isDark ? darkQalqalah : lightQalqalah;
      case MushafTajwidColorRule.madPanjang:
        return isDark ? darkMad : lightMad;
      case MushafTajwidColorRule.none:
        return Colors.transparent;
    }
  }

  /// Menyusun daftar `TextSpan` berwarna Tajwid untuk satu baris/ayat Al-Qur'an.
  static List<InlineSpan> buildColoredTajwidSpans({
    required String arabicText,
    required TextStyle baseStyle,
    required bool isDarkTheme,
  }) {
    final clusters = splitArabicClusters(arabicText);
    if (clusters.isEmpty) {
      return [TextSpan(text: arabicText, style: baseStyle)];
    }

    // Temukan indeks cluster huruf Arab terakhir pada ayat (untuk Qalqalah waqaf)
    int lastLetterIdx = -1;
    for (int i = clusters.length - 1; i >= 0; i--) {
      final base = clusters[i][0];
      if (base.trim().isNotEmpty && base.codeUnitAt(0) >= 0x0621) {
        lastLetterIdx = i;
        break;
      }
    }

    final rules = List<MushafTajwidColorRule>.filled(
      clusters.length,
      MushafTajwidColorRule.none,
    );

    for (int i = 0; i < clusters.length; i++) {
      final c = clusters[i];
      final base = c[0];
      final hasShadda = c.contains('\u0651');
      final hasSukun = c.contains('\u0652');
      final hasTanwin =
          c.contains('\u064B') || c.contains('\u064C') || c.contains('\u064D');
      final hasMaddahSign =
          c.contains('\u0653') || base == 'آ' || c.contains('\u0670');

      // 1. Ghunnah Musyaddadah (نّ atau مّ)
      if ((base == 'ن' || base == 'م') && hasShadda) {
        rules[i] = MushafTajwidColorRule.ghunnah;
        continue;
      }

      // 2. Qalqalah Sugra (sukun tengah) atau Qalqalah Kubra (huruf akhir ayat)
      if (_qalqalahLetters.contains(base) &&
          (hasSukun || i == lastLetterIdx)) {
        rules[i] = MushafTajwidColorRule.qalqalah;
        continue;
      }

      // 3. Nun Sukun / Tanwin / Mim Sukun -> Ikhfa' / Idgham / Iqlab
      if ((base == 'ن' && hasSukun) || hasTanwin) {
        final nextBase = _nextNonSpaceLetter(clusters, i + 1);
        if (nextBase != null && _ikhfaIdghamLetters.contains(nextBase)) {
          rules[i] = MushafTajwidColorRule.ikhfaIdgham;
          continue;
        }
      }
      if (base == 'م' && hasSukun) {
        final nextBase = _nextNonSpaceLetter(clusters, i + 1);
        if (nextBase == 'ب' || nextBase == 'م') {
          rules[i] = MushafTajwidColorRule.ikhfaIdgham;
          continue;
        }
      }

      // 4. Mad Panjang (tanda maddah, alif khanjariyah, atau huruf mad di dekat akhir/hamzah)
      if (hasMaddahSign) {
        rules[i] = MushafTajwidColorRule.madPanjang;
        continue;
      }
      if ((base == 'ا' || base == 'و' || base == 'ي') &&
          c.length == 1 &&
          (i >= lastLetterIdx - 2 || _isFollowedByHamzah(clusters, i + 1))) {
        rules[i] = MushafTajwidColorRule.madPanjang;
      }
    }

    // Gabungkan cluster berurutan yang memiliki aturan warna sama agar efisien
    final spans = <InlineSpan>[];
    var currentRule = rules[0];
    final buf = StringBuffer(clusters[0]);

    void flush() {
      if (buf.isEmpty) return;
      final txt = buf.toString();
      if (currentRule == MushafTajwidColorRule.none) {
        spans.add(TextSpan(text: txt, style: baseStyle));
      } else {
        spans.add(
          TextSpan(
            text: txt,
            style: baseStyle.copyWith(
              color: _colorForRule(currentRule, isDark: isDarkTheme),
            ),
          ),
        );
      }
      buf.clear();
    }

    for (int i = 1; i < clusters.length; i++) {
      if (rules[i] == currentRule) {
        buf.write(clusters[i]);
      } else {
        flush();
        currentRule = rules[i];
        buf.write(clusters[i]);
      }
    }
    flush();
    return spans;
  }

  static String? _nextNonSpaceLetter(List<String> clusters, int startIdx) {
    for (int j = startIdx; j < clusters.length; j++) {
      final b = clusters[j][0];
      if (b.trim().isNotEmpty) return b;
    }
    return null;
  }

  static bool _isFollowedByHamzah(List<String> clusters, int startIdx) {
    final next = _nextNonSpaceLetter(clusters, startIdx);
    return next == 'ء' || next == 'أ' || next == 'إ' || next == 'ؤ' || next == 'ئ';
  }

  /// Membangun objek `UstadzAyahLesson` lengkap secara dinamis untuk ayat mana saja
  /// di Juz 30 (menggunakan katalog kurasi jika tersedia, atau penganalisis otomatis).
  static UstadzAyahLesson buildLessonForAyah({
    required int surahNumber,
    required String surahName,
    required int ayahNumber,
    required String arabicText,
  }) {
    // Gunakan pelajaran kurasi manual bila ayat persis ada di katalog unggulan
    for (final preset in TajwidLessonsCatalog.lessons) {
      if (preset.surahNumber == surahNumber &&
          preset.ayahNumber == ayahNumber) {
        return preset;
      }
    }

    final rawWords = arabicText
        .split(RegExp(r'\s+'))
        .where((w) => w.trim().isNotEmpty)
        .toList();

    final annotatedWords = <AnnotatedWord>[];
    for (int idx = 0; idx < rawWords.length; idx++) {
      final word = rawWords[idx];
      final isLastWord = idx == rawWords.length - 1;
      annotatedWords.add(
        _analyzeSingleWord(
          word: word,
          nextWord: idx + 1 < rawWords.length ? rawWords[idx + 1] : null,
          isLastWord: isLastWord,
        ),
      );
    }

    final makhrajGuides = _extractMakhrajGuides(arabicText);
    final expectedMs = (1400 + (rawWords.length * 780)).clamp(2600, 9500);

    return UstadzAyahLesson(
      id: 'dyn_${surahNumber}_$ayahNumber',
      surahNumber: surahNumber,
      surahName: surahName,
      ayahNumber: ayahNumber,
      fullArabic: arabicText,
      translationId:
          'Latihan bacaan tartil, tajwid, dan makhraj Surah $surahName Ayat $ayahNumber.',
      expectedDurationMs: expectedMs,
      words: annotatedWords,
      makhrajGuides: makhrajGuides,
    );
  }

  static AnnotatedWord _analyzeSingleWord({
    required String word,
    required String? nextWord,
    required bool isLastWord,
  }) {
    final cleanLetters = word.replaceAll(
      RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED]'),
      '',
    );
    final lastChar = cleanLetters.isNotEmpty
        ? cleanLetters[cleanLetters.length - 1]
        : '';

    // Deteksi hukum Tajwid dominan pada kata
    TajwidRuleType rule = TajwidRuleType.normal;
    String tajwidTip =
        'Bacalah setiap huruf dan harakat pada kata ini secara jelas (Izhar) dan tenang.';

    if (word.contains('اللَّه') || word.contains('اللَّهِ')) {
      rule = TajwidRuleType.lamJalalah;
      tajwidTip =
          'Lafadz Allah (Lam Jalalah): perhatikan tebal (Tafkhim) setelah fathah/dhammah atau tipis (Tarqiq) setelah kasrah.';
    } else if (word.contains('نّ') ||
        word.contains('نِّ') ||
        word.contains('نَّ') ||
        word.contains('نُّ') ||
        word.contains('مّ') ||
        word.contains('مَ') && word.contains('\u0651')) {
      // Cek lebih presisi dengan cluster tasydid pada ن atau م
      final clusters = splitArabicClusters(word);
      final hasGhunnah = clusters.any(
        (c) => (c[0] == 'ن' || c[0] == 'م') && c.contains('\u0651'),
      );
      if (hasGhunnah) {
        rule = TajwidRuleType.ghunnah;
        tajwidTip =
            'Ghunnah Musyaddadah: tahan suara mendengung halus di hidung selama 2 harakat penuh!';
      }
    }

    if (rule == TajwidRuleType.normal) {
      final clusters = splitArabicClusters(word);
      final hasMidQalqalah = clusters.any(
        (c) => _qalqalahLetters.contains(c[0]) && c.contains('\u0652'),
      );
      if ((isLastWord && _qalqalahLetters.contains(lastChar)) ||
          hasMidQalqalah) {
        rule = TajwidRuleType.qalqalah;
        tajwidTip = isLastWord
            ? 'Qalqalah Kubra: karena berhenti di akhir ayat pada huruf "$lastChar", pantulkan bunyinya dengan mantap!'
            : 'Qalqalah Sugra: terdapat huruf Qalqalah sukun di tengah kata, pantulkan secara ringan.';
      } else if (word.contains('نْ') ||
          word.contains('\u064B') ||
          word.contains('\u064C') ||
          word.contains('\u064D')) {
        if (nextWord != null && nextWord.isNotEmpty) {
          rule = TajwidRuleType.ghunnah;
          tajwidTip =
              'Hukum Nun Sukun / Tanwin bertemu kata berikutnya: perhatikan dengung lebur (Idgham) atau samar (Ikhfa\') 2 ketukan.';
        }
      } else if (word.contains('آ') ||
          word.contains('\u0653') ||
          word.contains('\u0670') ||
          cleanLetters.contains('ا') ||
          cleanLetters.contains('و') ||
          cleanLetters.contains('ي')) {
        rule = TajwidRuleType.mad;
        tajwidTip = isLastWord
            ? 'Mad di akhir ayat: panjangkan 2 hingga 4 ketukan secara rata sebelum berhenti (waqaf).'
            : 'Mad (Bacaan Panjang): panjangkan 2 harakat (atau 4–5 harakat bila bertemu Hamzah).';
      }
    }

    final makhraj = _describePrimaryMakhrajInWord(cleanLetters);

    return AnnotatedWord(
      arabicWord: word,
      latinReading: _transliterateSimple(word),
      tajwidRule: rule,
      tajwidTip: tajwidTip,
      makhrajLetter: makhraj.$1,
      makhrajTip: makhraj.$2,
    );
  }

  static (String, String) _describePrimaryMakhrajInWord(String cleanLetters) {
    const priorityMap = <String, String>{
      'ع': 'Huruf \'Ain (ع) keluar dari tengah tenggorokan dengan suara bersih dan dalam.',
      'ح': 'Huruf Ha\' bersih (ح) keluar halus dari tengah tenggorokan tanpa serak.',
      'خ': 'Huruf Kha\' (خ) keluar dari tenggorokan atas dengan sedikit getaran halus.',
      'غ': 'Huruf Ghain (غ) keluar dari tenggorokan atas secara tebal.',
      'ق': 'Huruf Qaf (ق) keluar dari pangkal lidah dekat tenggorokan dengan suara tebal.',
      'ص': 'Huruf Shad (ص) dibaca tebal (Isti\'la) dari ujung lidah dengan desis mantap.',
      'ض': 'Huruf Dhad (ض) keluar dari sisi lidah yang menyentuh gigi geraham atas.',
      'ط': 'Huruf Tha\' (ط) keluar tebal dari ujung lidah bertemu pangkal gigi seri atas.',
      'ظ': 'Huruf Zha\' (ظ) keluar tebal dengan ujung lidah sedikit menyentuh ujung gigi atas.',
      'ذ': 'Huruf Dzal (ذ) keluar lembut dari ujung lidah menyentuh ujung gigi seri atas.',
      'ث': 'Huruf Tsa\' (ث) keluar lembut dengan hembusan napas ringan di ujung lidah & gigi atas.',
      'ش': 'Huruf Syin (ش) keluar dari tengah lidah dengan hembusan angin menyebar lembut.',
      'ر': 'Huruf Ra\' (ر) keluar dari punggung ujung lidah dengan getaran tipis yang tidak berlebihan.',
    };

    for (final entry in priorityMap.entries) {
      if (cleanLetters.contains(entry.key)) {
        return (entry.key, entry.value);
      }
    }
    final fallbackLetter = cleanLetters.isNotEmpty ? cleanLetters[0] : 'ا';
    return (
      fallbackLetter,
      'Ucapkan huruf "$fallbackLetter" dengan artikulasi bibir dan lidah yang jelas serta tidak tergesa-gesa.',
    );
  }

  static List<MakhrajGuideItem> _extractMakhrajGuides(String arabicText) {
    const dictionary = <String, MakhrajGuideItem>{
      'ع': MakhrajGuideItem(
        letterArabic: 'ع',
        letterName: '\'Ain (Wasathul Halq)',
        articulationPlace: 'Tengah Tenggorokan',
        howToTip: 'Tekan lembut tengah tenggorokan agar berbeda jelas dari Hamzah (أ).',
      ),
      'ح': MakhrajGuideItem(
        letterArabic: 'ح',
        letterName: 'Ha\' Bersih (Wasathul Halq)',
        articulationPlace: 'Tengah Tenggorokan',
        howToTip: 'Hembuskan napas bersih dan nyaring dari tengah tenggorokan.',
      ),
      'ق': MakhrajGuideItem(
        letterArabic: 'ق',
        letterName: 'Qaf (Aqshal Lisan)',
        articulationPlace: 'Pangkal Lidah',
        howToTip: 'Angkat pangkal lidah ke langit-langit belakang sehingga terdengar tebal.',
      ),
      'ذ': MakhrajGuideItem(
        letterArabic: 'ذ',
        letterName: 'Dzal (Tharful Lisan)',
        articulationPlace: 'Ujung Lidah & Ujung Gigi Atas',
        howToTip: 'Sentuhkan ujung lidah ke ujung gigi seri atas secara lembut.',
      ),
      'ث': MakhrajGuideItem(
        letterArabic: 'ث',
        letterName: 'Tsa\' (Tharful Lisan)',
        articulationPlace: 'Ujung Lidah & Ujung Gigi Atas',
        howToTip: 'Sentuhkan ujung lidah ke ujung gigi atas sambil mengalirkan napas tipis.',
      ),
      'ش': MakhrajGuideItem(
        letterArabic: 'ش',
        letterName: 'Syin (Wasathul Lisan)',
        articulationPlace: 'Tengah Lidah',
        howToTip: 'Angkat tengah lidah mendekati langit-langit hingga udara menyebar ("syyy").',
      ),
      'ص': MakhrajGuideItem(
        letterArabic: 'ص',
        letterName: 'Shad (Isti\'la Tebal)',
        articulationPlace: 'Ujung Lidah Belakang Gigi Bawah',
        howToTip: 'Tebalkan pangkal lidah sambil mengeluarkan desis "sh" yang bulat.',
      ),
      'ط': MakhrajGuideItem(
        letterArabic: 'ط',
        letterName: 'Tha\' (Tebal & Qalqalah)',
        articulationPlace: 'Ujung Lidah & Pangkal Gigi Atas',
        howToTip: 'Tempelkan ujung lidah dengan mantap dan tebalkan suara.',
      ),
      'د': MakhrajGuideItem(
        letterArabic: 'د',
        letterName: 'Dal (Tharful Lisan)',
        articulationPlace: 'Ujung Lidah',
        howToTip: 'Sentuhkan ujung lidah ke pangkal gigi atas; pantulkan bila berharakat sukun.',
      ),
      'ب': MakhrajGuideItem(
        letterArabic: 'ب',
        letterName: 'Ba\' (Asy-Syafatain)',
        articulationPlace: 'Dua Bibir',
        howToTip: 'Katupkan kedua bibir dengan mantap; pantulkan bila sukun (Qalqalah).',
      ),
      'ن': MakhrajGuideItem(
        letterArabic: 'ن',
        letterName: 'Nun & Ghunnah',
        articulationPlace: 'Ujung Lidah & Rongga Hidung',
        howToTip: 'Jika bertasydid (نّ), tahan dengung di pangkal hidung 2 ketukan.',
      ),
      'م': MakhrajGuideItem(
        letterArabic: 'م',
        letterName: 'Mim (Asy-Syafatain)',
        articulationPlace: 'Dua Bibir',
        howToTip: 'Rapatkan kedua bibir; tahan dengung 2 ketukan bila bertasydid (مّ).',
      ),
    };

    final found = <MakhrajGuideItem>[];
    for (final entry in dictionary.entries) {
      if (arabicText.contains(entry.key)) {
        found.add(entry.value);
        if (found.length >= 3) break;
      }
    }
    if (found.isEmpty) {
      found.add(dictionary['ن']!);
    }
    return found;
  }

  static String _transliterateSimple(String arabicWord) {
    const map = <String, String>{
      'ا': 'a', 'أ': 'a', 'إ': 'i', 'آ': 'aa', 'ب': 'b', 'ت': 't',
      'ث': 'ts', 'ج': 'j', 'ح': 'h', 'خ': 'kh', 'د': 'd', 'ذ': 'dz',
      'ر': 'r', 'ز': 'z', 'س': 's', 'ش': 'sy', 'ص': 'sh', 'ض': 'dh',
      'ط': 'th', 'ظ': 'zh', 'ع': '\'', 'غ': 'gh', 'ف': 'f', 'ق': 'q',
      'ك': 'k', 'ل': 'l', 'م': 'm', 'ن': 'n', 'ه': 'h', 'ة': 'h',
      'و': 'w', 'ي': 'y', 'ى': 'a', 'ء': '\'',
      '\u064E': 'a', '\u064F': 'u', '\u0650': 'i',
      '\u064B': 'an', '\u064C': 'un', '\u064D': 'in',
    };
    final sb = StringBuffer();
    for (int i = 0; i < arabicWord.length; i++) {
      final ch = arabicWord[i];
      if (map.containsKey(ch)) {
        sb.write(map[ch]);
      }
    }
    final out = sb.toString();
    return out.isEmpty ? arabicWord : out;
  }
}
