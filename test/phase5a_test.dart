import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tahfidz_ceria/core/utils/arabic_tajwid_analyzer.dart';
import 'package:tahfidz_ceria/features/games/data/juz30_quiz_generator.dart';
import 'package:tahfidz_ceria/features/games/domain/quiz_models.dart';
import 'package:tahfidz_ceria/features/mushaf/data/repositories/memorization_history_service.dart';
import 'package:tahfidz_ceria/features/mushaf/data/repositories/mushaf_repository.dart';
import 'package:tahfidz_ceria/features/ustadz_ngaji/presentation/screens/ustadz_ngaji_screen.dart';
import 'package:tahfidz_ceria/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Fase 5A — Integrasi Ngaji Mushaf, Doa Master-Detail, Mini-Games Hafalan & Tajwid Warna', () {
    test(
      'ArabicTajwidAnalyzer menganalisis hukum tajwid & makhraj secara dinamis untuk ayat mana saja',
      () {
        // Surah Al-Infitar Ayat 1 (di luar 6 contoh statis awal): إِذَا السَّمَاءُ انْفَطَرَتْ
        const sampleArabic = 'إِذَا السَّمَاءُ انْفَطَرَتْ';
        final spans = ArabicTajwidAnalyzer.buildColoredTajwidSpans(
          arabicText: sampleArabic,
          baseStyle: const TextStyle(fontFamily: 'Amiri', fontSize: 28),
          isDarkTheme: false,
        );
        expect(spans, isNotEmpty);

        // Pastikan gabungan seluruh span sama persis dengan teks Arab asli (ligatur utuh)
        final reconstructed = spans
            .whereType<TextSpan>()
            .map((s) => s.text ?? '')
            .join();
        expect(reconstructed, sampleArabic);

        final lesson = ArabicTajwidAnalyzer.buildLessonForAyah(
          surahNumber: 82,
          surahName: 'Al-Infitar',
          ayahNumber: 1,
          arabicText: sampleArabic,
        );
        expect(lesson.surahNumber, 82);
        expect(lesson.words.length, 3);
        expect(lesson.makhrajGuides, isNotEmpty);
      },
    );

    test(
      'Juz30QuizGenerator memprioritaskan hafalan hari ini di urutan pertama sebelum riwayat & soal umum',
      () async {
        final repo = MushafRepository();
        await repo.ensureInitialized();
        final pages = repo.getBundledJuz30PagesSync();

        final today = DateTime(2026, 11, 30, 19, 0);
        final records = <String, MemorizationRecord>{
          // Hafalan baru hari ini: An-Naba' ayat 6
          '78:6': const MemorizationRecord(
            ayahKey: '78:6',
            surahNumber: 78,
            surahNameLatin: "An-Naba'",
            ayahNumber: 6,
            memorizedDateIso: '2026-11-30',
          ),
          // Riwayat hafalan kemarin: Al-Falaq ayat 1
          '113:1': const MemorizationRecord(
            ayahKey: '113:1',
            surahNumber: 113,
            surahNameLatin: 'Al-Falaq',
            ayahNumber: 1,
            memorizedDateIso: '2026-11-28',
          ),
        };

        final rng = math.Random(42);
        final sambung = Juz30QuizGenerator.buildSambungAyatRound(
          rng: rng,
          memorizationRecords: records,
          juz30Pages: pages,
          now: today,
        );
        final tebak = Juz30QuizGenerator.buildTebakSurahRound(
          rng: rng,
          memorizationRecords: records,
          juz30Pages: pages,
          now: today,
        );
        final puzzle = Juz30QuizGenerator.buildPuzzleAyatRound(
          rng: rng,
          memorizationRecords: records,
          juz30Pages: pages,
          now: today,
        );

        // Soal pertama wajib berasal dari hafalan hari ini (An-Naba' : 6)
        expect(sambung.first.surahNumber, 78);
        expect(sambung.first.sourceBadge, MemorizationQuizBadges.today);

        expect(tebak.first.surahNumber, 78);
        expect(tebak.first.ayahNumber, 6);
        expect(tebak.first.sourceBadge, MemorizationQuizBadges.today);

        expect(puzzle.first.surahNumber, 78);
        expect(puzzle.first.ayahNumber, 6);
        expect(puzzle.first.sourceBadge, MemorizationQuizBadges.today);

        // Riwayat hafalan kemarin (Al-Falaq) juga wajib masuk ke dalam ronde 5 soal
        expect(
          tebak.any(
            (q) =>
                q.surahNumber == 113 &&
                q.sourceBadge == MemorizationQuizBadges.history,
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'Tombol Ngaji di Mushaf langsung membuka Ustadz & Open Mic sesuai ayat yang dipilih di Mushaf',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(child: HafidzCeriaApp()),
        );
        await tester.pumpAndSettle();

        // Buka Mushaf (Halaman 604) lewat tombol utama Beranda
        await tester.ensureVisible(find.text('Mulai Hafalan Yuk!'));
        await tester.tap(find.text('Mulai Hafalan Yuk!'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        // Pilih An-Nas Ayat 2 pada halaman 604
        await tester.tap(find.bySemanticsLabel('An-Nas Ayat 2'));
        await tester.pumpAndSettle();
        expect(find.text('An-Nas : Ayat 2'), findsOneWidget);

        // Ketuk tombol "Ngaji" pada dock bawah Mushaf
        await tester.tap(find.bySemanticsLabel('Ngaji'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pumpAndSettle();

        // Pastikan UstadzNgajiScreen terbuka tepat pada An-Nas • Ayat 2 dari Mushaf Hal. 604!
        expect(find.byType(UstadzNgajiScreen), findsOneWidget);
        expect(find.text('An-Nas • Ayat 2'), findsWidgets);
        expect(find.textContaining('Dari Mushaf Hal. 604'), findsOneWidget);
      },
    );
  });
}
