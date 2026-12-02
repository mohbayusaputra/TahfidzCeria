import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tahfidz_ceria/features/mushaf/data/models/mushaf_page_model.dart';
import 'package:tahfidz_ceria/features/mushaf/data/repositories/mushaf_repository.dart';
import 'package:tahfidz_ceria/features/mushaf/presentation/widgets/mushaf_page_canvas.dart';
import 'package:tahfidz_ceria/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Fase 2 — Mushaf 15 Baris, 3D Flip RTL, Tutup Ayat & Audio', () {
    test(
      'MushafRepository mendukung skalabilitas halaman 1–604 & bundel Juz 30 (582–604)',
      () async {
        final repo = MushafRepository();
        await repo.ensureInitialized();

        final bundled = repo.getBundledJuz30PagesSync();
        expect(bundled.length, 23);
        expect(bundled.first.pageNumber, 582);
        expect(bundled.last.pageNumber, 604);

        // Halaman 1 (Al-Fatihah / Juz 1) tersedia sebagai placeholder on-demand tanpa error
        final page1 = await repo.getPage(1);
        expect(page1.pageNumber, 1);
        expect(page1.availability, MushafPageAvailability.availableOnDemand);

        // Halaman 604 siap offline lengkap dengan hotspot Al-Ikhlas, Al-Falaq, An-Nas
        final page604 = await repo.getPage(604);
        expect(page604.isReadyOffline, isTrue);
        expect(page604.hotspots.length, 15);

        // Resolusi audio Qari Anak vs Qari Dewasa
        final childAudio = repo.resolveAyahAudioAsset(
          qari: QariProfile.childFriendly,
          surahNumber: 112,
          ayahNumber: 1,
        );
        final adultAudio = repo.resolveAyahAudioAsset(
          qari: QariProfile.adultMurattal,
          surahNumber: 112,
          ayahNumber: 1,
        );
        expect(
          childAudio,
          'assets/audio/murottal/child_qari/112001.mp3',
        );
        expect(
          adultAudio,
          'assets/audio/murottal/adult_qari/112001.mp3',
        );
      },
    );

    testWidgets(
      'Interaksi ketuk ayat, Mode Tutup Ayat, Repeat, Tema Kertas, & Tandai Hafal berfungsi tanpa error',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(child: HafidzCeriaApp()),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Mulai Hafalan Yuk!'));
        await tester.tap(find.text('Mulai Hafalan Yuk!'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        // Awal: Halaman 604 (Al-Ikhlas : Ayat 1)
        expect(find.text('Al-Ikhlas : Ayat 1'), findsOneWidget);
        expect(find.byType(InteractiveViewer), findsOneWidget);

        // Ketuk Ayat 2 Al-Ikhlas lewat label semantik hotspot
        await tester.tap(find.bySemanticsLabel('Al-Ikhlas Ayat 2'));
        await tester.pumpAndSettle();
        expect(find.text('Al-Ikhlas : Ayat 2'), findsOneWidget);

        // Aktifkan Tajwid Warna & pastikan bilah legenda muncul
        await tester.tap(find.bySemanticsLabel('Aktifkan Tajwid Warna'));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Matikan Tajwid Warna'), findsOneWidget);
        expect(find.text('Ghunnah'), findsOneWidget);
        expect(find.text('Qalqalah'), findsOneWidget);

        // Aktifkan Mode Tutup Ayat (stiker awan muncul di ke-3 surah halaman 604)
        await tester.tap(find.bySemanticsLabel('Aktifkan Mode Tutup Ayat'));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('Matikan Mode Tutup Ayat'), findsOneWidget);
        expect(find.text('Ketuk intip Ayat 2'), findsNWidgets(3));

        // Ketuk hotspot Ayat 2 untuk mengintip ayat
        await tester.tap(find.bySemanticsLabel('Al-Ikhlas Ayat 2'));
        await tester.pumpAndSettle();

        // Siklus tombol Repeat: 1x -> 3x -> 5x -> ∞
        expect(find.text('1x'), findsOneWidget);
        await tester.tap(find.text('1x'));
        await tester.pumpAndSettle();
        expect(find.text('3x'), findsOneWidget);

        // Tandai Sudah Hafal (+5 Bintang)
        await tester.tap(find.text('Tandai Hafal'));
        await tester.pumpAndSettle();
        expect(find.text('Sudah Hafal'), findsOneWidget);

        // Buka sheet Pengaturan Tampilan & ubah ke Mode Malam
        await tester.tap(find.byIcon(Icons.tune_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mode Malam'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Mode Landscape menampilkan 2 halaman RTL berdampingan: Halaman Ganjil (603) di KANAN & Genap (604) di KIRI',
      (WidgetTester tester) async {
        // Simulasi Landscape Oppo Reno 12 5G (915 x 412 dp)
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(child: HafidzCeriaApp()),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Mulai Hafalan Yuk!'));
        await tester.tap(find.text('Mulai Hafalan Yuk!'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        // Wajib ada 2 MushafPageCanvas terbuka berdampingan di dalam InteractiveViewer
        final canvases = find.byType(MushafPageCanvas);
        expect(canvases, findsNWidgets(2));

        final widgets = tester
            .widgetList<MushafPageCanvas>(canvases)
            .toList();
        final pageNumbers = widgets.map((w) => w.pageData.pageNumber).toSet();
        expect(pageNumbers, containsAll(<int>[603, 604]));

        // Verifikasi posisi fisik layar: Halaman 603 (ganjil) di KANAN, 604 (genap) di KIRI!
        final canvas603Finder = find.byWidgetPredicate(
          (w) => w is MushafPageCanvas && w.pageData.pageNumber == 603,
        );
        final canvas604Finder = find.byWidgetPredicate(
          (w) => w is MushafPageCanvas && w.pageData.pageNumber == 604,
        );

        final rect603 = tester.getRect(canvas603Finder);
        final rect604 = tester.getRect(canvas604Finder);
        expect(
          rect603.center.dx,
          greaterThan(rect604.center.dx),
          reason:
              'Halaman ganjil (603) wajib berada di sebelah kanan halaman genap (604) sesuai Mushaf RTL.',
        );
      },
    );
  });
}
