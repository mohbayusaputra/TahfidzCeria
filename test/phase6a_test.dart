import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tahfidz_ceria/features/gamification/providers/gamification_provider.dart';
import 'package:tahfidz_ceria/features/home/presentation/widgets/star_counter_pill.dart';
import 'package:tahfidz_ceria/features/mushaf/presentation/screens/mushaf_screen.dart';
import 'package:tahfidz_ceria/features/parent_mode/presentation/screens/parent_mode_screen.dart';
import 'package:tahfidz_ceria/features/parent_mode/providers/parent_settings_provider.dart';
import 'package:tahfidz_ceria/main.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    const compassChannel = MethodChannel('hemanthraj/flutter_compass');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(compassChannel, (call) async => null);
  });

  group('Fase 6A — Mulai Hafalan ke Mushaf, Otomatisasi Bintang, Mode Orang Tua & Dashboard', () {
    test(
      'Bintang hanya bertambah otomatis dari aktivitas belajar unik (anti-farming) & memberi bonus Target Harian (+15 ⭐)',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(gamificationProvider.notifier);
        final initialStars = container.read(gamificationProvider).stars;
        expect(initialStars, 125);

        // 1. Aktivitas 1: Hafal ayat pertama (112:1) -> +5 Bintang (125 -> 130)
        final firstAyahRewarded = notifier.rewardFirstTimeMemorizedAyah(
          '112:1',
        );
        expect(firstAyahRewarded, isTrue);
        expect(container.read(gamificationProvider).stars, 130);
        expect(
          container.read(gamificationProvider).todayCompletedActivities,
          1,
        );

        // Percobaan toggle ulang ayat yang sama (112:1) -> ditolak (0 Bintang tambahan!)
        final duplicateAyah = notifier.rewardFirstTimeMemorizedAyah('112:1');
        expect(duplicateAyah, isFalse);
        expect(container.read(gamificationProvider).stars, 130);
        expect(
          container.read(gamificationProvider).todayCompletedActivities,
          1,
        );

        // 2. Aktivitas 2: Hafal doa harian baru (dua_01) -> +5 Bintang (130 -> 135)
        final firstDuaRewarded = notifier.rewardFirstTimeMemorizedDua('dua_01');
        expect(firstDuaRewarded, isTrue);
        expect(container.read(gamificationProvider).stars, 135);
        expect(
          container.read(gamificationProvider).todayCompletedActivities,
          2,
        );

        // 3. Aktivitas 3 (mencapai Target Harian 3/3!): Hafal ayat kedua (112:2)
        // Mendapat +5 Bintang ayat + 15 Bintang Bonus Target Harian otomatis = +20 (135 -> 155)!
        notifier.rewardFirstTimeMemorizedAyah('112:2');
        final afterTarget = container.read(gamificationProvider);
        expect(afterTarget.todayCompletedActivities, 3);
        expect(afterTarget.isDailyTargetReached, isTrue);
        expect(afterTarget.dailyTargetBonusClaimedToday, isTrue);
        expect(afterTarget.stars, 155);
      },
    );

    testWidgets(
      'Beranda bebas duplikasi menu & klik manual bintang, serta tombol Mulai Hafalan Yuk langsung membuka Mushaf',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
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

        // Pastikan tidak ada tombol klaim bintang manual & tidak ada kartu duplikat menu lama
        expect(find.textContaining('Klaim Semangat'), findsNothing);
        expect(find.textContaining('Tambah Bintang'), findsNothing);
        expect(find.text('Mini-Game Seru'), findsNothing);
        expect(find.text('Koleksi Hadiah'), findsNothing);

        // Dashboard Progres menampilkan Target Harian & Rekomendasi Harian
        expect(find.text('Target Hafalan Hari Ini'), findsOneWidget);
        expect(find.text('Rekomendasi Hari Ini Untukmu'), findsOneWidget);

        // Ketuk indikator StarCounterPill berkali-kali -> Bintang TIDAK boleh bertambah manual!
        await tester.tap(find.byType(StarCounterPill));
        await tester.pumpAndSettle();
        expect(container.read(gamificationProvider).stars, 125);

        // Ketuk 'Mulai Hafalan Yuk!' -> langsung membuka MushafScreen (bukan Mode Sima'i placeholder!)
        await tester.tap(find.text('Mulai Hafalan Yuk!'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(MushafScreen), findsOneWidget);
        expect(find.textContaining('Mode Dengarkan'), findsNothing);
      },
    );

    testWidgets(
      'Mode Orang Tua terlindungi Gerbang Matematika dan menampilkan progres hafalan, riwayat kuis & pengatur target',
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

        // Buka Mode Orang Tua lewat ikon gembok di pojok kanan atas Beranda
        await tester.tap(find.bySemanticsLabel('Mode Orang Tua'));
        await tester.pumpAndSettle();

        expect(find.byType(ParentModeScreen), findsOneWidget);
        expect(find.text('Gerbang Khusus Ayah & Bunda'), findsOneWidget);

        // 1. Jawaban salah ditolak oleh gerbang pengaman
        await tester.enterText(
          find.byKey(const ValueKey('parent_gate_input')),
          '999',
        );
        await tester.tap(find.text('Buka Mode Orang Tua'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Jawaban belum tepat'), findsOneWidget);

        // 2. Masukkan jawaban soal matematika yang benar -> Dasbor Orang Tua terbuka!
        final rightAnswer = container
            .read(parentModeProvider)
            .mathChallenge
            .expectedAnswer;
        await tester.enterText(
          find.byKey(const ValueKey('parent_gate_input')),
          '$rightAnswer',
        );
        await tester.tap(find.text('Buka Mode Orang Tua'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Laporan Hafalan'), findsOneWidget);
        expect(find.text('Target Aktivitas Harian Anak'), findsOneWidget);
        expect(find.text('Riwayat & Rekor Kuis Mini-Games'), findsOneWidget);
        expect(find.text('Jadwal Pengingat Murajaah'), findsOneWidget);

        // 3. Ubah Target Harian Anak ke 5 Aktivitas / Hari & pastikan tersinkron ke Beranda!
        await tester.tap(find.text('5 Aktivitas / Hari'));
        await tester.pumpAndSettle();
        expect(
          container.read(gamificationProvider).dailyTargetActivities,
          5,
        );

        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();
        expect(find.text('0/5'), findsOneWidget);
      },
    );
  });
}
