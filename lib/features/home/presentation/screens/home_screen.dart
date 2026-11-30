import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../gamification/providers/gamification_provider.dart';
import '../../providers/home_profile_provider.dart';
import '../widgets/home_menu_grid.dart';
import '../widgets/home_top_bar.dart';
import '../widgets/mascot_cheer_banner.dart';
import '../widgets/star_counter_pill.dart';
import '../widgets/streak_flame_card.dart';

/// Halaman Beranda utama HafidzCeria (Fase 1 — Fondasi & UI).
///
/// Mematuhi aturan wajib Curved-Screen Safe Layout (`SafeArea` penuh +
/// minimum `20.0 dp` padding horizontal) dan beradaptasi rapi di mode
/// portrait maupun landscape.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(homeProfileProvider);
    final gamification = ref.watch(gamificationProvider);

    return CurvedSafeScaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 680;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              vertical: CurvedSafePadding.verticalStandard,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const HomeTopBar(),
                const SizedBox(height: 18),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: StreakFlameCard(
                          streakDays: gamification.streakDays,
                          hasStreakFreeze: gamification.hasStreakFreeze,
                          completedToday: gamification.completedToday,
                          onTap: () => context.push('/gamification'),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: StarCounterPill(
                          stars: gamification.stars,
                          coins: gamification.coins,
                          onTap: () => context.push('/gamification'),
                        ),
                      ),
                    ],
                  )
                else ...[
                  StreakFlameCard(
                    streakDays: gamification.streakDays,
                    hasStreakFreeze: gamification.hasStreakFreeze,
                    completedToday: gamification.completedToday,
                    onTap: () => context.push('/gamification'),
                  ),
                  const SizedBox(height: 12),
                  StarCounterPill(
                    stars: gamification.stars,
                    coins: gamification.coins,
                    onTap: () => context.push('/gamification'),
                  ),
                ],
                const SizedBox(height: 18),
                MascotCheerBanner(
                  childNickname: profile.nickname,
                  lastSurahName: profile.lastSurahName,
                  lastMushafPage: profile.lastMushafPage,
                  completedToday: gamification.completedToday,
                  onStartSimai: () => context.push('/simai'),
                  onQuickCheerTap: () {
                    final wasDone = gamification.completedToday;
                    ref
                        .read(gamificationProvider.notifier)
                        .completeDailySession(earnedStars: 10, earnedCoins: 5);

                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppColors.textPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          content: Text(
                            wasDone
                                ? 'Alhamdulillah! Kamu dapat tambahan +10 Bintang & +5 Koin!'
                                : 'Barakallah! Api Streak naik +1 hari & kamu dapat +10 Bintang!',
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                  },
                ),
                const SizedBox(height: 22),
                const HomeMenuGrid(),
                const SizedBox(height: 12),
              ],
            ),
          );
        },
      ),
    );
  }
}
