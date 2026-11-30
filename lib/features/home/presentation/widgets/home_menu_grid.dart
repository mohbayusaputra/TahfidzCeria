import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';

/// Grid kartu menu utama Beranda (Fase 5B — Anti-Truncate & Ceria):
/// Semua judul menu tampil utuh tanpa pernah terpotong menjadi 'Baca M...'
/// pada layar lengkung Oppo Reno 12 5G.
class HomeMenuGrid extends StatelessWidget {
  const HomeMenuGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    const menuItems = [
      _HomeMenuItemData(
        title: AppStrings.menuMushafTitle,
        subtitle: AppStrings.menuMushafSubtitle,
        icon: Icons.menu_book_rounded,
        route: '/mushaf',
        cardColor: AppColors.primarySoft,
        accentColor: AppColors.primaryDark,
        badgeTag: 'Juz 30',
      ),
      _HomeMenuItemData(
        title: AppStrings.menuUstadzNgajiTitle,
        subtitle: AppStrings.menuUstadzNgajiSubtitle,
        icon: Icons.record_voice_over_rounded,
        route: '/ustadz-ngaji',
        cardColor: AppColors.coralSoft,
        accentColor: AppColors.coralReminder,
        badgeTag: 'Open Mic',
      ),
      _HomeMenuItemData(
        title: AppStrings.menuDailyDuasTitle,
        subtitle: AppStrings.menuDailyDuasSubtitle,
        icon: Icons.volunteer_activism_rounded,
        route: '/daily-duas',
        cardColor: AppColors.accentSoft,
        accentColor: AppColors.accentDark,
        badgeTag: '100 Doa',
      ),
      _HomeMenuItemData(
        title: AppStrings.menuQiblaTitle,
        subtitle: AppStrings.menuQiblaSubtitle,
        icon: Icons.explore_rounded,
        route: '/qibla',
        cardColor: Color(0xFFE3F2FD),
        accentColor: Color(0xFF1D4ED8),
        badgeTag: 'Akurat',
      ),
      _HomeMenuItemData(
        title: AppStrings.menuGamesTitle,
        subtitle: AppStrings.menuGamesSubtitle,
        icon: Icons.extension_rounded,
        route: '/games',
        cardColor: AppColors.secondarySoft,
        accentColor: Color(0xFFD97706),
        badgeTag: 'Harian',
      ),
      _HomeMenuItemData(
        title: AppStrings.menuRewardsTitle,
        subtitle: AppStrings.menuRewardsSubtitle,
        icon: Icons.workspace_premium_rounded,
        route: '/gamification',
        cardColor: AppColors.purpleSoft,
        accentColor: AppColors.purplePlayful,
        badgeTag: 'Hadiah',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Petualangan Hafalan & Ibadahmu',
          style: textTheme.headlineMedium?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth <= 0) {
              return const SizedBox.shrink();
            }
            final crossAxisCount = constraints.maxWidth >= 620 ? 3 : 2;
            const spacing = 12.0;
            final totalSpacing = spacing * (crossAxisCount - 1);
            final rawWidth =
                (constraints.maxWidth - totalSpacing) / crossAxisCount;
            final itemWidth = rawWidth > 0 ? rawWidth : constraints.maxWidth;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: menuItems.map((item) {
                return SizedBox(
                  width: itemWidth,
                  child: _HomeMenuCard(item: item),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 14),
        // Kartu lebar untuk Pengingat Murajaah Ceria
        BouncyTapWrapper(
          semanticLabel: AppStrings.menuReminderTitle,
          onTap: () => context.push('/reminder'),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFEFF2), Color(0xFFFFF8F2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(
                CurvedSafePadding.cardRadiusLarge,
              ),
              border: Border.all(
                color: AppColors.coralReminder.withValues(alpha: 0.35),
                width: 1.8,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.coralReminder,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.menuReminderTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 17,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.menuReminderSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: AppColors.textPrimary.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: AppColors.coralReminder,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeMenuItemData {
  const _HomeMenuItemData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    required this.cardColor,
    required this.accentColor,
    required this.badgeTag,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final Color cardColor;
  final Color accentColor;
  final String badgeTag;
}

class _HomeMenuCard extends StatelessWidget {
  const _HomeMenuCard({required this.item});

  final _HomeMenuItemData item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BouncyTapWrapper(
      semanticLabel: '${item.title} - ${item.subtitle}',
      onTap: () => context.push(item.route),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(
            CurvedSafePadding.cardRadiusLarge,
          ),
          border: Border.all(
            color: item.accentColor.withValues(alpha: 0.28),
            width: 1.7,
          ),
          boxShadow: [
            BoxShadow(
              color: item.accentColor.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: item.cardColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(item.icon, color: item.accentColor, size: 26),
                ),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: item.cardColor.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.badgeTag,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: item.accentColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleLarge?.copyWith(
                fontSize: 16.5,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 12.5,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
