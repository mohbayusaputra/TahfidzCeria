import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../avatar/presentation/widgets/animated_muslim_avatar.dart';
import '../../../avatar/providers/avatar_provider.dart';
import '../../domain/gamification_state.dart';
import '../../domain/reward_catalog.dart';
import '../../providers/gamification_provider.dart';

/// Halaman Hadiah, Pelindung Streak, Lemari Lencana & Pintasan Avatar Studio.
class GamificationScreen extends ConsumerWidget {
  const GamificationScreen({super.key, this.embeddedInHub = false});

  final bool embeddedInHub;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gamificationProvider);
    final notifier = ref.read(gamificationProvider.notifier);
    final avatarState = ref.watch(avatarProvider);
    final textTheme = Theme.of(context).textTheme;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!embeddedInHub) ...[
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
                  'Hadiah & Lencana',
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
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Ringkasan Streak, Bintang, Koin & Kartu Pelindung Streak
                _StreakAndShieldSection(
                  state: state,
                  onBuyFreeze: () {
                    final ok = notifier.buyStreakFreeze();
                    _showFeedback(
                      context,
                      ok
                          ? 'Alhamdulillah! +1 Pelindung Streak berhasil dibeli!'
                          : 'Bintangmu belum cukup (butuh ${RewardCatalog.streakFreezeCostStars} ⭐).',
                    );
                  },
                ),
                const SizedBox(height: 22),

                // 2. Lemari Lencana Pencapaian (Ukuran dinamis anti-overflow)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        'Lencana Pencapaian',
                        softWrap: true,
                        style: textTheme.headlineMedium?.copyWith(fontSize: 19),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        '${state.earnedBadgeIds.length}/${RewardCatalog.badges.length}',
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ResponsiveBadgeGrid(
                  badges: RewardCatalog.badges,
                  earnedBadgeIds: state.earnedBadgeIds,
                ),
                const SizedBox(height: 22),

                // 3. Pintasan Ringkas Avatar Studio (Menggantikan Koleksi Avatar Ceria lama)
                _AvatarStudioShortcutCard(
                  stars: state.stars,
                  ownedItemCount: avatarState.ownedIds.length,
                  onOpenStudio: () => context.push('/avatar-studio'),
                ),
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

class _StreakAndShieldSection extends StatelessWidget {
  const _StreakAndShieldSection({
    required this.state,
    required this.onBuyFreeze,
  });

  final GamificationState state;
  final VoidCallback onBuyFreeze;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isFull =
        state.streakFreezeCount >= RewardCatalog.maxStreakFreezeStock;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF4E6), Color(0xFFFFE5C2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(CurvedSafePadding.cardRadiusLarge),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.45),
          width: 1.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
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
                color: AppColors.streakFreezeIce.withValues(alpha: 0.38),
                width: 1.4,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.streakFreezeIce.withValues(
                          alpha: 0.14,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.ac_unit_rounded,
                        color: AppColors.streakFreezeIce,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Pelindung Streak',
                                softWrap: true,
                                style: textTheme.titleMedium?.copyWith(
                                  fontSize: 15.5,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.streakFreezeIce.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '${state.streakFreezeCount}/${RewardCatalog.maxStreakFreezeStock} Aktif',
                                  style: const TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.streakFreezeIce,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Menjaga Api Semangat tetap aman jika suatu hari lupa membuka aplikasi.',
                            softWrap: true,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 12.5,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stockIndicators = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        RewardCatalog.maxStreakFreezeStock,
                        (index) {
                          final active = index < state.streakFreezeCount;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.streakFreezeIce
                                    : AppColors.streakFreezeIce.withValues(
                                        alpha: 0.10,
                                      ),
                                borderRadius: BorderRadius.circular(9),
                                border: Border.all(
                                  color: AppColors.streakFreezeIce.withValues(
                                    alpha: active ? 0.9 : 0.28,
                                  ),
                                ),
                              ),
                              child: Icon(
                                Icons.shield_rounded,
                                size: 15,
                                color: active
                                    ? Colors.white
                                    : AppColors.streakFreezeIce.withValues(
                                        alpha: 0.45,
                                      ),
                              ),
                            ),
                          );
                        },
                      ),
                    );

                    final buyButton = ElevatedButton.icon(
                      onPressed: isFull ? null : onBuyFreeze,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.streakFreezeIce,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: Icon(
                        isFull
                            ? Icons.check_circle_rounded
                            : Icons.add_moderator_rounded,
                        size: 17,
                      ),
                      label: Text(
                        isFull
                            ? 'Stok Penuh'
                            : 'Beli • ${RewardCatalog.streakFreezeCostStars} ⭐',
                        softWrap: true,
                      ),
                    );

                    if (constraints.maxWidth < 260) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          stockIndicators,
                          const SizedBox(height: 10),
                          buyButton,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(child: stockIndicators),
                        const SizedBox(width: 8),
                        Flexible(child: buyButton),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ResponsiveBadgeGrid extends StatelessWidget {
  const _ResponsiveBadgeGrid({
    required this.badges,
    required this.earnedBadgeIds,
  });

  final List<BadgeCatalogItem> badges;
  final Set<String> earnedBadgeIds;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 0) {
          return const SizedBox.shrink();
        }
        final int cols = constraints.maxWidth >= 620
            ? 3
            : (constraints.maxWidth < 290 ? 1 : 2);
        const double spacing = 10.0;

        final rows = <Widget>[];
        for (int i = 0; i < badges.length; i += cols) {
          if (rows.isNotEmpty) {
            rows.add(const SizedBox(height: spacing));
          }
          final rowChildren = <Widget>[];
          for (int c = 0; c < cols; c++) {
            if (c > 0) {
              rowChildren.add(const SizedBox(width: spacing));
            }
            final idx = i + c;
            if (idx < badges.length) {
              final badge = badges[idx];
              rowChildren.add(
                Expanded(
                  child: _AchievementBadgeCard(
                    badge: badge,
                    unlocked: earnedBadgeIds.contains(badge.id),
                  ),
                ),
              );
            } else {
              rowChildren.add(const Expanded(child: SizedBox.shrink()));
            }
          }
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rowChildren,
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

class _AchievementBadgeCard extends StatelessWidget {
  const _AchievementBadgeCard({
    required this.badge,
    required this.unlocked,
  });

  final BadgeCatalogItem badge;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: unlocked ? AppColors.surfaceCard : AppColors.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: unlocked
              ? badge.color.withValues(alpha: 0.65)
              : AppColors.cardBorder,
          width: unlocked ? 1.8 : 1.3,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: unlocked
                      ? badge.color.withValues(alpha: 0.16)
                      : Colors.grey.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  unlocked ? badge.icon : Icons.lock_outline_rounded,
                  color: unlocked ? badge.color : AppColors.textSecondary,
                  size: 21,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: unlocked
                          ? AppColors.primarySoft
                          : Colors.grey.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          unlocked
                              ? Icons.verified_rounded
                              : Icons.lock_rounded,
                          size: 13,
                          color: unlocked
                              ? AppColors.primaryDark
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            unlocked ? 'Raih' : 'Kunci',
                            softWrap: true,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: unlocked
                                  ? AppColors.primaryDark
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            badge.title,
            softWrap: true,
            style: textTheme.titleMedium?.copyWith(
              fontSize: 14.5,
              height: 1.2,
              color: unlocked ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            badge.subtitle,
            softWrap: true,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 12,
              height: 1.35,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarStudioShortcutCard extends StatelessWidget {
  const _AvatarStudioShortcutCard({
    required this.stars,
    required this.ownedItemCount,
    required this.onOpenStudio,
  });

  final int stars;
  final int ownedItemCount;
  final VoidCallback onOpenStudio;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.purpleSoft, Color(0xFFFFF5E8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(CurvedSafePadding.cardRadiusLarge),
        border: Border.all(
          color: AppColors.purplePlayful.withValues(alpha: 0.45),
          width: 1.6,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.purplePlayful, AppColors.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.purplePlayful.withValues(alpha: 0.18),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const AnimatedMuslimAvatar(
                  size: 74,
                  interactive: false,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Avatar Studio',
                          softWrap: true,
                          style: textTheme.titleLarge?.copyWith(fontSize: 18),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.starGold.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 15,
                                color: AppColors.starGold,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '$stars Bintang',
                                  softWrap: true,
                                  style: const TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Dandani karaktermu dengan peci, hijab, busana & latar ceria ($ownedItemCount item dimiliki).',
                      softWrap: true,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onOpenStudio,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.purplePlayful,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.checkroom_rounded, size: 20),
              label: const Text('Buka Avatar Studio'),
            ),
          ),
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 19),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              softWrap: true,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
