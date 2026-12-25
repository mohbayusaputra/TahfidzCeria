import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../home/providers/home_profile_provider.dart';
import '../../../avatar/presentation/widgets/animated_muslim_avatar.dart';
import '../../domain/reward_catalog.dart';
import '../../providers/gamification_provider.dart';

/// Halaman Koleksi Hadiah, Toko Avatar, Pelindung Streak & Lemari Lencana
/// (Fase 3 — Offline Persistent).
class GamificationScreen extends ConsumerWidget {
  const GamificationScreen({super.key, this.embeddedInHub = false});

  final bool embeddedInHub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gamificationProvider);
    final notifier = ref.read(gamificationProvider.notifier);
    final profile = ref.watch(homeProfileProvider);
    final textTheme = Theme.of(context).textTheme;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!embeddedInHub) ...[
          // Header kembali + judul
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
                  'Koleksi Avatar & Lencana',
                  style: textTheme.headlineMedium,
                  softWrap: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Ringkasan Streak, Bintang, Koin & Pelindung Streak
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFF4E6), Color(0xFFFFE5C2)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(
                        CurvedSafePadding.cardRadiusLarge,
                      ),
                      border: Border.all(
                        color: AppColors.accent.withValues(alpha: 0.45),
                        width: 1.8,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            _StatBadge(
                              icon: Icons.local_fire_department_rounded,
                              iconColor: AppColors.streakFlame,
                              label: '${state.streakDays} Hari Streak',
                            ),
                            _StatBadge(
                              icon: Icons.star_rounded,
                              iconColor: AppColors.starGold,
                              label: '${state.stars} Bintang',
                            ),
                            _StatBadge(
                              icon: Icons.monetization_on_rounded,
                              iconColor: AppColors.primary,
                              label: '${state.coins} Koin',
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.streakFreezeIce.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: AppColors.streakFreezeIce.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.ac_unit_rounded,
                                  color: AppColors.streakFreezeIce,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Pelindung Streak (${state.streakFreezeCount}/${RewardCatalog.maxStreakFreezeStock})',
                                      style: textTheme.titleMedium,
                                    ),
                                    Text(
                                      'Menjaga Api Semangat tetap aman jika suatu hari lupa membuka aplikasi.',
                                      style: textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed:
                                    state.streakFreezeCount >=
                                            RewardCatalog.maxStreakFreezeStock
                                        ? null
                                        : () {
                                            final ok =
                                                notifier.buyStreakFreeze();
                                            _showFeedback(
                                              context,
                                              ok
                                                  ? 'Alhamdulillah! +1 Pelindung Streak berhasil dibeli!'
                                                  : 'Bintangmu belum cukup (butuh ${RewardCatalog.streakFreezeCostStars} ⭐).',
                                            );
                                          },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.streakFreezeIce,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                ),
                                child: Text(
                                  state.streakFreezeCount >=
                                          RewardCatalog.maxStreakFreezeStock
                                      ? 'Penuh'
                                      : '${RewardCatalog.streakFreezeCostStars} ⭐',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // 2. Lemari Lencana (6 Badges)
                  Text(
                    'Lencana Pencapaian (${state.earnedBadgeIds.length}/${RewardCatalog.badges.length})',
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth <= 0) {
                        return const SizedBox.shrink();
                      }
                      final cols = constraints.maxWidth >= 640 ? 3 : 2;
                      const spacing = 12.0;
                      final itemW =
                          (constraints.maxWidth - (spacing * (cols - 1))) /
                          cols;

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: RewardCatalog.badges.map((badge) {
                          final unlocked = state.earnedBadgeIds.contains(
                            badge.id,
                          );
                          return SizedBox(
                            width: itemW > 0 ? itemW : constraints.maxWidth,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: unlocked
                                    ? AppColors.surfaceCard
                                    : AppColors.background,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: unlocked
                                      ? badge.color.withValues(alpha: 0.65)
                                      : AppColors.cardBorder,
                                  width: unlocked ? 2.0 : 1.4,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: unlocked
                                              ? badge.color.withValues(
                                                  alpha: 0.16,
                                                )
                                              : Colors.grey.withValues(
                                                  alpha: 0.15,
                                                ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          unlocked
                                              ? badge.icon
                                              : Icons.lock_outline_rounded,
                                          color: unlocked
                                              ? badge.color
                                              : AppColors.textSecondary,
                                          size: 22,
                                        ),
                                      ),
                                      const Spacer(),
                                      if (unlocked)
                                        const Icon(
                                          Icons.verified_rounded,
                                          color: AppColors.primary,
                                          size: 18,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    badge.title,
                                    softWrap: true,
                                    style: textTheme.titleMedium?.copyWith(
                                      color: unlocked
                                          ? AppColors.textPrimary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    badge.subtitle,
                                    softWrap: true,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Banner Avatar Studio (Mix & Match avatar animasi)
                  BouncyTapWrapper(
                    semanticLabel: 'Buka Avatar Studio',
                    onTap: () => context.push('/avatar-studio'),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.purpleSoft,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.purplePlayful.withValues(alpha: 0.5),
                          width: 1.6,
                        ),
                      ),
                      child: Row(
                        children: [
                          const AnimatedMuslimAvatar(size: 72, interactive: false),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Avatar Studio', style: textTheme.titleLarge),
                                Text(
                                  'Dandani avatarmu: peci, hijab, baju & latar!',
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3. Toko Koleksi Avatar Ceria (8 Karakter)
                  Text(
                    'Koleksi Avatar Ceria (${state.unlockedAvatarIds.length}/${RewardCatalog.avatars.length})',
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth <= 0) {
                        return const SizedBox.shrink();
                      }
                      final cols = constraints.maxWidth >= 640 ? 4 : 2;
                      const spacing = 12.0;
                      final itemW =
                          (constraints.maxWidth - (spacing * (cols - 1))) /
                          cols;

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: RewardCatalog.avatars.map((avatar) {
                          final isUnlocked = state.unlockedAvatarIds.contains(
                            avatar.id,
                          );
                          final isEquipped =
                              profile.avatarEmojiIndex == avatar.index;

                          return SizedBox(
                            width: itemW > 0 ? itemW : constraints.maxWidth,
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceCard,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: isEquipped
                                      ? AppColors.primary
                                      : AppColors.cardBorder,
                                  width: isEquipped ? 2.4 : 1.5,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    width: 78,
                                    height: 78,
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: isEquipped
                                            ? const [
                                                AppColors.primary,
                                                AppColors.secondary,
                                              ]
                                            : [
                                                avatar.backgroundColor,
                                                avatar.iconColor.withValues(
                                                  alpha: 0.35,
                                                ),
                                              ],
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: avatar.iconColor.withValues(
                                            alpha: 0.16,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ClipOval(
                                      child: Image.asset(
                                        avatar.imageAsset,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            ColoredBox(
                                              color: avatar.backgroundColor,
                                              child: Icon(
                                                avatar.icon,
                                                color: avatar.iconColor,
                                                size: 34,
                                              ),
                                            ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    avatar.label,
                                    textAlign: TextAlign.center,
                                    softWrap: true,
                                    style: textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    avatar.description,
                                    textAlign: TextAlign.center,
                                    softWrap: true,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: isEquipped
                                        ? OutlinedButton.icon(
                                            onPressed: null,
                                            icon: const Icon(
                                              Icons.check_circle_rounded,
                                              size: 16,
                                            ),
                                            label: const Text('Dipakai'),
                                          )
                                        : isUnlocked
                                        ? ElevatedButton(
                                            onPressed: () {
                                              ref
                                                  .read(
                                                    homeProfileProvider
                                                        .notifier,
                                                  )
                                                  .updateProfile(
                                                    avatarEmojiIndex:
                                                        avatar.index,
                                                  );
                                              _showFeedback(
                                                context,
                                                'Avatar ${avatar.label} dipasang di Beranda!',
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.primary,
                                            ),
                                            child: const Text('Pakai Avatar'),
                                          )
                                        : ElevatedButton.icon(
                                            onPressed: () {
                                              final ok = notifier.unlockAvatar(
                                                avatar,
                                              );
                                              if (ok) {
                                                ref
                                                    .read(
                                                      homeProfileProvider
                                                          .notifier,
                                                    )
                                                    .updateProfile(
                                                      avatarEmojiIndex:
                                                          avatar.index,
                                                    );
                                                _showFeedback(
                                                  context,
                                                  'Barakallah! Avatar ${avatar.label} berhasil dibuka & dipakai!',
                                                );
                                              } else {
                                                _showFeedback(
                                                  context,
                                                  'Bintang belum cukup (butuh ${avatar.costStars} ⭐). Yuk main kuis atau murajaah!',
                                                );
                                              }
                                            },
                                            icon: const Icon(
                                              Icons.lock_open_rounded,
                                              size: 16,
                                            ),
                                            label: Text(
                                              'Buka ${avatar.costStars} ⭐',
                                            ),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      );

    if (embeddedInHub) return content;
    return CurvedSafeScaffold(
      verticalPadding: CurvedSafePadding.verticalStandard,
      body: content,
    );
  }

  void _showFeedback(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Text(message),
        ),
      );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
