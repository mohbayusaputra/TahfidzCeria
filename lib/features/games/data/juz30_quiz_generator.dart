import 'dart:math' as math;
import '../../mushaf/data/models/ayah_hotspot_model.dart';
import '../../mushaf/data/models/mushaf_page_model.dart';
import '../../mushaf/data/repositories/memorization_history_service.dart';
import '../domain/quiz_models.dart';

class _SurahAyahPair {
  const _SurahAyahPair({
    required this.surahNumber,
    required this.surahName,
    required this.ayah1Num,
    required this.ayah1Text,
    required this.ayah2Text,
  });

  final int surahNumber;
  final String surahName;
  final int ayah1Num;
  final String ayah1Text;
  final String ayah2Text;

  String get pairId => '$surahNumber:$ayah1Num';
  String get key1 => '$surahNumber:$ayah1Num';
  String get key2 => '$surahNumber:${ayah1Num + 1}';
}

class _AyahClueItem {
  const _AyahClueItem({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.arabicText,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String arabicText;

  String get ayahKey => '$surahNumber:$ayahNumber';
}

class _PuzzleSeed {
  const _PuzzleSeed({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.tokens,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final List<String> tokens;

  String get ayahKey => '$surahNumber:$ayahNumber';
}

class _RankedCandidate<T> {
  const _RankedCandidate({
    required this.item,
    required this.tier,
    required this.badge,
  });

  final T item;
  final int tier;
  final String? badge;
}

/// Generator soal offline untuk ke-3 Mini-Games berbasis Juz 30 (PRD Bab 3.6 & Fase 5A).
///
/// Memprioritaskan soal secara bertingkat:
/// 1. Ayat/surah yang baru dihafal hari ini (`Murajaah Hafalan Hari Ini 🌟`)
/// 2. Ayat/surah dari riwayat hafalan sebelumnya (`Dari Riwayat Hafalanmu ✓`)
/// 3. Ayat umum Juz 30 sebagai pelengkap jika hafalan belum mencapai kuota soal
abstract final class Juz30QuizGenerator {
  static const List<_SurahAyahPair> _ayahPairs = [
    _SurahAyahPair(
      surahNumber: 112,
      surahName: 'Al-Ikhlas',
      ayah1Num: 1,
      ayah1Text: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
      ayah2Text: 'اللَّهُ الصَّمَدُ',
    ),
    _SurahAyahPair(
      surahNumber: 112,
      surahName: 'Al-Ikhlas',
      ayah1Num: 2,
      ayah1Text: 'اللَّهُ الصَّمَدُ',
      ayah2Text: 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
    ),
    _SurahAyahPair(
      surahNumber: 112,
      surahName: 'Al-Ikhlas',
      ayah1Num: 3,
      ayah1Text: 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
      ayah2Text: 'وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ',
    ),
    _SurahAyahPair(
      surahNumber: 113,
      surahName: 'Al-Falaq',
      ayah1Num: 1,
      ayah1Text: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
      ayah2Text: 'مِنْ شَرِّ مَا خَلَقَ',
    ),
    _SurahAyahPair(
      surahNumber: 113,
      surahName: 'Al-Falaq',
      ayah1Num: 2,
      ayah1Text: 'مِنْ شَرِّ مَا خَلَقَ',
      ayah2Text: 'وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ',
    ),
    _SurahAyahPair(
      surahNumber: 114,
      surahName: 'An-Nas',
      ayah1Num: 1,
      ayah1Text: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
      ayah2Text: 'مَلِكِ النَّاسِ',
    ),
    _SurahAyahPair(
      surahNumber: 114,
      surahName: 'An-Nas',
      ayah1Num: 2,
      ayah1Text: 'مَلِكِ النَّاسِ',
      ayah2Text: 'إِلَٰهِ النَّاسِ',
    ),
    _SurahAyahPair(
      surahNumber: 109,
      surahName: 'Al-Kafirun',
      ayah1Num: 1,
      ayah1Text: 'قُلْ يَا أَيُّهَا الْكَافِرُونَ',
      ayah2Text: 'لَا أَعْبُدُ مَا تَعْبُدُونَ',
    ),
    _SurahAyahPair(
      surahNumber: 110,
      surahName: 'An-Nashr',
      ayah1Num: 1,
      ayah1Text: 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
      ayah2Text: 'وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا',
    ),
    _SurahAyahPair(
      surahNumber: 111,
      surahName: 'Al-Masad',
      ayah1Num: 1,
      ayah1Text: 'تَبَّتْ يَدَا أَبِي لَهَبٍ وَتَبَّ',
      ayah2Text: 'مَا أَغْنَىٰ عَنْهُ مَالُهُ وَمَا كَسَبَ',
    ),
    _SurahAyahPair(
      surahNumber: 78,
      surahName: 'An-Naba\'',
      ayah1Num: 1,
      ayah1Text: 'عَمَّ يَتَسَاءَلُونَ',
      ayah2Text: 'عَنِ النَّبَإِ الْعَظِيمِ',
    ),
    _SurahAyahPair(
      surahNumber: 78,
      surahName: 'An-Naba\'',
      ayah1Num: 6,
      ayah1Text: 'أَلَمْ نَجْعَلِ الْأَرْضَ مِهَادًا',
      ayah2Text: 'وَالْجِبَالَ أَوْتَادًا',
    ),
  ];

  static const List<String> _allJuz30SurahChoices = [
    'Al-Ikhlas',
    'Al-Falaq',
    'An-Nas',
    'Al-Kafirun',
    'An-Nashr',
    'Al-Masad',
    'An-Naba\'',
    'Al-Kautsar',
    'Al-\'Asr',
    'Ad-Duha',
  ];

  static const List<_PuzzleSeed> _puzzleSeeds = [
    _PuzzleSeed(
      surahNumber: 112,
      surahName: 'Al-Ikhlas',
      ayahNumber: 1,
      tokens: ['قُلْ', 'هُوَ', 'اللَّهُ', 'أَحَدٌ'],
    ),
    _PuzzleSeed(
      surahNumber: 112,
      surahName: 'Al-Ikhlas',
      ayahNumber: 3,
      tokens: ['لَمْ', 'يَلِدْ', 'وَلَمْ', 'يُولَدْ'],
    ),
    _PuzzleSeed(
      surahNumber: 113,
      surahName: 'Al-Falaq',
      ayahNumber: 1,
      tokens: ['قُلْ', 'أَعُوذُ', 'بِرَبِّ', 'الْفَلَقِ'],
    ),
    _PuzzleSeed(
      surahNumber: 113,
      surahName: 'Al-Falaq',
      ayahNumber: 2,
      tokens: ['مِنْ', 'شَرِّ', 'مَا', 'خَلَقَ'],
    ),
    _PuzzleSeed(
      surahNumber: 114,
      surahName: 'An-Nas',
      ayahNumber: 1,
      tokens: ['قُلْ', 'أَعُوذُ', 'بِرَبِّ', 'النَّاسِ'],
    ),
    _PuzzleSeed(
      surahNumber: 109,
      surahName: 'Al-Kafirun',
      ayahNumber: 6,
      tokens: ['لَكُمْ', 'دِينُكُمْ', 'وَلِيَ', 'دِينِ'],
    ),
    _PuzzleSeed(
      surahNumber: 110,
      surahName: 'An-Nashr',
      ayahNumber: 1,
      tokens: ['إِذَا', 'جَاءَ', 'نَصْرُ اللَّهِ', 'وَالْفَتْحُ'],
    ),
    _PuzzleSeed(
      surahNumber: 78,
      surahName: 'An-Naba\'',
      ayahNumber: 6,
      tokens: ['أَلَمْ', 'نَجْعَلِ', 'الْأَرْضَ', 'مِهَادًا'],
    ),
  ];

  /// Mengumpulkan seluruh ayat unik dari bundel halaman Juz 30.
  static Map<String, AyahHotspot> _extractUniqueHotspots(
    List<MushafPageData> pages,
  ) {
    final byKey = <String, AyahHotspot>{};
    for (final page in pages) {
      for (final h in page.hotspots) {
        if (h.arabicSnippet.trim().isEmpty) continue;
        byKey.putIfAbsent(h.ayahKey, () => h);
      }
    }
    return byKey;
  }

  /// Memecah teks ayat Arab menjadi 2–6 balok kata/frasa agar nyaman disusun anak SD.
  static List<String> _tokenizeArabicForKids(String arabic) {
    final rawWords = arabic
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (rawWords.length <= 6) {
      return rawWords;
    }

    // Kelompokkan ayat panjang menjadi maksimal 5–6 frasa seimbang
    const targetChunks = 5;
    final chunkSize = (rawWords.length / targetChunks).ceil();
    final grouped = <String>[];
    for (int i = 0; i < rawWords.length; i += chunkSize) {
      final end = math.min(i + chunkSize, rawWords.length);
      grouped.add(rawWords.sublist(i, end).join(' '));
    }
    return grouped;
  }

  static ({
    Set<String> todayKeys,
    Set<int> todaySurahs,
    Set<String> historyKeys,
    Set<int> historySurahs,
  }) _partitionRecords(
    Map<String, MemorizationRecord> records,
    DateTime effectiveNow,
  ) {
    final todayKeys = <String>{};
    final todaySurahs = <int>{};
    final historyKeys = <String>{};
    final historySurahs = <int>{};

    for (final rec in records.values) {
      if (rec.isMemorizedOn(effectiveNow)) {
        todayKeys.add(rec.ayahKey);
        todaySurahs.add(rec.surahNumber);
      } else {
        historyKeys.add(rec.ayahKey);
        historySurahs.add(rec.surahNumber);
      }
    }
    return (
      todayKeys: todayKeys,
      todaySurahs: todaySurahs,
      historyKeys: historyKeys,
      historySurahs: historySurahs,
    );
  }

  static List<_RankedCandidate<T>> _sortByTierRandomly<T>(
    List<_RankedCandidate<T>> candidates,
    math.Random random,
  ) {
    final buckets = <int, List<_RankedCandidate<T>>>{};
    for (final c in candidates) {
      buckets.putIfAbsent(c.tier, () => <_RankedCandidate<T>>[]).add(c);
    }
    final sortedTiers = buckets.keys.toList()..sort();
    final ordered = <_RankedCandidate<T>>[];
    for (final t in sortedTiers) {
      final bucket = buckets[t]!..shuffle(random);
      ordered.addAll(bucket);
    }
    return ordered;
  }

  /// Menyusun soal Sambung Ayat dengan prioritas hafalan hari ini -> riwayat -> Juz 30.
  static List<SambungAyatQuestion> buildSambungAyatRound({
    int count = 5,
    math.Random? rng,
    Map<String, MemorizationRecord> memorizationRecords = const {},
    List<MushafPageData> juz30Pages = const [],
    DateTime? now,
  }) {
    final random = rng ?? math.Random();
    final effectiveNow = now ?? DateTime.now();
    final partitions = _partitionRecords(memorizationRecords, effectiveNow);

    // Gabungkan pasangan ayat berurutan dari Mushaf Juz 30 + daftar kurasi
    final pairByKey = <String, _SurahAyahPair>{};
    final hotspotsByKey = _extractUniqueHotspots(juz30Pages);
    for (final h in hotspotsByKey.values) {
      final nextKey = '${h.surahNumber}:${h.ayahNumber + 1}';
      final nextHotspot = hotspotsByKey[nextKey];
      if (nextHotspot != null) {
        final pair = _SurahAyahPair(
          surahNumber: h.surahNumber,
          surahName: h.surahNameLatin,
          ayah1Num: h.ayahNumber,
          ayah1Text: h.arabicSnippet.trim(),
          ayah2Text: nextHotspot.arabicSnippet.trim(),
        );
        pairByKey[pair.pairId] = pair;
      }
    }
    for (final curated in _ayahPairs) {
      pairByKey.putIfAbsent(curated.pairId, () => curated);
    }

    final allPairs = pairByKey.values.toList();
    final ranked = allPairs.map((pair) {
      if (partitions.todayKeys.contains(pair.key1) ||
          partitions.todayKeys.contains(pair.key2)) {
        return _RankedCandidate(
          item: pair,
          tier: 0,
          badge: MemorizationQuizBadges.today,
        );
      }
      if (partitions.todaySurahs.contains(pair.surahNumber)) {
        return _RankedCandidate(
          item: pair,
          tier: 1,
          badge: MemorizationQuizBadges.today,
        );
      }
      if (partitions.historyKeys.contains(pair.key1) ||
          partitions.historyKeys.contains(pair.key2)) {
        return _RankedCandidate(
          item: pair,
          tier: 2,
          badge: MemorizationQuizBadges.history,
        );
      }
      if (partitions.historySurahs.contains(pair.surahNumber)) {
        return _RankedCandidate(
          item: pair,
          tier: 3,
          badge: MemorizationQuizBadges.history,
        );
      }
      return _RankedCandidate(item: pair, tier: 4, badge: null);
    }).toList();

    final ordered = _sortByTierRandomly(ranked, random);
    final selected = ordered.take(math.min(count, ordered.length)).toList();

    final distractorPool = allPairs.map((p) => p.ayah2Text).toSet().toList();

    return selected.map((entry) {
      final pair = entry.item;
      final distractors = distractorPool
          .where((txt) => txt != pair.ayah2Text && txt != pair.ayah1Text)
          .toList()
        ..shuffle(random);

      final options = <String>[pair.ayah2Text, ...distractors.take(3)]
        ..shuffle(random);

      return SambungAyatQuestion(
        surahNumber: pair.surahNumber,
        surahName: pair.surahName,
        promptAyahNumber: pair.ayah1Num,
        promptArabic: pair.ayah1Text,
        optionsArabic: options,
        correctIndex: options.indexOf(pair.ayah2Text),
        sourceBadge: entry.badge,
      );
    }).toList();
  }

  /// Menyusun soal Tebak Nama Surah dengan prioritas hafalan hari ini -> riwayat -> Juz 30.
  static List<TebakSurahQuestion> buildTebakSurahRound({
    int count = 5,
    math.Random? rng,
    Map<String, MemorizationRecord> memorizationRecords = const {},
    List<MushafPageData> juz30Pages = const [],
    DateTime? now,
  }) {
    final random = rng ?? math.Random();
    final effectiveNow = now ?? DateTime.now();
    final partitions = _partitionRecords(memorizationRecords, effectiveNow);

    final cluesByKey = <String, _AyahClueItem>{};
    final surahNamesSet = <String>{..._allJuz30SurahChoices};

    final hotspotsByKey = _extractUniqueHotspots(juz30Pages);
    for (final h in hotspotsByKey.values) {
      surahNamesSet.add(h.surahNameLatin);
      cluesByKey[h.ayahKey] = _AyahClueItem(
        surahNumber: h.surahNumber,
        surahName: h.surahNameLatin,
        ayahNumber: h.ayahNumber,
        arabicText: h.arabicSnippet.trim(),
      );
    }
    for (final p in _ayahPairs) {
      surahNamesSet.add(p.surahName);
      cluesByKey.putIfAbsent(
        p.key1,
        () => _AyahClueItem(
          surahNumber: p.surahNumber,
          surahName: p.surahName,
          ayahNumber: p.ayah1Num,
          arabicText: p.ayah1Text,
        ),
      );
    }

    final ranked = cluesByKey.values.map((clue) {
      if (partitions.todayKeys.contains(clue.ayahKey)) {
        return _RankedCandidate(
          item: clue,
          tier: 0,
          badge: MemorizationQuizBadges.today,
        );
      }
      if (partitions.todaySurahs.contains(clue.surahNumber)) {
        return _RankedCandidate(
          item: clue,
          tier: 1,
          badge: MemorizationQuizBadges.today,
        );
      }
      if (partitions.historyKeys.contains(clue.ayahKey)) {
        return _RankedCandidate(
          item: clue,
          tier: 2,
          badge: MemorizationQuizBadges.history,
        );
      }
      if (partitions.historySurahs.contains(clue.surahNumber)) {
        return _RankedCandidate(
          item: clue,
          tier: 3,
          badge: MemorizationQuizBadges.history,
        );
      }
      return _RankedCandidate(item: clue, tier: 4, badge: null);
    }).toList();

    final ordered = _sortByTierRandomly(ranked, random);

    // Utamakan satu wakil per surah agar variatif, namun tetap izinkan
    // beberapa ayat hafalan hari ini/riwayat bila jumlah surah unik terbatas.
    final selected = <_RankedCandidate<_AyahClueItem>>[];
    final seenSurahs = <int>{};
    final deferredMemorized = <_RankedCandidate<_AyahClueItem>>[];

    for (final entry in ordered) {
      if (selected.length >= count) break;
      if (!seenSurahs.contains(entry.item.surahNumber)) {
        seenSurahs.add(entry.item.surahNumber);
        selected.add(entry);
      } else if (entry.tier <= 2) {
        deferredMemorized.add(entry);
      }
    }

    // Jika ada ayat spesifik yang dihafal hari ini/riwayat tapi surahnya sama,
    // sisipkan sebelum soal fallback umum apabila slot fallback terpakai.
    if (deferredMemorized.isNotEmpty) {
      final prioritized = <_RankedCandidate<_AyahClueItem>>[
        ...selected.where((e) => e.tier <= 3),
        ...deferredMemorized,
        ...selected.where((e) => e.tier == 4),
      ];
      selected
        ..clear()
        ..addAll(prioritized.take(count));
    }

    final allSurahChoices = surahNamesSet.toList();

    return selected.map((entry) {
      final clue = entry.item;
      final distractors = allSurahChoices
          .where((name) => name != clue.surahName)
          .toList()
        ..shuffle(random);

      final options = <String>[clue.surahName, ...distractors.take(3)]
        ..shuffle(random);

      return TebakSurahQuestion(
        surahNumber: clue.surahNumber,
        ayahNumber: clue.ayahNumber,
        clueArabic: clue.arabicText,
        optionsSurahNames: options,
        correctIndex: options.indexOf(clue.surahName),
        sourceBadge: entry.badge,
      );
    }).toList();
  }

  /// Menyusun soal Susun Puzzle Ayat (balok kata diacak) dengan prioritas hafalan.
  static List<PuzzleAyatQuestion> buildPuzzleAyatRound({
    int count = 5,
    math.Random? rng,
    Map<String, MemorizationRecord> memorizationRecords = const {},
    List<MushafPageData> juz30Pages = const [],
    DateTime? now,
  }) {
    final random = rng ?? math.Random();
    final effectiveNow = now ?? DateTime.now();
    final partitions = _partitionRecords(memorizationRecords, effectiveNow);

    final seedsByKey = <String, _PuzzleSeed>{};
    for (final seed in _puzzleSeeds) {
      seedsByKey[seed.ayahKey] = seed;
    }

    final hotspotsByKey = _extractUniqueHotspots(juz30Pages);
    for (final h in hotspotsByKey.values) {
      final isMemorizedAyah =
          partitions.todayKeys.contains(h.ayahKey) ||
          partitions.historyKeys.contains(h.ayahKey);
      final tokens = _tokenizeArabicForKids(h.arabicSnippet);
      final minTokens = isMemorizedAyah ? 2 : 3;
      if (tokens.length >= minTokens) {
        seedsByKey.putIfAbsent(
          h.ayahKey,
          () => _PuzzleSeed(
            surahNumber: h.surahNumber,
            surahName: h.surahNameLatin,
            ayahNumber: h.ayahNumber,
            tokens: tokens,
          ),
        );
      }
    }

    final ranked = seedsByKey.values.map((seed) {
      if (partitions.todayKeys.contains(seed.ayahKey)) {
        return _RankedCandidate(
          item: seed,
          tier: 0,
          badge: MemorizationQuizBadges.today,
        );
      }
      if (partitions.todaySurahs.contains(seed.surahNumber)) {
        return _RankedCandidate(
          item: seed,
          tier: 1,
          badge: MemorizationQuizBadges.today,
        );
      }
      if (partitions.historyKeys.contains(seed.ayahKey)) {
        return _RankedCandidate(
          item: seed,
          tier: 2,
          badge: MemorizationQuizBadges.history,
        );
      }
      if (partitions.historySurahs.contains(seed.surahNumber)) {
        return _RankedCandidate(
          item: seed,
          tier: 3,
          badge: MemorizationQuizBadges.history,
        );
      }
      return _RankedCandidate(item: seed, tier: 4, badge: null);
    }).toList();

    final ordered = _sortByTierRandomly(ranked, random);
    final selected = ordered.take(math.min(count, ordered.length)).toList();

    return selected.map((entry) {
      final seed = entry.item;
      final indices = List<int>.generate(seed.tokens.length, (i) => i);
      indices.shuffle(random);
      // Pastikan susunan acak tidak kebetulan sama persis dengan urutan asli
      bool isIdentical = true;
      for (int i = 0; i < indices.length; i++) {
        if (indices[i] != i) {
          isIdentical = false;
          break;
        }
      }
      if (isIdentical && indices.length >= 2) {
        final tmp = indices[0];
        indices[0] = indices[1];
        indices[1] = tmp;
      }

      return PuzzleAyatQuestion(
        surahNumber: seed.surahNumber,
        surahName: seed.surahName,
        ayahNumber: seed.ayahNumber,
        orderedTokens: seed.tokens,
        scrambledTokenOrder: indices,
        sourceBadge: entry.badge,
      );
    }).toList();
  }
}
