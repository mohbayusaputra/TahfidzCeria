import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../gamification/domain/reward_catalog.dart';
import '../../../gamification/providers/gamification_provider.dart';
import '../../domain/avatar_catalog.dart';
import '../../providers/avatar_provider.dart';
import '../painters/avatar_painter.dart';
import '../widgets/profile_border_avatar.dart';

enum _BorderFilter { all, unlocked, common, rare, epic, legendary }

/// Avatar Studio / Toko Avatar Vector:
/// Preview live + Mix & Match 6 kategori kustomisasi + Tab **Bingkai Profil** (50 Border Pencapaian).
class AvatarStudioScreen extends ConsumerStatefulWidget {
  const AvatarStudioScreen({
    super.key,
    this.initialCategory = AvatarCategory.skin,
  });

  final AvatarCategory initialCategory;

  @override
  ConsumerState<AvatarStudioScreen> createState() => _AvatarStudioScreenState();
}

class _AvatarStudioScreenState extends ConsumerState<AvatarStudioScreen> {
  late AvatarCategory _category;
  _BorderFilter _borderFilter = _BorderFilter.all;

  /// Item terkunci yang sedang dicoba (try-on) per kategori.
  final Map<AvatarCategory, AvatarItem> _tryOn = {};
  BadgeCatalogItem? _tryOnLockedBadgeBorder;
  int _celebrate = 0;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  AvatarConfig _apply(AvatarConfig c, AvatarItem item) {
    return switch (item.category) {
      AvatarCategory.skin => c.copyWith(skinId: item.id),
      AvatarCategory.base => c.copyWith(expressionId: item.id),
      AvatarCategory.headwear => c.copyWith(headwearId: item.id),
      AvatarCategory.outfit => c.copyWith(outfitId: item.id),
      AvatarCategory.accessory => c.copyWith(accessoryId: item.id),
      AvatarCategory.background => c.copyWith(backgroundId: item.id),
      AvatarCategory.border => c,
    };
  }

  AvatarConfig _previewConfig(AvatarConfig base) {
    var c = base;
    for (final item in _tryOn.values) {
      if (item.gender != null && item.gender != c.gender) continue;
      c = _apply(c, item);
    }
    if (_tryOnLockedBadgeBorder != null) {
      c = c.copyWith(borderId: _tryOnLockedBadgeBorder!.border.id);
    }
    return c;
  }

  void _onItemTap(AvatarState st, AvatarItem item) {
    final notifier = ref.read(avatarProvider.notifier);
    if (st.owns(item)) {
      notifier.equip(item);
      setState(() {
        _tryOn.remove(item.category);
        _celebrate++;
      });
    } else {
      setState(() => _tryOn[item.category] = item);
    }
  }

  void _onBorderTap(BadgeCatalogItem? badge, bool isUnlocked) {
    final notifier = ref.read(avatarProvider.notifier);
    if (badge == null) {
      notifier.equipBorder(null);
      setState(() {
        _tryOnLockedBadgeBorder = null;
        _celebrate++;
      });
      return;
    }
    if (isUnlocked) {
      notifier.equipBorder(badge.border.id);
      setState(() {
        _tryOnLockedBadgeBorder = null;
        _celebrate++;
      });
    } else {
      setState(() => _tryOnLockedBadgeBorder = badge);
    }
  }

