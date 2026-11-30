import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_colors.dart';
import '../constants/curved_safe_padding.dart';
import 'bouncy_tap_wrapper.dart';

class _NavTabSpec {
  const _NavTabSpec({
    required this.label,
    required this.semanticLabel,
    required this.route,
    required this.icon,
    required this.activeIcon,
    required this.activeColor,
    required this.softBg,
  });

  final String label;
  final String semanticLabel;
  final String route;
  final IconData icon;
  final IconData activeIcon;
  final Color activeColor;
  final Color softBg;
}

/// Bottom Navigation Bar modern, ceria, dan aman untuk layar lengkung (Fase 5B).
class CeriaBottomNavBar extends StatelessWidget {
  const CeriaBottomNavBar({
    super.key,
    required this.currentIndex,
    this.showGamesBadge = false,
  });

  final int currentIndex;
  final bool showGamesBadge;

  static const List<_NavTabSpec> _tabs = [
    _NavTabSpec(
      label: 'Beranda',
      semanticLabel: 'Tab Beranda',
      route: '/',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      activeColor: AppColors.primaryDark,
      softBg: AppColors.primarySoft,
    ),
    _NavTabSpec(
      label: 'Mushaf',
      semanticLabel: 'Tab Mushaf Juz 30',
      route: '/mushaf',
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
      activeColor: Color(0xFF0D9488),
      softBg: Color(0xFFDFF7F4),
    ),
    _NavTabSpec(
      label: 'Doa',
      semanticLabel: 'Tab 100 Doa Harian',
      route: '/daily-duas',
      icon: Icons.volunteer_activism_outlined,
      activeIcon: Icons.volunteer_activism_rounded,
      activeColor: AppColors.accentDark,
      softBg: AppColors.accentSoft,
    ),
    _NavTabSpec(
      label: 'Games',
      semanticLabel: 'Tab Mini-Games dan Tantangan Harian',
      route: '/games',
      icon: Icons.extension_outlined,
      activeIcon: Icons.extension_rounded,
      activeColor: Color(0xFFD97706),
      softBg: AppColors.secondarySoft,
    ),
    _NavTabSpec(
      label: 'Kiblat',
      semanticLabel: 'Tab Kiblat dan Profil Anak',
      route: '/kiblat-profil',
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
      activeColor: AppColors.purplePlayful,
      softBg: AppColors.purpleSoft,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        bottom: true,
        left: true,
        right: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            CurvedSafePadding.horizontalMin,
            6,
            CurvedSafePadding.horizontalMin,
            8,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth <= 0) {
                  return const SizedBox.shrink();
                }
                return Row(
                  children: List.generate(_tabs.length, (index) {
                    final tab = _tabs[index];
                    final isSelected = index == currentIndex;
                    final hasDot = index == 3 && showGamesBadge;

                    return Expanded(
                      child: BouncyTapWrapper(
                        semanticLabel: tab.semanticLabel,
                        onTap: () {
                          if (!isSelected) {
                            context.go(tab.route);
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          constraints: const BoxConstraints(minHeight: 52),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? tab.softBg : Colors.transparent,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    isSelected ? tab.activeIcon : tab.icon,
                                    size: isSelected ? 24 : 22,
                                    color: isSelected
                                        ? tab.activeColor
                                        : AppColors.textSecondary,
                                  ),
                                  if (hasDot)
                                    Positioned(
                                      top: -2,
                                      right: -4,
                                      child: Container(
                                        width: 9,
                                        height: 9,
                                        decoration: BoxDecoration(
                                          color: AppColors.coralReminder,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 1.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  tab.label,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 11.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? tab.activeColor
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
