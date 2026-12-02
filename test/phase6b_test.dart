import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tahfidz_ceria/features/daily_duas/domain/dua_item.dart';
import 'package:tahfidz_ceria/features/gamification/domain/reward_catalog.dart';
import 'package:tahfidz_ceria/features/gamification/providers/gamification_provider.dart';
import 'package:tahfidz_ceria/features/lafal_trainer/data/lafal_practice_catalog.dart';
import 'package:tahfidz_ceria/features/lafal_trainer/domain/lafal_models.dart';
import 'package:tahfidz_ceria/features/lafal_trainer/presentation/screens/lafal_trainer_screen.dart';
import 'package:tahfidz_ceria/features/lafal_trainer/providers/lafal_trainer_provider.dart';
import 'package:tahfidz_ceria/main.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    const compassChannel = MethodChannel('hemanthraj/flutter_compass');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(compassChannel, (call) async => null);
  });

  group('Fase 6B — Upgrade Visual 3D, Grid Kategori 100 Doa & Studio Lafal Ceria', () {
    test(
      '8 Avatar 3D, 8 Kategori Doa 3D, dan 30 Materi Studio Lafal Ceria terkonfigurasi lengkap & unik',
      () {
        // 1. Verifikasi 8 aset 3D Avatar unik
        expect(RewardCatalog.avatars.length, 8);
        final avatarAssets = RewardCatalog.avatars
            .map((a) => a.imageAsset)
            .toSet();
        expect(avatarAssets.length, 8);
        for (final asset in avatarAssets) {
          expect(asset.startsWith('assets/images/avatars/avatar_'), isTrue);
        }

        // 2. Verifikasi 8 aset 3D Kategori Doa unik
        final visualCats = DuaCategory.visualGridCategories;
        expect(visualCats.length, 8);
        final catAssets = visualCats.map((c) => c.category3dAsset).toSet();
        expect(catAssets.length, 8);

        // 3. Verifikasi 30 kartu latihan interaktif Studio Lafal Ceria (12 Huruf + 10 Kata + 8 Ayat)
        expect(LafalPracticeCatalog.cards.length, 30);
        expect(
          LafalPracticeCatalog.byLevel(LafalStageLevel.hurufMakhraj).length,
          12,
        );
        expect(
          LafalPracticeCatalog.byLevel(LafalStageLevel.potonganKata).length,
          10,
        );
        expect(
          LafalPracticeCatalog.byLevel(LafalStageLevel.ayatPendek).length,
          8,
        );
      },
    );

    testWidgets(
      'Halaman 100 Doa menampilkan Grid Kartu Kategori 3D terlebih dahulu sebelum membuka daftar judul doa',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 960);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(const ProviderScope(child: HafidzCeriaApp()));
        await tester.pumpAndSettle();

        // Buka Tab Doa -> Grid Kartu Kategori 3D tampil di awal
        await tester.tap(find.bySemanticsLabel('Tab 100 Doa Harian'));
        await tester.pumpAndSettle();

        expect(find.text('Pilih Kategori Doa'), findsOneWidget);
        expect(find.text('Tidur & Bangun'), findsOneWidget);
        expect(find.text('Makan & Minum'), findsOneWidget);

        // Ketuk kartu kategori 'Tidur & Bangun' -> masuk ke daftar judul doa kategori tersebut
        await tester.tap(find.text('Tidur & Bangun'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Doa Sebelum Tidur'), findsOneWidget);
        expect(find.textContaining('Doa Bangun Tidur'), findsOneWidget);

        // Ketuk chip 'Semua Kategori' -> kembali mulus ke Grid Kategori 3D
        await tester.tap(find.text('Semua Kategori'));
        await tester.pumpAndSettle();
        expect(find.text('Pilih Kategori Doa'), findsOneWidget);
      },
    );

    testWidgets(
      'Studio Lafal Ceria mendukung latihan per Huruf, Kata & Ayat dengan feedback visual real-time & bintang otomatis',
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

        // Buka Studio Lafal Ceria dari kartu 3D di Beranda
        await tester.ensureVisible(find.text('Studio Lafal Ceria'));
        await tester.tap(find.text('Studio Lafal Ceria'));
        await tester.pumpAndSettle();

        expect(find.byType(LafalTrainerScreen), findsOneWidget);
        expect(find.text('0/30 Lulus'), findsOneWidget);

        // 1. Uji feedback saat perlu perbaikan -> indikator makhraj/tajwid tampil & 0 bintang
        final starsBefore = container.read(gamificationProvider).stars;
        await tester.ensureVisible(find.text('Contoh Perlu Perbaikan'));
        await tester.tap(find.text('Contoh Perlu Perbaikan'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Hampir Tepat!'),
          findsOneWidget,
        );
        expect(container.read(gamificationProvider).stars, starsBefore);

        // 2. Uji feedback saat lafal tepat -> animasi apresiasi aktif & +3 Bintang otomatis!
        await tester.ensureVisible(find.text('Contoh Bacaan Tepat'));
        await tester.tap(find.text('Contoh Bacaan Tepat'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('MasyaAllah, Lafalmu Tepat & Fasih!'),
          findsOneWidget,
        );
        expect(find.text('1/30 Lulus'), findsOneWidget);
        expect(container.read(lafalTrainerProvider).celebrationCount, 1);
        expect(container.read(gamificationProvider).stars, starsBefore + 3);

        // 3. Pindah ke Jenjang 2 (Kata) & Jenjang 3 (Ayat)
        await tester.tap(find.text('Kata'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Dengung Mim Tasydid'), findsOneWidget);

        await tester.tap(find.text('Ayat'));
        await tester.pumpAndSettle();
        expect(find.text('Surah Al-Ikhlas • Ayat 1'), findsOneWidget);
      },
    );
  });
}