  Future<void> _confirmBuy(AvatarItem item) async {
    final stars = ref.read(gamificationProvider).stars;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Beli item ini?'),
        content: Text(
          '${item.name}\nHarga ${item.price} ⭐ (saldo kamu $stars ⭐)',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Beli ${item.price} ⭐'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final bought = ref.read(avatarProvider.notifier).buy(item);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    if (bought) {
      setState(() {
        _tryOn.remove(item.category);
        _celebrate++;
      });
      messenger.showSnackBar(
        SnackBar(content: Text('Barakallah! ${item.name} berhasil dibeli ✨')),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Bintang belum cukup. Yuk main kuis atau murajaah!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(avatarProvider);
    final gamif = ref.watch(gamificationProvider);
    final stars = gamif.stars;
    final earnedBadges = gamif.earnedBadgeIds;
    final preview = _previewConfig(st.config);
    final pending = _category == AvatarCategory.border
        ? null
        : _tryOn[_category];
    final textTheme = Theme.of(context).textTheme;

    return CurvedSafeScaffold(
      verticalPadding: 8,
      body: LayoutBuilder(
        builder: (context, box) {
          final previewSize = (box.maxHeight * 0.28).clamp(118.0, 215.0);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  BouncyTapWrapper(
                    semanticLabel: 'Kembali',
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
                        border: Border.all(
                          color: AppColors.cardBorder,
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(Icons.arrow_back_rounded),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Avatar Studio',
                      style: textTheme.headlineMedium,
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
                      border: Border.all(color: AppColors.secondary, width: 1.5),
                    ),
                    child: Text(
                      '⭐ $stars',
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: AppColors.accentDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Center(
                child: AvatarWithProfileBorder(
                  configOverride: preview,
                  size: previewSize,
                  interactive: true,
                  celebrateTrigger: _celebrate,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AvatarCatalog.activeBorderLabelFor(preview) ??
                    'Ketuk avatar untuk melihat dia melompat!',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 12,
                  fontWeight: preview.borderId != null ? FontWeight.w700 : null,
                  color: preview.borderId != null
                      ? AppColors.primaryDark
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: AvatarCategory.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final c = AvatarCategory.values[i];
                    final sel = c == _category;
                    return BouncyTapWrapper(
                      semanticLabel: 'Kategori ${c.label}',
                      onTap: () => setState(() {
                        _category = c;
                        if (c != AvatarCategory.border) {
                          _tryOnLockedBadgeBorder = null;
                        }
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.primary : AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: sel
                                ? AppColors.primaryDark
                                : AppColors.cardBorder,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              c.icon,
                              size: 17,
                              color: sel
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              c.label,
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: sel
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _category == AvatarCategory.border
                    ? _buildBorderGrid(st, earnedBadges)
                    : _buildItemGrid(st, preview),
              ),
              if (pending != null && !st.owns(pending))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => _confirmBuy(pending),
                      icon: const Icon(Icons.shopping_bag_rounded),
                      label: Text(
                        'Beli ${pending.name} • ${pending.price} ⭐',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              if (_category == AvatarCategory.border &&
                  _tryOnLockedBadgeBorder != null)
                _LockedBorderRequirementBar(badge: _tryOnLockedBadgeBorder!),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBorderGrid(AvatarState st, Set<String> earnedBadgeIds) {
    final filtered = RewardCatalog.badges.where((b) {
      final unlocked = earnedBadgeIds.contains(b.id);
      return switch (_borderFilter) {
        _BorderFilter.all => true,
        _BorderFilter.unlocked => unlocked,
        _BorderFilter.common => b.border.rarity == BorderRarity.common,
        _BorderFilter.rare => b.border.rarity == BorderRarity.rare,
        _BorderFilter.epic => b.border.rarity == BorderRarity.epic,
        _BorderFilter.legendary => b.border.rarity == BorderRarity.legendary,
      };
    }).toList();

    final filterEntries = <(_BorderFilter, String)>[
      (_BorderFilter.all, 'Semua (50)'),
      (_BorderFilter.unlocked, 'Terbuka (${earnedBadgeIds.length})'),
      (_BorderFilter.common, 'Common'),
      (_BorderFilter.rare, 'Rare'),
      (_BorderFilter.epic, 'Epic ✨'),
      (_BorderFilter.legendary, 'Legendary 👑'),
    ];

    final showDefaultTile =
        _borderFilter == _BorderFilter.all ||
        _borderFilter == _BorderFilter.unlocked;
    final totalTiles = filtered.length + (showDefaultTile ? 1 : 0);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final entry in filterEntries)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(entry.$2),
                        selected: _borderFilter == entry.$1,
                        selectedColor: AppColors.purplePlayful,
                        labelStyle: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12,
                          color: _borderFilter == entry.$1
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                        onSelected: (_) =>
                            setState(() => _borderFilter = entry.$1),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (totalTiles == 0)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                'Belum ada bingkai pada filter ini.\nSelesaikan misi hafalan & kuis untuk membuka bingkai baru!',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 145,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.72,
            ),
            delegate: SliverChildBuilderDelegate((context, idx) {
              if (showDefaultTile && idx == 0) {
                final equipped = st.config.borderId == null;
                return _DefaultBorderTile(
                  equipped: equipped,
                  onTap: () => _onBorderTap(null, true),
                );
              }
              final badge = filtered[showDefaultTile ? idx - 1 : idx];
              final unlocked = earnedBadgeIds.contains(badge.id);
              final equipped = st.config.borderId == badge.border.id;
              final tryingOn = _tryOnLockedBadgeBorder?.id == badge.id;
              return _BorderTile(
                badge: badge,
                unlocked: unlocked,
                equipped: equipped,
                selected: tryingOn,
                onTap: () => _onBorderTap(badge, unlocked),
              );
            }, childCount: totalTiles),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
      ],
    );
  }

  Widget _buildItemGrid(AvatarState st, AvatarConfig preview) {
    final items = AvatarCatalog.itemsOf(_category, gender: st.config.gender);
    final notifier = ref.read(avatarProvider.notifier);

    return CustomScrollView(
      slivers: [
        if (_category == AvatarCategory.base ||
            _category == AvatarCategory.headwear)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  for (final g in AvatarGender.values) ...[
                    Expanded(
                      child: ChoiceChip(
                        label: Center(
                          child: Text(
                            g == AvatarGender.boy
                                ? '👦 Anak Laki-laki'
                                : '🧕 Anak Perempuan',
                          ),
                        ),
                        selected: st.config.gender == g,
                        onSelected: (_) {
                          notifier.setGender(g);
                          setState(
                            () => _tryOn.remove(AvatarCategory.headwear),
                          );
                        },
                      ),
                    ),
                    if (g == AvatarGender.boy) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
        SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 132,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.76,
          ),
          delegate: SliverChildBuilderDelegate((context, i) {
            final item = items[i];
            final owned = st.owns(item);
            final equipped = st.config.idFor(item.category) == item.id;
            final tryingOn = _tryOn[item.category]?.id == item.id;
            return _ItemTile(
              item: item,
              thumbConfig: _apply(preview, item),
              owned: owned,
              equipped: equipped,
              selected: tryingOn,
              onTap: () => _onItemTap(st, item),
            );
          }, childCount: items.length),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
      ],
    );
  }
}

class _LockedBorderRequirementBar extends StatelessWidget {
  const _LockedBorderRequirementBar({required this.badge});

  final BadgeCatalogItem badge;

  @override
  Widget build(BuildContext context) {
    final rarity = badge.border.rarity;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: rarity.softBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: rarity.badgeColor.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.lock_rounded, size: 20, color: rarity.badgeColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${badge.border.name} • ${rarity.label}',
                    softWrap: true,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: rarity.badgeColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Syarat Buka (${badge.title}): ${badge.subtitle}',
                    softWrap: true,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DefaultBorderTile extends StatelessWidget {
  const _DefaultBorderTile({required this.equipped, required this.onTap});

  final bool equipped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BouncyTapWrapper(
      semanticLabel: 'Cincin Standar',
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: equipped ? AppColors.primarySoft : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: equipped ? AppColors.primary : AppColors.cardBorder,
            width: equipped ? 2.2 : 1.4,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Center(
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 3.5),
                    color: Colors.white,
                  ),
                  child: const Icon(
                    Icons.panorama_fish_eye_rounded,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Cincin Standar',
              maxLines: 2,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              equipped ? 'Dipakai ✓' : 'Gratis',
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: equipped
                    ? AppColors.primaryDark
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BorderTile extends StatelessWidget {
  const _BorderTile({
    required this.badge,
    required this.unlocked,
    required this.equipped,
    required this.selected,
    required this.onTap,
  });

  final BadgeCatalogItem badge;
  final bool unlocked;
  final bool equipped;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spec = badge.border;
    final rarity = spec.rarity;
    final status = equipped
        ? 'Dipakai ✓'
        : unlocked
        ? 'Terbuka'
        : 'Terkunci';

    return BouncyTapWrapper(
      semanticLabel: '${spec.name}, ${rarity.label}, $status',
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: equipped ? AppColors.primarySoft : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? rarity.badgeColor
                : equipped
                ? AppColors.primary
                : AppColors.cardBorder,
            width: selected || equipped ? 2.2 : 1.3,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
            Expanded(
              child: Center(
                child: ProfileBorderBadgeThumbnail(
                  spec: spec,
                  size: 56,
                  centerIcon: badge.icon,
                  unlocked: unlocked,
                ),
              ),
            ),
            Text(
              spec.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 11,
                height: 1.15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              status,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: equipped
                    ? AppColors.primaryDark
                    : unlocked
                    ? rarity.badgeColor
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.item,
    required this.thumbConfig,
    required this.owned,
    required this.equipped,
    required this.selected,
    required this.onTap,
  });

  final AvatarItem item;
  final AvatarConfig thumbConfig;
  final bool owned;
  final bool equipped;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = equipped
        ? 'Dipakai'
        : owned
        ? 'Dimiliki'
        : '${item.price} ⭐';
    final statusColor = equipped
        ? AppColors.primaryDark
        : owned
        ? AppColors.textSecondary
        : AppColors.accentDark;
    final isBg = item.category == AvatarCategory.background;

    return BouncyTapWrapper(
      semanticLabel: '${item.name}, $status',
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: equipped ? AppColors.primarySoft : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? AppColors.accent
                : equipped
                ? AppColors.primary
                : AppColors.cardBorder,
            width: selected || equipped ? 2.2 : 1.4,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  LayoutBuilder(
                    builder: (context, c) {
                      final d = c.biggest.shortestSide;
                      if (item.category == AvatarCategory.skin) {
                        return Container(
                          width: d * 0.7,
                          height: d * 0.7,
                          decoration: BoxDecoration(
                            color: item.colors[0],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF3A2E52),
                              width: 1.6,
                            ),
                          ),
                        );
                      }
                      return RepaintBoundary(
                        child: CustomPaint(
                          size: Size.square(d),
                          painter: AvatarPainter(
                            config: thumbConfig,
                            frame: AvatarFrame.rounded,
                            showBackground: isBg,
                          ),
                        ),
                      );
                    },
                  ),
                  if (!owned)
                    Positioned(
                      top: 2,
                      right: 2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 11.5,
                height: 1.1,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              status,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
