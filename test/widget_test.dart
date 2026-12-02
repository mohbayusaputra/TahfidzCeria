import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tahfidz_ceria/core/constants/app_colors.dart';
import 'package:tahfidz_ceria/core/constants/curved_safe_padding.dart';
import 'package:tahfidz_ceria/core/theme/app_theme.dart';
import 'package:tahfidz_ceria/features/home/presentation/widgets/mascot_cheer_banner.dart';
import 'package:tahfidz_ceria/features/home/presentation/widgets/star_counter_pill.dart';
import 'package:tahfidz_ceria/features/home/presentation/widgets/streak_flame_card.dart';
import 'package:tahfidz_ceria/features/mushaf/presentation/screens/mushaf_screen.dart';
import 'package:tahfidz_ceria/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Fase 1 — Fondasi, Design System, CurvedSafePadding & Beranda', () {
    test('Design System sesuai palet warna & tipografi PRD', () {
      final theme = AppTheme.lightTheme;

      expect(AppColors.background, const Color(0xFFFFFDF5));
      expect(AppColors.primary, const Color(0xFF2EC4B6));
      expect(AppColors.secondary, const Color(0xFFFFBF69));
      expect(AppColors.accent, const Color(0xFFFF9F1C));
      expect(AppColors.textPrimary, const Color(0xFF2B2D42));

      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.textTheme.headlineMedium?.fontFamily, 'Fredoka');
      expect(theme.textTheme.bodyLarge?.fontFamily, 'Nunito');
    });

    testWidgets(
      'Beranda mematuhi SafeArea & CurvedSafePadding (>=20dp) pada ukuran Oppo Reno 12 5G (Portrait, Landscape & Warmup 0x0)',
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
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 220)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SafeArea), findsWidgets);
        expect(find.byType(StreakFlameCard), findsOneWidget);
        expect(find.byType(StarCounterPill), findsOneWidget);
        expect(find.byType(MascotCheerBanner), findsOneWidget);

        final streakRect = tester.getRect(find.byType(StreakFlameCard));
        expect(
          streakRect.left,
          greaterThanOrEqualTo(CurvedSafePadding.horizontalMin),
        );
        expect(
          412.0 - streakRect.right,
          greaterThanOrEqualTo(CurvedSafePadding.horizontalMin),
        );

        // Landscape (915 x 412 dp)
        tester.view.physicalSize = const Size(915, 412);
        await tester.pumpAndSettle();

        final landscapeMascotRect = tester.getRect(
          find.byType(MascotCheerBanner),
        );
        expect(
          landscapeMascotRect.left,
          greaterThanOrEqualTo(CurvedSafePadding.horizontalMin),
        );
        expect(
          915.0 - landscapeMascotRect.right,
          greaterThanOrEqualTo(CurvedSafePadding.horizontalMin),
        );

        // Simulasi warm-up frame 0x0 Android tanpa assertion error
        tester.view.physicalSize = Size.zero;
        await tester.pump();
      },
    );

    testWidgets(
      'Widget Streak, Bintang, Maskot reaktif via Riverpod & navigasi GoRouter ke MushafScreen berjalan mulus',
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
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 220)),
        );
        await tester.pumpAndSettle();

        expect(find.text('3 Hari Streak!'), findsOneWidget);
        expect(find.text('125'), findsOneWidget);
        expect(find.text('Sahabat Tahfidz'), findsOneWidget);

        // Fase 6A: Tidak ada tombol klaim bintang manual; tombol utama langsung ke Mushaf!
        expect(find.textContaining('Klaim Semangat'), findsNothing);
        await tester.ensureVisible(find.text('Mulai Hafalan Yuk!'));
        await tester.tap(find.text('Mulai Hafalan Yuk!'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
        await tester.pumpAndSettle();

        expect(find.byType(MushafScreen), findsOneWidget);
        expect(find.textContaining('Hal. 604'), findsOneWidget);

        // Tandai hafal 1 ayat di Mushaf -> otomatis menambah +5 Bintang & +1 Hari Streak
        await tester.tap(find.text('Tandai Hafal'));
        await tester.pumpAndSettle();

        // Kembali ke Beranda
        await tester.tap(find.byIcon(Icons.arrow_back_rounded));
        await tester.pumpAndSettle();

        expect(find.text('4 Hari Streak!'), findsOneWidget);
        expect(find.text('130'), findsOneWidget);
      },
    );
  });
}
