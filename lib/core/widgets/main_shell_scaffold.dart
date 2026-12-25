import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/games/providers/daily_challenge_provider.dart';
import '../constants/app_colors.dart';
import 'ceria_bottom_nav_bar.dart';

/// Kerangka navigasi utama Fase 5B yang membungkus 5 menu utama dengan
/// `CeriaBottomNavBar`, serta otomatis menyembunyikan bottom nav saat pengguna
/// membuka Mushaf mode Landscape 2 halaman agar area baca tetap maksimal.
class MainShellScaffold extends ConsumerWidget {
  const MainShellScaffold({super.key, required this.child});

  final Widget child;

  static int? _resolveTabIndex(String location) {
    if (location == '/') return 0;
    if (location == '/mushaf') return 1;
    if (location == '/daily-duas') return 2;
    if (location == '/games') return 3;
    if (location == '/kiblat-profil' ||
        location == '/qibla' ||
        location == '/gamification') {
      return 4;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.path;
    final tabIndex = _resolveTabIndex(location);
    final challenge = ref.watch(dailyChallengeProvider);

    // Sembunyikan bottom bar pada layar fokus (sub-route) serta saat membuka
    // Mushaf (baik Portrait 1 halaman penuh maupun Landscape 2 halaman) agar
    // area kanvas Mushaf tampil lega mengisi 85-90%+ layar.
    final hideBottomBar = tabIndex == null || location == '/mushaf';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: hideBottomBar
          ? null
          : CeriaBottomNavBar(
              currentIndex: tabIndex,
              showGamesBadge: !challenge.isCompletedToday,
            ),
    );
  }
}
