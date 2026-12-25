import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../gamification/providers/gamification_provider.dart';
import '../../domain/avatar_catalog.dart';
import '../../providers/avatar_provider.dart';
import '../painters/avatar_painter.dart';
import '../widgets/animated_muslim_avatar.dart';

/// Avatar Studio / Toko Avatar: preview live + Mix & Match 6 kategori.
class AvatarStudioScreen extends ConsumerStatefulWidget {
  const AvatarStudioScreen({super.key});

  @override
  ConsumerState<AvatarStudioScreen> createState() => _AvatarStudioScreenState();
}

class _AvatarStudioScreenState extends ConsumerState<AvatarStudioScreen> {
  AvatarCategory _category = AvatarCategory.skin;

  /// Item terkunci yang sedang dicoba (try-on) per kategori.
  final Map<AvatarCategory, AvatarItem> _tryOn = {};
  int _celebrate = 0;

  AvatarConfig _apply(AvatarConfig c, AvatarItem item) {
    return switch (item.category) {
      AvatarCategory.skin => c.copyWith(skinId: item.id),
      AvatarCategory.base => c.copyWith(expressionId: item.id),
      AvatarCategory.headwear => c.copyWith(headwearId: item.id),
      AvatarCategory.outfit => c.copyWith(outfitId: item.id),
      AvatarCategory.accessory => c.copyWith(accessoryId: item.id),
      AvatarCategory.background => c.copyWith(backgroundId: item.id),
    };
  }

  AvatarConfig _previewConfig(AvatarConfig base) {
    var c = base;
    for (final item in _tryOn.values) {
      if (item.gender != null && item.gender != c.gender) continue;
      c = _apply(c, item);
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
    final stars = ref.watch(gamificationProvider).stars;
    final preview = _previewConfig(st.config);
    final pending = _tryOn[_category];
    final textTheme = Theme.of(context).textTheme;

    return CurvedSafeScaffold(
      verticalPadding: 8,
      body: LayoutBuilder(
        builder: (context, box) {
          final previewSize = (box.maxHeight * 0.32).clamp(130.0, 250.0);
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
                    child: Text('Avatar Studio', style: textTheme.headlineMedium),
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
                child: AnimatedMuslimAvatar(
                  config: preview,
                  size: previewSize,
                  frame: AvatarFrame.rounded,
                  celebrateTrigger: _celebrate,
                ),
              ),
              Text(
                'Ketuk avatar untuk melihat dia melompat!',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: AvatarCategory.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final c = AvatarCategory.values[i];
                    final sel = c == _category;
                    return BouncyTapWrapper(
                      semanticLabel: 'Kategori ${c.label}',
                      onTap: () => setState(() => _category = c),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.primary : AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: sel ? AppColors.primaryDark : AppColors.cardBorder,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              c.icon,
                              size: 18,
                              color: sel ? Colors.white : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              c.label,
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                                color: sel ? Colors.white : AppColors.textPrimary,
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
              Expanded(child: _buildGrid(st, preview)),
              if (pending != null && !st.owns(pending))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SizedBox(
                    height: 52,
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
            ],
          );
        },
      ),
    );
  }

  Widget _buildGrid(AvatarState st, AvatarConfig preview) {
    final items = AvatarCatalog.itemsOf(_category, gender: st.config.gender);
    final notifier = ref.read(avatarProvider.notifier);

    return CustomScrollView(
      slivers: [
        if (_category == AvatarCategory.base)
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
                            g == AvatarGender.boy ? '👦 Anak Laki-laki' : '🧕 Anak Perempuan',
                          ),
                        ),
                        selected: st.config.gender == g,
                        onSelected: (_) {
                          notifier.setGender(g);
                          setState(() => _tryOn.remove(AvatarCategory.headwear));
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
            maxCrossAxisExtent: 130,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.78,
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
