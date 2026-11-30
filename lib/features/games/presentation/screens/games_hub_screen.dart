import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../gamification/providers/gamification_provider.dart';
import '../../providers/daily_challenge_provider.dart';

/// Layar Menu Utama Mini-Games Juz 30 (Fase 5B):
/// 1. Mode **Tantangan Harian** (otomatis reset tiap hari, Bonus +25 ⭐ & Jaga Streak)
/// 2. Mode **Latihan Bebas** (3 permainan tanpa batas kuota harian).
class GamesHubScreen extends ConsumerStatefulWidget {
  const GamesHubScreen({super.key});

  @override
  ConsumerState<GamesHubScreen> createState() => _GamesHubScreenState();
}

class _GamesHubScreenState extends ConsumerState<GamesHubScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(dailyChallengeProvider.notifier).refreshForNow();
    });
  }

  @override
  Widget build(BuildContext context) {
    final gamif = ref.watch(gamificationProvider);
    final challenge = ref.watch(dailyChallengeProvider);
    final textTheme = Theme.of(context).textTheme;

    return CurvedSafeScaffold(
      verticalPadding: 12,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              BouncyTapWrapper(
                semanticLabel: 'Kembali ke Beranda',
                onTap: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/');
                  }
                },
                child: Container(
                  width: CurvedSafePadding.minTouchTarget,
                  height: CurvedSafePadding.minTouchTarget,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Mini-Game Juz 30',
                  style: textTheme.headlineMedium?.copyWith(fontSize: 20),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.secondarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.starGold,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${gamif.stars}',
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. KARTU TANTANGAN HARIAN (OTOMATIS RESET TIAP HARI)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: challenge.isCompletedToday
                            ? const [Color(0xFFE4FBF5), Color(0xFFFFF7E2)]
                            : const [Color(0xFFFFF4D6), Color(0xFFFFE4B5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(
                        CurvedSafePadding.cardRadiusLarge,
                      ),
                      border: Border.all(
                        color: challenge.isCompletedToday
                            ? AppColors.primary
                            : AppColors.accent,
                        width: 2.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.14),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.asset(
                                'assets/images/illus_daily_challenge.png',
                                width: 82,
                                height: 82,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 82,
                                  height: 82,
                                  color: AppColors.secondarySoft,
                                  child: const Icon(
                                    Icons.emoji_events_rounded,
                                    color: AppColors.accent,
                                    size: 40,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: challenge.isCompletedToday
                                          ? AppColors.primary
                                          : AppColors.accent,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      challenge.isCompletedToday
                                          ? 'Tuntas Hari Ini ✓ • Reset Besok'
                                          : 'Tantangan Harian • Reset Tiap Hari',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    challenge.featuredGameMode.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleLarge?.copyWith(
                                      fontSize: 18,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    challenge.isCompletedToday
                                        ? 'Alhamdulillah! Skor hari ini ${challenge.todayScorePercent}%. Tantangan baru terbuka otomatis besok!'
                                        : 'Raih Bonus +25 ⭐ Bintang, +10 🪙 Koin & nyalakan Api Streak hari ini!',
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 12.5,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: () =>
                              context.push(challenge.featuredGameMode.route),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: challenge.isCompletedToday
                                ? AppColors.primary
                                : AppColors.accent,
                            foregroundColor: Colors.white,
                          ),
                          icon: Icon(
                            challenge.isCompletedToday
                                ? Icons.verified_rounded
                                : Icons.flash_on_rounded,
                          ),
                          label: Text(
                            challenge.isCompletedToday
                                ? 'Mainkan Ulang Tantangan Hari Ini'
                                : 'Mulai Tantangan Harian (+25 ⭐)',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. BAGIAN LATIHAN BEBAS TANPA BATAS
                  Row(
                    children: [
                      const Icon(
                        Icons.all_inclusive_rounded,
                        size: 20,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Latihan Bebas Tanpa Batas',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bebas dimainkan berkali-kali kapan saja! Soal memprioritaskan hafalan terbarumu.',
                    style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                  ),
                  const SizedBox(height: 12),

                  _GameModeCard(
                    title: '1. Sambung Ayat',
                    subtitle:
                        'Dengarkan atau baca ayatnya, lalu pilih kartu lanjutan ayat yang tepat!',
                    icon: Icons.link_rounded,
                    accentColor: AppColors.primaryDark,
                    softColor: AppColors.primarySoft,
                    bestScore: gamif.bestSambungAyatScore,
                    onTap: () => context.push('/games/sambung-ayat'),
                  ),
                  const SizedBox(height: 12),

                  _GameModeCard(
                    title: '2. Tebak Nama Surah',
                    subtitle:
                        'Dengarkan potongan ayat Juz 30 dan tebak dari surah manakah ayat tersebut!',
                    icon: Icons.quiz_rounded,
                    accentColor: AppColors.accentDark,
                    softColor: AppColors.accentSoft,
                    bestScore: gamif.bestTebakSurahScore,
                    onTap: () => context.push('/games/tebak-surah'),
                  ),
                  const SizedBox(height: 12),

                  _GameModeCard(
                    title: '3. Susun Puzzle Ayat',
                    subtitle:
                        'Ketuk balok kata warna-warni dari kanan ke kiri hingga menjadi ayat yang utuh!',
                    icon: Icons.extension_rounded,
                    accentColor: AppColors.purplePlayful,
                    softColor: AppColors.purpleSoft,
                    bestScore: gamif.bestPuzzleAyatScore,
                    onTap: () => context.push('/games/puzzle-ayat'),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameModeCard extends StatelessWidget {
  const _GameModeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.softColor,
    required this.bestScore,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color softColor;
  final int bestScore;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BouncyTapWrapper(
      semanticLabel: title,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(
            CurvedSafePadding.cardRadiusLarge,
          ),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.35),
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: softColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: accentColor, size: 30),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(fontSize: 17),
                        ),
                      ),
                      if (bestScore > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondarySoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Rekor $bestScore%',
                            style: const TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 11,
                              color: AppColors.accentDark,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.play_circle_fill_rounded,
              color: accentColor,
              size: 30,
            ),
          ],
        ),
      ),
    );
  }
}
