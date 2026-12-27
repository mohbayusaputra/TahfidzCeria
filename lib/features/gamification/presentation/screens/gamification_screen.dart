import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../avatar/domain/avatar_catalog.dart';
import '../../../avatar/presentation/widgets/profile_border_avatar.dart';
import '../../../avatar/providers/avatar_provider.dart';
import '../../domain/gamification_state.dart';
import '../../domain/reward_catalog.dart';
import '../../providers/gamification_provider.dart';

/// Halaman Pencapaian (50 Lencana + 50 Bingkai Profil), Pelindung Streak & Pintasan Avatar Studio.
class GamificationScreen extends ConsumerStatefulWidget {
  const GamificationScreen({super.key, this.embeddedInHub = false});

  final bool embeddedInHub;

  @override
  ConsumerState<GamificationScreen> createState() => _GamificationScreenState();
}

class _GamificationScreenState extends ConsumerState<GamificationScreen> {
  /// `null` = Semua (50); `'unlocked'` = Sudah Terbuka; atau `AchievementCategory.name`.
  String? _selectedFilterKey;

  List<BadgeCatalogItem> _filterBadges(Set<String> earnedIds) {
    if (_selectedFilterKey == null) return RewardCatalog.badges;
    if (_selectedFilterKey == 'unlocked') {
      return RewardCatalog.badges
          .where((b) => earnedIds.contains(b.id))
          .toList(growable: false);
    }
    for (final cat in AchievementCategory.values) {
      if (cat.name == _selectedFilterKey) {
        return RewardCatalog.byCategory(cat);
      }
    }
    return RewardCatalog.badges;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gamificationProvider);
    final notifier = ref.read(gamificationProvider.notifier);
    final avatarState = ref.watch(avatarProvider);
    final textTheme = Theme.of(context).textTheme;
    final filteredBadges = _filterBadges(state.earnedBadgeIds);
    final activeBorderId = avatarState.config.borderId;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.embeddedInHub) ...[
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
                  'Pencapaian & Bingkai',
                  style: textTheme.headlineMedium,
                  softWrap: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Ringkasan Streak, Bintang, Koin & Kartu Pelindung Streak Responsif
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
                const SizedBox(height: 18),

                // 2. Kartu Pintasan Avatar Studio & Bingkai Profil Aktif
                _AvatarStudioShortcutCard(
                  stars: state.stars,
                  ownedItemCount: avatarState.ownedIds.length,
                  unlockedBorderCount: state.earnedBadgeIds.length,
                  activeBorderLabel: AvatarCatalog.activeBorderLabelFor(
                    avatarState.config,
                  ),
                  onOpenStudio: () => context.push('/avatar-studio'),
                  onOpenBorders: () =>
                      context.push('/avatar-studio?tab=border'),
                ),
                const SizedBox(height: 20),

                // 3. Header 50 Pencapaian & Bingkai Profil
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '50 Pencapaian & Bingkai',
                            softWrap: true,
                            style: textTheme.headlineMedium?.copyWith(
                              fontSize: 18.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Setiap pencapaian membuka 1 Bingkai Profil unik!',
                            softWrap: true,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.4),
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

                // 4. Filter Kategori Pencapaian (Anti-Overflow Horizontal Scroll)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _CategoryFilterChip(
                        label: 'Semua (${RewardCatalog.badges.length})',
                        icon: Icons.apps_rounded,
                        selected: _selectedFilterKey == null,
                        activeColor: AppColors.primaryDark,
                        onTap: () =>
                            setState(() => _selectedFilterKey = null),
                      ),
                      const SizedBox(width: 6),
                      _CategoryFilterChip(
                        label: 'Terbuka (${state.earnedBadgeIds.length})',
                        icon: Icons.lock_open_rounded,
                        selected: _selectedFilterKey == 'unlocked',
                        activeColor: AppColors.purplePlayful,
                        onTap: () =>
                            setState(() => _selectedFilterKey = 'unlocked'),
                      ),
                      for (final cat in AchievementCategory.values) ...[
                        const SizedBox(width: 6),
                        _CategoryFilterChip(
                          label:
                              '${cat.label} (${RewardCatalog.byCategory(cat).length})',
                          icon: cat.icon,
                          selected: _selectedFilterKey == cat.name,
                          activeColor: cat.color,
                          onTap: () =>
                              setState(() => _selectedFilterKey = cat.name),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 5. Grid 50 Lencana & Bingkai dengan Tinggi Dinamis (Anti-Terpotong)
                if (filteredBadges.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Text(
                      'Belum ada pencapaian terbuka di filter ini. Yuk mulai hafalan, baca doa, atau main kuis ceria!',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium,
                    ),
                  )
                else
                  _ResponsiveBadgeGrid(
                    badges: filteredBadges,
                    earnedBadgeIds: state.earnedBadgeIds,
                    activeBorderId: activeBorderId,
                    onTapBadge: (badge, unlocked) =>
                        _showBorderDetailDialog(context, badge, unlocked),
                    onEquipBorder: (badge) {
                      final isCurrentlyEquipped =
                          activeBorderId == badge.border.id;
                      if (isCurrentlyEquipped) {
                        ref.read(avatarProvider.notifier).equipBorder(null);
                        _showFeedback(
                          context,
                          'Bingkai dilepas ke cincin standar.',
                        );
                      } else {
                        ref
                            .read(avatarProvider.notifier)
                            .equipBorder(badge.border.id);
                        _showFeedback(
                          context,
                          'Barakallah! ${badge.border.name} berhasil dipasang ✨',
                        );
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );

    if (widget.embeddedInHub) return content;
    return CurvedSafeScaffold(
      verticalPadding: CurvedSafePadding.verticalStandard,
      body: content,
    );
  }

  Future<void> _showBorderDetailDialog(
    BuildContext context,
    BadgeCatalogItem badge,
    bool unlocked,
  ) async {
    final activeBorderId = ref.read(avatarProvider).config.borderId;
    final isEquipped = activeBorderId == badge.border.id;
    final rarity = badge.border.rarity;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        final textTheme = Theme.of(dialogCtx).textTheme;
        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: rarity.softBg,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: rarity.badgeColor.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  '${rarity.label} Border • ${badge.category.label}',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: rarity.badgeColor,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                badge.border.name,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge,
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AvatarWithProfileBorder(
                  size: 112,
                  borderOverride: badge.border,
                  interactive: true,
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            unlocked
                                ? Icons.verified_rounded
                                : Icons.lock_outline_rounded,
                            size: 17,
                            color: unlocked
                                ? AppColors.primaryDark
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              badge.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        unlocked
                            ? 'Syarat Tercapai: ${badge.subtitle}'
                            : 'Syarat Pembukaan: ${badge.subtitle}',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Tutup'),
            ),
            if (unlocked)
              ElevatedButton.icon(
                onPressed: () {
                  ref
                      .read(avatarProvider.notifier)
                      .equipBorder(isEquipped ? null : badge.border.id);
                  Navigator.of(dialogCtx).pop();
                  _showFeedback(
                    context,
                    isEquipped
                        ? 'Bingkai dilepas ke cincin standar.'
                        : 'Barakallah! ${badge.border.name} dipasang ✨',
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isEquipped
                      ? AppColors.textSecondary
                      : AppColors.primary,
                ),
                icon: Icon(
                  isEquipped
                      ? Icons.remove_circle_outline_rounded
                      : Icons.check_circle_rounded,
                  size: 18,
                ),
                label: Text(isEquipped ? 'Lepas Bingkai' : 'Pasang Bingkai'),
              ),
          ],
        );
      },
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

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? activeColor : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? activeColor : AppColors.cardBorder,
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? Colors.white : activeColor,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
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
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF4E6), Color(0xFFFFE5C2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(CurvedSafePadding.cardRadiusLarge),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.45),
          width: 1.7,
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
          const SizedBox(height: 12),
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
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.streakFreezeIce.withValues(
                          alpha: 0.14,
                        ),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.ac_unit_rounded,
                        color: AppColors.streakFreezeIce,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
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
                            'Menjaga Api Semangat tetap menyala otomatis jika terlewat 1 hari belajar.',
                            softWrap: true,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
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
                    final shieldsRow = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        RewardCatalog.maxStreakFreezeStock,
                        (index) {
                          final active = index < state.streakFreezeCount;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.streakFreezeIce
                                    : AppColors.streakFreezeIce.withValues(
                                        alpha: 0.10,
                                      ),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.streakFreezeIce.withValues(
                                    alpha: active ? 0.9 : 0.28,
                                  ),
                                ),
                              ),
                              child: Icon(
                                Icons.shield_rounded,
                                size: 16,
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
                        minimumSize: const Size(0, 42),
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
                            ? 'Stok Penuh ✓'
                            : 'Beli Pelindung • ${RewardCatalog.streakFreezeCostStars} ⭐',
                        textAlign: TextAlign.center,
                        softWrap: true,
                      ),
                    );

                    if (constraints.maxWidth < 340) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              shieldsRow,
                              const Spacer(),
                              Text(
                                'Maks. ${RewardCatalog.maxStreakFreezeStock} stok',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          buyButton,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        shieldsRow,
                        const Spacer(),
                        buyButton,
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
    required this.activeBorderId,
    required this.onTapBadge,
    required this.onEquipBorder,
  });

  final List<BadgeCatalogItem> badges;
  final Set<String> earnedBadgeIds;
  final String? activeBorderId;
  final void Function(BadgeCatalogItem badge, bool unlocked) onTapBadge;
  final void Function(BadgeCatalogItem badge) onEquipBorder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 0) {
          return const SizedBox.shrink();
        }
        final int cols = constraints.maxWidth >= 620
            ? 3
            : (constraints.maxWidth < 305 ? 1 : 2);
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
              final unlocked = earnedBadgeIds.contains(badge.id);
              final equipped = activeBorderId == badge.border.id;
              rowChildren.add(
                Expanded(
                  child: _AchievementBadgeCard(
                    badge: badge,
                    unlocked: unlocked,
                    equipped: equipped,
                    onTap: () => onTapBadge(badge, unlocked),
                    onEquip: () => onEquipBorder(badge),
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
    required this.equipped,
    required this.onTap,
    required this.onEquip,
  });

  final BadgeCatalogItem badge;
  final bool unlocked;
  final bool equipped;
  final VoidCallback onTap;
  final VoidCallback onEquip;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rarity = badge.border.rarity;

    return BouncyTapWrapper(
      semanticLabel: '${badge.title}, bingkai ${badge.border.name}',
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: equipped
              ? AppColors.primarySoft.withValues(alpha: 0.55)
              : (unlocked ? AppColors.surfaceCard : AppColors.background),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: equipped
                ? AppColors.primary
                : (unlocked
                      ? rarity.badgeColor.withValues(alpha: 0.55)
                      : AppColors.cardBorder),
            width: equipped ? 2.1 : (unlocked ? 1.7 : 1.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProfileBorderBadgeThumbnail(
                  spec: badge.border,
                  size: 46,
                  centerIcon: badge.icon,
                  unlocked: unlocked,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: rarity.softBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          rarity.label,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: rarity.badgeColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            unlocked
                                ? Icons.verified_rounded
                                : Icons.lock_rounded,
                            size: 12,
                            color: unlocked
                                ? AppColors.primaryDark
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              unlocked ? 'Terbuka' : 'Terkunci',
                              softWrap: true,
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: unlocked
                                    ? AppColors.primaryDark
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              badge.title,
              softWrap: true,
              style: textTheme.titleMedium?.copyWith(
                fontSize: 14,
                height: 1.2,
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
                fontSize: 11.5,
                height: 1.32,
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: unlocked ? rarity.softBg : Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '🎁 ${badge.border.name}',
                softWrap: true,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 10.8,
                  fontWeight: FontWeight.w600,
                  color: unlocked ? rarity.badgeColor : AppColors.textSecondary,
                ),
              ),
            ),
            if (unlocked) ...[
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                height: 32,
                child: OutlinedButton(
                  onPressed: onEquip,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    backgroundColor: equipped
                        ? AppColors.primary
                        : Colors.white,
                    foregroundColor: equipped
                        ? Colors.white
                        : AppColors.primaryDark,
                    side: BorderSide(
                      color: equipped
                          ? AppColors.primary
                          : AppColors.primary.withValues(alpha: 0.5),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    equipped ? 'Bingkai Dipakai ✓' : 'Pasang Bingkai',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AvatarStudioShortcutCard extends StatelessWidget {
  const _AvatarStudioShortcutCard({
    required this.stars,
    required this.ownedItemCount,
    required this.unlockedBorderCount,
    required this.activeBorderLabel,
    required this.onOpenStudio,
    required this.onOpenBorders,
  });

  final int stars;
  final int ownedItemCount;
  final int unlockedBorderCount;
  final String? activeBorderLabel;
  final VoidCallback onOpenStudio;
  final VoidCallback onOpenBorders;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(15),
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
              const AvatarWithProfileBorder(
                size: 76,
                interactive: true,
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
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.starGold.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Text(
                            '⭐ $stars',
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
                    const SizedBox(height: 5),
                    Text(
                      '$ownedItemCount/${AvatarCatalog.all.length} Busana & Latar • $unlockedBorderCount/50 Bingkai Terbuka',
                      softWrap: true,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (activeBorderLabel != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Aktif: $activeBorderLabel',
                        softWrap: true,
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 11.5,
                          color: AppColors.purplePlayful,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: onOpenStudio,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.purplePlayful,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.checkroom_rounded, size: 18),
                label: const Text('Buka Avatar Studio'),
              ),
              OutlinedButton.icon(
                onPressed: onOpenBorders,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.purplePlayful,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: AppColors.purplePlayful.withValues(alpha: 0.5),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.workspace_premium_rounded, size: 18),
                label: const Text('Koleksi Bingkai'),
              ),
            ],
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
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              softWrap: true,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 13,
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
