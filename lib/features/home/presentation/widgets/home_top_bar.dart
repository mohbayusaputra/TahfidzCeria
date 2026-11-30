import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../gamification/providers/gamification_provider.dart';
import '../../providers/home_profile_provider.dart';

/// Header Beranda ramah anak (Fase 5B — Anti-Truncate):
/// Menampilkan avatar 3D/ikon aktif, nama panggilan anak utuh tanpa terpotong
/// ('Muha...'), serta tombol ikon Mode Orang Tua yang ringkas.
class HomeTopBar extends ConsumerWidget {
  const HomeTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(homeProfileProvider);
    final presetIdx = profile.avatarEmojiIndex % kKidAvatarPresets.length;
    final preset = kKidAvatarPresets[presetIdx];
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: BouncyTapWrapper(
            semanticLabel: 'Ubah nama panggilan dan avatar anak',
            onTap: () => _showEditProfileSheet(context, ref),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.18),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: presetIdx == 0
                        ? Image.asset(
                            'assets/images/mascot_sahabat_tahfidz.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => ColoredBox(
                              color: preset.backgroundColor,
                              child: Icon(
                                preset.icon,
                                color: preset.iconColor,
                                size: 28,
                              ),
                            ),
                          )
                        : ColoredBox(
                            color: preset.backgroundColor,
                            child: Icon(
                              preset.icon,
                              color: preset.iconColor,
                              size: 28,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppStrings.greetingPrefix,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              '${profile.nickname}!',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.headlineMedium?.copyWith(
                                fontSize: 20,
                                height: 1.15,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.edit_rounded,
                              size: 14,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        BouncyTapWrapper(
          semanticLabel: AppStrings.parentModeTooltip,
          onTap: () => context.push('/parent-mode'),
          child: Tooltip(
            message: AppStrings.parentModeTooltip,
            child: Container(
              width: CurvedSafePadding.minTouchTarget,
              height: CurvedSafePadding.minTouchTarget,
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.cardBorder, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.lock_person_rounded,
                size: 22,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showEditProfileSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final current = ref.read(homeProfileProvider);
    final unlockedIds = ref.read(gamificationProvider).unlockedAvatarIds;
    final controller = TextEditingController(text: current.nickname);
    int selectedIndex = current.avatarEmojiIndex;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final textTheme = Theme.of(context).textTheme;
            return AlertDialog(
              backgroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  CurvedSafePadding.cardRadiusLarge,
                ),
              ),
              title: Text('Profil Hafidz Cilik', style: textTheme.titleLarge),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pilih Avatar yang Sudah Terbuka:',
                      style: textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: List.generate(kKidAvatarPresets.length, (i) {
                        final item = kKidAvatarPresets[i];
                        final isUnlocked = unlockedIds.contains(item.id);
                        final isSelected = i == selectedIndex;
                        return GestureDetector(
                          onTap: isUnlocked
                              ? () => setModalState(() => selectedIndex = i)
                              : null,
                          child: Opacity(
                            opacity: isUnlocked ? 1.0 : 0.35,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: item.backgroundColor,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : Colors.transparent,
                                      width: 3,
                                    ),
                                  ),
                                  child: i == 0
                                      ? ClipOval(
                                          child: Image.asset(
                                            'assets/images/mascot_sahabat_tahfidz.png',
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) => Icon(
                                              item.icon,
                                              color: item.iconColor,
                                            ),
                                          ),
                                        )
                                      : Icon(item.icon, color: item.iconColor),
                                ),
                                if (!isUnlocked)
                                  const Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Icon(
                                      Icons.lock_rounded,
                                      size: 16,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    Text('Nama Panggilan:', style: textTheme.bodyLarge),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller,
                      maxLength: 24,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surfaceCard,
                        hintText: 'Contoh: Muhammad / Aisyah',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    ref.read(homeProfileProvider.notifier).updateProfile(
                          nickname: controller.text,
                          avatarEmojiIndex: selectedIndex,
                        );
                    Navigator.of(dialogContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
    controller.dispose();
  }
}
