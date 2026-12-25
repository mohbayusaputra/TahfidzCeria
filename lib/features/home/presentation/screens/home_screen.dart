import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../gamification/providers/gamification_provider.dart';
import '../../../mushaf/providers/mushaf_providers.dart';
import '../../providers/home_profile_provider.dart';
import '../../../mushaf/presentation/widgets/murottal_widgets.dart';
import '../widgets/daily_recommendation_section.dart';
import '../widgets/daily_target_progress_card.dart';
import '../widgets/home_top_bar.dart';
import '../widgets/mascot_cheer_banner.dart';
import '../widgets/star_counter_pill.dart';
import '../widgets/streak_flame_card.dart';

/// Halaman Beranda utama TahfidzCeria (Fase 6A — Dashboard Progres Murni):
/// - Fokus menampilkan progres harian (Streak, Bintang Otomatis, Target Harian,
///   akses cepat lanjut mengaji, & rekomendasi kontekstual) tanpa menduplikasi
///   menu fitur utama yang sudah terpusat rapi di Bottom Navigation Bar.
/// - Mematuhi aturan wajib Curved-Screen Safe Layout (`SafeArea` penuh +
///   minimum `20.0 dp` padding horizontal).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(homeProfileProvider);
    final gamification = ref.watch(gamificationProvider);
    final mushaf = ref.watch(mushafSessionProvider);

    final activeSurahName =
        mushaf.selectedHotspot?.surahNameLatin ?? profile.lastSurahName;
    final activePage = mushaf.currentPage;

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
                const SizedBox(height: 16),
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: StreakFlameCard(
                          streakDays: gamification.streakDays,
                          hasStreakFreeze: gamification.hasStreakFreeze,
                          completedToday: gamification.completedToday,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: StarCounterPill(
                          stars: gamification.stars,
                          coins: gamification.coins,
                        ),
                      ),
                    ],
                  )
                else ...[
                  StreakFlameCard(
                    streakDays: gamification.streakDays,
                    hasStreakFreeze: gamification.hasStreakFreeze,
                    completedToday: gamification.completedToday,
                  ),
                  const SizedBox(height: 12),
                  StarCounterPill(
                    stars: gamification.stars,
                    coins: gamification.coins,
                  ),
                ],
                const SizedBox(height: 16),
                MascotCheerBanner(
                  childNickname: profile.nickname,
                  lastSurahName: activeSurahName,
                  lastMushafPage: activePage,
                  completedToday: gamification.completedToday,
                  onStartMushaf: () => context.push('/mushaf'),
                  onOpenUstadzNgaji: () => context.push('/ustadz-ngaji'),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: const MurottalEntryButton(followMushaf: false),
                ),
                const MurottalMiniPlayer(),
                const SizedBox(height: 16),
                DailyTargetProgressCard(gamification: gamification),
                const SizedBox(height: 18),
                const DailyRecommendationSection(),
                const SizedBox(height: 12),
              ],
            ),
          );
        },
      ),
    );
  }
}
