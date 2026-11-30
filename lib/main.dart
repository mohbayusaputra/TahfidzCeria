import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/ceria_brand_splash.dart';
import 'features/reminder/services/local_notification_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(LocalNotificationService.instance.ensureInitialized());
  runApp(
    const ProviderScope(
      child: HafidzCeriaApp(enableBrandSplash: true),
    ),
  );
}

/// Root widget aplikasi TahfidzCeria / HafidzCeria berbasis Riverpod & GoRouter.
class HafidzCeriaApp extends ConsumerWidget {
  const HafidzCeriaApp({super.key, this.enableBrandSplash = false});

  /// Diaktifkan saat aplikasi dijalankan via `main()`, dan default `false`
  /// pada widget test agar pengujian langsung fokus ke halaman utama.
  final bool enableBrandSplash;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      themeMode: ThemeMode.light,
      routerConfig: router,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        // Jaga skala font sistem agar tetap ramah keterbacaan tanpa memecah kata
        // di layar lengkung (misal ColorOS Large Font 1.15x-1.35x).
        final clampedScaler = mediaQuery.textScaler.clamp(
          minScaleFactor: 0.90,
          maxScaleFactor: 1.12,
        );
        return MediaQuery(
          data: mediaQuery.copyWith(textScaler: clampedScaler),
          child: CeriaBrandSplash(
            enabled: enableBrandSplash,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
