import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tahfidz_ceria/features/games/data/juz30_quiz_generator.dart';
import 'package:tahfidz_ceria/features/games/domain/quiz_models.dart';
import 'package:tahfidz_ceria/features/games/presentation/screens/puzzle_ayat_screen.dart';
import 'package:tahfidz_ceria/features/games/presentation/screens/sambung_ayat_screen.dart';
import 'package:tahfidz_ceria/features/games/presentation/screens/tebak_surah_screen.dart';
import 'package:tahfidz_ceria/features/gamification/domain/gamification_state.dart';
import 'package:tahfidz_ceria/features/gamification/providers/gamification_provider.dart';
import 'package:tahfidz_ceria/main.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    const compassChannel = MethodChannel('hemanthraj/flutter_compass');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(compassChannel, (call) async => null);
  });

  group('Fase 3 — Gamifikasi Offline, 3 Mini-Games Juz 30 & Pengingat Ceria', () {
    test(
      'Evaluasi Daily Streak & Streak Freeze menyelamatkan streak saat terlewat 1 hari',
      () {
        const base = GamificationState(
          streakDays: 5,
          stars: 150,
          coins: 50,
          streakFreezeCount: 1,
          completedToday: true,
          unlockedAvatarIds: {'avatar_0', 'avatar_1'},
          earnedBadgeIds: {'streak_3'},
          totalSessionsCompleted: 5,
          bestSambungAyatScore: 80,
          bestTebakSurahScore: 0,
          bestPuzzleAyatScore: 0,
          lastCompletedDateIso: '2026-11-27',
        );

        // 1. Keesokan hari (28 Nov): streak 5 terjaga, siap lanjut hari ini
        final nextDay = GamificationNotifier.evaluateDailyRollover(
          base,
          DateTime(2026, 11, 28, 8),
        );
        expect(nextDay.streakDays, 5);
        expect(nextDay.completedToday, isFalse);
        expect(nextDay.streakFreezeCount, 1);

        // 2. Terlewat 1 hari penuh (29 Nov): Freeze otomatis terpakai 1, streak 5 selamat!
        final savedByFreeze = GamificationNotifier.evaluateDailyRollover(
          base,
          DateTime(2026, 11, 29, 8),
        );
        expect(savedByFreeze.streakDays, 5);
        expect(savedByFreeze.streakFreezeCount, 0);
        expect(savedByFreeze.usedFreezeToday, isTrue);

        // 3. Serialisasi JSON offline utuh
        final restored = GamificationState.fromJson(savedByFreeze.toJson());
        expect(restored.streakDays, 5);
        expect(restored.stars, 150);
        expect(restored.bestSambungAyatScore, 80);
      },
    );

    test('Generator 3 Mini-Games Juz 30 menghasilkan soal offline yang valid', () {
      final rng = math.Random(7);
      final sambung = Juz30QuizGenerator.buildSambungAyatRound(rng: rng);
      final tebak = Juz30QuizGenerator.buildTebakSurahRound(rng: rng);
      final puzzle = Juz30QuizGenerator.buildPuzzleAyatRound(rng: rng);

      expect(sambung.length, 5);
      expect(tebak.length, 5);
      expect(puzzle.length, 5);

      for (final q in sambung) {
        expect(q.optionsArabic.length, 4);
        expect(q.correctIndex, inInclusiveRange(0, 3));
      }
      for (final p in puzzle) {
        expect(p.scrambledTokenOrder.length, p.orderedTokens.length);
      }
    });

    testWidgets(
      'Toko Avatar, Pembelian Pelindung Streak & Pengingat Murajaah Ceria berjalan tanpa istilah Woi',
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

        // Pastikan istilah lama 'Woi' sudah tidak ada di Beranda
        expect(find.textContaining('Woi'), findsNothing);
        expect(find.text('Pengingat Murajaah Ceria'), findsOneWidget);

        // Masuk ke tab Kiblat/Profil lewat Bottom Navbar -> sub-tab Profil & Hadiah
        await tester.tap(find.bySemanticsLabel('Tab Kiblat dan Profil Anak'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Profil & Hadiah'));
        await tester.pumpAndSettle();

        expect(find.text('Pelindung Streak (1/3)'), findsOneWidget);

        // Beli +1 Pelindung Streak (30 Bintang: 125 -> 95)
        await tester.tap(find.widgetWithText(ElevatedButton, '30 ⭐'));
        await tester.pumpAndSettle();
        expect(find.text('Pelindung Streak (2/3)'), findsOneWidget);
        expect(find.text('95 Bintang'), findsOneWidget);

        // Buka Avatar Sahabat Taman (30 Bintang: 95 -> 65)
        await tester.ensureVisible(find.text('Buka 30 ⭐'));
        await tester.tap(find.text('Buka 30 ⭐'));
        await tester.pumpAndSettle();
        expect(find.text('65 Bintang'), findsOneWidget);

        // Kembali ke Beranda lewat Bottom Navbar (tunggu SnackBar selesai agar tidak menghalangi tap)
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await tester.tap(find.bySemanticsLabel('Tab Beranda'));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Pengingat Murajaah Ceria'));
        await tester.tap(find.text('Pengingat Murajaah Ceria'));
        await tester.pumpAndSettle();

        expect(find.text('Sapaan Harian Sahabat Hafidz'), findsOneWidget);
        expect(find.text('05:30'), findsOneWidget);
        expect(find.text('18:30'), findsOneWidget);
        expect(find.textContaining('Woi'), findsNothing);

        // Uji tombol Tes Kirim Notifikasi Sekarang
        await tester.tap(find.text('Tes Kirim Notifikasi Sekarang'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Ke-3 Mini-Games (Sambung Ayat, Tebak Surah, Puzzle Ayat) dapat dimainkan sampai menang & membuka lencana',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        // 1. Uji Sambung Ayat (1 soal deterministik)
        const sambungQ = SambungAyatQuestion(
          surahNumber: 112,
          surahName: 'Al-Ikhlas',
          promptAyahNumber: 1,
          promptArabic: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
          optionsArabic: [
            'مَلِكِ النَّاسِ',
            'اللَّهُ الصَّمَدُ',
            'مِنْ شَرِّ مَا خَلَقَ',
            'وَالْجِبَالَ أَوْتَادًا',
          ],
          correctIndex: 1,
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: SambungAyatScreen(customQuestions: [sambungQ]),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('اللَّهُ الصَّمَدُ'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lihat Hadiah Bintang!'));
        await tester.pumpAndSettle();
        expect(find.text('MasyaAllah, Sempurna!'), findsOneWidget);

        // Lencana Bintang Kuis Ceria otomatis terbuka!
        expect(
          container.read(gamificationProvider).earnedBadgeIds,
          contains('perfect_quiz'),
        );

        // 2. Uji Tebak Nama Surah (1 soal deterministik)
        const tebakQ = TebakSurahQuestion(
          surahNumber: 114,
          ayahNumber: 1,
          clueArabic: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
          optionsSurahNames: ['Al-Ikhlas', 'Al-Falaq', 'An-Nas', 'An-Nashr'],
          correctIndex: 2,
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: TebakSurahScreen(customQuestions: [tebakQ]),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Surah An-Nas'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lihat Hadiah Bintang!'));
        await tester.pumpAndSettle();
        expect(find.text('MasyaAllah, Sempurna!'), findsOneWidget);

        // 3. Uji Susun Puzzle Ayat RTL (1 soal deterministik)
        const puzzleQ = PuzzleAyatQuestion(
          surahNumber: 112,
          surahName: 'Al-Ikhlas',
          ayahNumber: 1,
          orderedTokens: ['قُلْ', 'هُوَ', 'اللَّهُ', 'أَحَدٌ'],
          scrambledTokenOrder: [2, 0, 3, 1],
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              home: PuzzleAyatScreen(customQuestions: [puzzleQ]),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Ketuk balok sesuai urutan bacaan yang benar dari kanan ke kiri
        await tester.tap(find.bySemanticsLabel('Balok kata قُلْ'));
        await tester.pump();
        await tester.tap(find.bySemanticsLabel('Balok kata هُوَ'));
        await tester.pump();
        await tester.tap(find.bySemanticsLabel('Balok kata اللَّهُ'));
        await tester.pump();
        await tester.tap(find.bySemanticsLabel('Balok kata أَحَدٌ'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Lihat Hadiah Bintang!'));
        await tester.pumpAndSettle();
        expect(find.text('MasyaAllah, Sempurna!'), findsOneWidget);
      },
    );
  });
}
