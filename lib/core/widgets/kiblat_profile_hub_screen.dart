import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_colors.dart';
import '../../features/gamification/presentation/screens/gamification_screen.dart';
import '../../features/gamification/providers/gamification_provider.dart';
import '../../features/home/providers/home_profile_provider.dart';
import '../../features/qibla/presentation/screens/qibla_compass_screen.dart';
import 'bouncy_tap_wrapper.dart';
import 'curved_safe_scaffold.dart';

/// Hub Tab ke-5 Bottom Navigation Bar: menggabungkan akses cepat ke
/// **Kompas Kiblat** serta **Profil Hafidz, Koleksi Avatar & Lencana**!
class KiblatProfileHubScreen extends ConsumerStatefulWidget {
  const KiblatProfileHubScreen({super.key, this.initialSubTab = 0});

  final int initialSubTab;

  @override
  ConsumerState<KiblatProfileHubScreen> createState() =>
      _KiblatProfileHubScreenState();
}

class _KiblatProfileHubScreenState
    extends ConsumerState<KiblatProfileHubScreen> {
  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialSubTab.clamp(0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(homeProfileProvider);
    final gamif = ref.watch(gamificationProvider);
    final preset =
        kKidAvatarPresets[profile.avatarEmojiIndex % kKidAvatarPresets.length];
    final textTheme = Theme.of(context).textTheme;

    return CurvedSafeScaffold(
      verticalPadding: 10,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kartu Profil Anak Ringkas + Switcher Kiblat / Koleksi Profil
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEAFBF8), Color(0xFFFFF5E4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
                width: 1.6,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          preset.imageAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => ColoredBox(
                            color: preset.backgroundColor,
                            child: Icon(
                              preset.icon,
                              color: preset.iconColor,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.nickname,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleLarge,
                          ),
                          Text(
                            '🔥 ${gamif.streakDays} Hari • ⭐ ${gamif.stars} • 🪙 ${gamif.coins}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    BouncyTapWrapper(
                      semanticLabel: 'Pengingat Murajaah Ceria',
                      onTap: () => context.push('/reminder'),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: const Icon(
                          Icons.notifications_active_rounded,
                          color: AppColors.coralReminder,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SubTabPill(
                          label: 'Kompas Kiblat',
                          icon: Icons.explore_rounded,
                          selected: _selectedTab == 0,
                          activeColor: AppColors.primaryDark,
                          onTap: () => setState(() => _selectedTab = 0),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _SubTabPill(
                          label: 'Profil & Hadiah',
                          icon: Icons.workspace_premium_rounded,
                          selected: _selectedTab == 1,
                          activeColor: AppColors.purplePlayful,
                          onTap: () => setState(() => _selectedTab = 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              removeLeft: true,
              removeRight: true,
              child: _selectedTab == 0
                  ? const QiblaCompassScreen(embeddedInHub: true)
                  : const GamificationScreen(embeddedInHub: true),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubTabPill extends StatelessWidget {
  const _SubTabPill({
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
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
