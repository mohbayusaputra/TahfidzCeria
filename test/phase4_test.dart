import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tahfidz_ceria/features/daily_duas/data/daily_duas_catalog.dart';
import 'package:tahfidz_ceria/features/daily_duas/presentation/screens/daily_duas_screen.dart';
import 'package:tahfidz_ceria/features/daily_duas/presentation/screens/dua_detail_screen.dart';
import 'package:tahfidz_ceria/features/qibla/domain/qibla_math.dart';
import 'package:tahfidz_ceria/features/qibla/presentation/screens/qibla_compass_screen.dart';
import 'package:tahfidz_ceria/features/ustadz_ngaji/data/tajwid_lessons_catalog.dart';
import 'package:tahfidz_ceria/features/ustadz_ngaji/domain/recitation_evaluation.dart';
import 'package:tahfidz_ceria/features/ustadz_ngaji/presentation/screens/ustadz_ngaji_screen.dart';
import 'package:tahfidz_ceria/features/ustadz_ngaji/services/recitation_evaluator.dart';
import 'package:tahfidz_ceria/main.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    const compassChannel = MethodChannel('hemanthraj/flutter_compass');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(compassChannel, (call) async => null);
  });

  group('Fase 4 — Doa Harian Anak, Kompas Kiblat, & Mode Ustadz/Ngaji', () {
    test('Katalog 100 Doa Harian Anak lengkap dengan Arab, Latin, Arti & Sumber', () {
      expect(DailyDuasCatalog.items.length, 100);
      for (final dua in DailyDuasCatalog.items) {
        expect(dua.arabicText.isNotEmpty, isTrue);
        expect(dua.latinText.isNotEmpty, isTrue);
        expect(dua.meaningId.isNotEmpty, isTrue);
        expect(dua.sourceNote.isNotEmpty, isTrue);
      }
      // 12 doa utama pertama wajib tetap memiliki MP3 rekaman suara khusus
      for (int i = 0; i < 12; i++) {
        expect(
          DailyDuasCatalog.items[i].audioAsset.startsWith('assets/audio/duas/'),
          isTrue,
        );
      }
    });

    test(
      'Rumus geodesik QiblaMath menghitung sudut Kiblat Indonesia (~291°-295°) & jarak km secara akurat',
      () {
        // Jakarta (-6.2088, 106.8456) -> arah Kiblat sekitar 295.15° Barat-Barat Laut
        final jakartaBearing = QiblaMath.calculateQiblaBearing(
          latitude: -6.2088,
          longitude: 106.8456,
        );
        final jakartaDist = QiblaMath.calculateDistanceToKaabaKm(
          latitude: -6.2088,
          longitude: 106.8456,
        );

        expect(jakartaBearing, inInclusiveRange(294.0, 296.0));
        expect(jakartaDist, inInclusiveRange(7800.0, 8100.0));

        // Pekanbaru (0.5071, 101.4478) -> arah Kiblat sekitar 293.8°
        final pekanbaruBearing = QiblaMath.calculateQiblaBearing(
          latitude: 0.5071,
          longitude: 101.4478,
        );
        expect(pekanbaruBearing, inInclusiveRange(292.5, 295.0));

        // Uji smoothing lintas batas Utara 359° -> 2° (harus maju melewati 0°, bukan mundur)
        final smoothed = QiblaMath.smoothAngle(
          previous: 359.0,
          next: 3.0,
          alpha: 0.5,
        );
        expect(smoothed, closeTo(1.0, 0.01));
      },
    );

    test(
      'LocalRecitationEvaluator menandai koreksi Makhraj & Tajwid dengan tepat',
      () {
        const evaluator = LocalRecitationEvaluator();
        final lesson = TajwidLessonsCatalog.lessons.first; // Al-Ikhlas : 1

        // 1. Bacaan lengkap & durasi pas -> skor Mumtaz (100) tanpa kesalahan
        final perfect = evaluator.evaluateFromTranscript(
          lesson: lesson,
          transcript: lesson.fullArabic,
          recordedDurationMs: lesson.expectedDurationMs,
          sourceLabel: 'Test',
        );
        expect(perfect.score, 100);
        expect(perfect.mistakes, isEmpty);

        // 2. Kata terakhir ("أَحَدٌ") terlewat -> terdeteksi sebagai koreksi Makhraj
        final partial = evaluator.evaluateFromTranscript(
          lesson: lesson,
          transcript: 'قُلْ هُوَ اللَّهُ',
          recordedDurationMs: 1800,
          sourceLabel: 'Test',
        );
        expect(partial.score, lessThan(100));
        expect(partial.mistakes, isNotEmpty);
        expect(
          partial.mistakes.last.category,
          WordIssueCategory.makhrajIssue,
        );
      },
    );

    testWidgets(
      'Navigasi & interaksi Doa Harian, Kompas Kiblat, serta Mode Ustadz & Ngaji berjalan tanpa error',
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

        // 1. Buka Doa Harian Anak lewat Bottom Navigation Bar (Grid Kategori 3D muncul lebih dulu)
        await tester.tap(find.bySemanticsLabel('Tab 100 Doa Harian'));
        await tester.pumpAndSettle();

        expect(find.byType(DailyDuasScreen), findsOneWidget);
        expect(find.text('Pilih Kategori Doa'), findsOneWidget);

        // Pilih kartu kategori 3D 'Belajar & Hati' untuk melihat daftar judul doanya
        await tester.tap(find.text('Belajar & Hati'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Doa Kelapangan Hati Sebelum Belajar'),
          findsOneWidget,
        );

        // Ketuk kartu judul doa untuk membuka halaman detail
        await tester.tap(
          find.textContaining('Doa Kelapangan Hati Sebelum Belajar'),
        );
        await tester.pumpAndSettle();
        expect(find.byType(DuaDetailScreen), findsOneWidget);

        await tester.ensureVisible(find.text('Tandai Hafal (+5 ⭐)'));
        await tester.tap(find.text('Tandai Hafal (+5 ⭐)'));
        await tester.pumpAndSettle();
        expect(find.text('Sudah Hafal ✓'), findsOneWidget);

        // Kembali ke daftar doa
        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();
        expect(find.byType(DailyDuasScreen), findsOneWidget);

        // 2. Buka Kompas Kiblat lewat Bottom Navigation Bar
        await tester.tap(find.bySemanticsLabel('Tab Kiblat dan Profil Anak'));
        await tester.pumpAndSettle();

        expect(find.byType(QiblaCompassScreen), findsOneWidget);
        expect(find.text('Kompas Arah Kiblat'), findsOneWidget);
        expect(find.textContaining('Sudut Kiblat:'), findsOneWidget);

        // Kembali ke Beranda lewat Bottom Navigation Bar
        await tester.tap(find.bySemanticsLabel('Tab Beranda'));
        await tester.pumpAndSettle();

        // 3. Buka Mode Ustadz & Ngaji dari tombol pendamping di Beranda
        await tester.ensureVisible(find.text('Ustadz & Mic'));
        await tester.tap(find.text('Ustadz & Mic'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(UstadzNgajiScreen), findsOneWidget);
        expect(find.text('Panduan Makhrajul Huruf Utama'), findsOneWidget);

        // Pindah ke Tab 2: Mode Ngaji (Mic) & jalankan Contoh Uji Koreksi
        await tester.tap(find.text('Mode Ngaji (Mic)'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Contoh Uji Koreksi'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Bagian yang Perlu Diperbaiki'), findsOneWidget);
        expect(find.text('Koreksi Makhraj'), findsWidgets);
      },
    );
  });
}
