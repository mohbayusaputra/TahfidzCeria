import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tahfidz_ceria/core/widgets/ceria_bottom_nav_bar.dart';
import 'package:tahfidz_ceria/core/widgets/kiblat_profile_hub_screen.dart';
import 'package:tahfidz_ceria/features/daily_duas/data/daily_duas_catalog.dart';
import 'package:tahfidz_ceria/features/daily_duas/domain/dua_item.dart';
import 'package:tahfidz_ceria/features/games/domain/quiz_models.dart';
import 'package:tahfidz_ceria/features/games/presentation/screens/sambung_ayat_screen.dart';
import 'package:tahfidz_ceria/features/games/providers/daily_challenge_provider.dart';
import 'package:tahfidz_ceria/features/gamification/providers/gamification_provider.dart';
import 'package:tahfidz_ceria/features/home/providers/home_profile_provider.dart';
import 'package:tahfidz_ceria/main.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    const compassChannel = MethodChannel('hemanthraj/flutter_compass');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(compassChannel, (call) async => null);
  });

  group('Fase 5B — Makeover UI/UX, Bottom Nav, 100 Doa, Branding & Tantangan Harian', () {
    test(
      '100 Doa Harian Anak terkelompok lengkap ke seluruh 8 kategori dengan nomor urut 1..100 unik',
      () {
        expect(DailyDuasCatalog.items.length, 100);
        final numbers = DailyDuasCatalog.items.map((d) => d.number).toList();
        expect(numbers, List<int>.generate(100, (i) => i + 1));

        final uniqueIds = DailyDuasCatalog.items.map((d) => d.id).toSet();
        expect(uniqueIds.length, 100);

        for (final category in DuaCategory.values) {
          if (category == DuaCategory.all) continue;
          final countInCat = DailyDuasCatalog.items
              .where((d) => d.category == category)
              .length;
          expect(
            countInCat,
            greaterThanOrEqualTo(8),
            reason: 'Kategori ${category.label} wajib memiliki daftar doa memadai',
          );
        }
      },
    );

    test(
      'DailyChallengeNotifier otomatis me-reset status Tantangan Harian setiap berganti hari kalender',
      () {
        const doneYesterday = DailyChallengeState(
          activeDateIso: '2026-11-30',
          lastCompletedDateIso: '2026-11-30',
          todayScorePercent: 100,
          totalDailyChallengesCompleted: 3,
        );
        expect(doneYesterday.isCompletedToday, isTrue);

        // Saat masih di hari yang sama (malam 30 Nov) -> tetap tuntas
        final sameDay = DailyChallengeNotifier.evaluateDailyRollover(
          doneYesterday,
          DateTime(2026, 11, 30, 22, 30),
        );
        expect(sameDay.isCompletedToday, isTrue);
        expect(sameDay.todayScorePercent, 100);

        // Begitu masuk hari esok (1 Des pagi) -> otomatis reset siap dimainkan lagi!
        final nextMorning = DailyChallengeNotifier.evaluateDailyRollover(
          doneYesterday,
          DateTime(2026, 12, 1, 5, 30),
        );
        expect(nextMorning.activeDateIso, '2026-12-01');
        expect(nextMorning.isCompletedToday, isFalse);
        expect(nextMorning.todayScorePercent, 0);
        expect(nextMorning.totalDailyChallengesCompleted, 3);
      },
    );

    testWidgets(
      'Beranda bebas overflow pada layar sempit (360dp) & skala huruf besar (1.28x) serta menampilkan Sahabat Tahfidz + Splash',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        tester.platformDispatcher.textScaleFactorTestValue = 1.28;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        container.read(homeProfileProvider.notifier).updateProfile(
              nickname: 'Muhammad Al-Fatih',
              avatarEmojiIndex: 0,
            );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const HafidzCeriaApp(enableBrandSplash: true),
          ),
        );

        // Splash Screen tampil di awal peluncuran
        expect(find.text('TahfidzCeria'), findsOneWidget);

        // Tunggu transisi splash selesai (~1.8 detik)
        await tester.pump(const Duration(milliseconds: 1600));
        await tester.pumpAndSettle();

        expect(find.text('Muhammad Al-Fatih!'), findsOneWidget);
        expect(find.text('Sahabat Tahfidz'), findsOneWidget);
        expect(find.text('Bintang'), findsOneWidget);
        expect(find.text('Mulai Hafalan Yuk!'), findsOneWidget);
        expect(find.text('Target Hafalan Hari Ini'), findsOneWidget);
        expect(find.byType(CeriaBottomNavBar), findsOneWidget);
      },
    );

    testWidgets(
      'Navigasi 5 Tab Bottom Nav, Ceklis Cepat 100 Doa, dan Klaim Bonus Tantangan Harian (+25 Bintang) berfungsi mulus',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const HafidzCeriaApp(),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Pindah ke Tab 3: 100 Doa Harian lewat Bottom Navigation Bar
        await tester.tap(find.bySemanticsLabel('Tab 100 Doa Harian'));
        await tester.pumpAndSettle();
        expect(find.text('100 Doa Harian Anak'), findsOneWidget);
        expect(find.text('0/100 (0%)'), findsOneWidget);

        // Cari doa hujan & klik tombol ceklis cepat di kartu daftar
        await tester.enterText(find.byType(TextField), 'hujan');
        await tester.pumpAndSettle();
        expect(find.textContaining('Doa Ketika Turun Hujan'), findsOneWidget);

        await tester.tap(
          find.bySemanticsLabel('Ceklis hafal Doa Ketika Turun Hujan'),
        );
        await tester.pumpAndSettle();
        expect(find.text('1/100 (1%)'), findsOneWidget);

        // 2. Pindah ke Tab 4: Mini-Games & verifikasi adanya Tantangan Harian + Latihan Bebas
        await tester.tap(
          find.bySemanticsLabel('Tab Mini-Games dan Tantangan Harian'),
        );
        await tester.pumpAndSettle();
        expect(
          find.text('Mulai Tantangan Harian (+25 ⭐)'),
          findsOneWidget,
        );
        expect(find.text('Latihan Bebas Tanpa Batas'), findsOneWidget);

        // 3. Pindah ke Tab 5: Kiblat & Profil Anak
        await tester.tap(find.bySemanticsLabel('Tab Kiblat dan Profil Anak'));
        await tester.pumpAndSettle();
        expect(find.byType(KiblatProfileHubScreen), findsOneWidget);
        expect(find.text('Kompas Arah Kiblat'), findsOneWidget);

        await tester.tap(find.text('Profil & Hadiah'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Koleksi Avatar Ceria'), findsOneWidget);

        // 4. Uji penyelesaian Tantangan Harian memberikan Bonus +25 Bintang & menandai selesai hari ini
        final starsBefore = container.read(gamificationProvider).stars;
        const dailyQ = SambungAyatQuestion(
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
              home: SambungAyatScreen(
                customQuestions: [dailyQ],
                isDailyChallenge: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('اللَّهُ الصَّمَدُ'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Lihat Hadiah Bintang!'));
        await tester.pumpAndSettle();

        expect(
          find.text('Misi Tantangan Harian Tuntas! 🔥 Streak Aman!'),
          findsOneWidget,
        );
        expect(container.read(dailyChallengeProvider).isCompletedToday, isTrue);
        // 5 bintang kuis dasar + 25 bintang bonus tantangan harian = +30 bintang!
        expect(
          container.read(gamificationProvider).stars,
          starsBefore + 30,
        );
      },
    );
  });
}
