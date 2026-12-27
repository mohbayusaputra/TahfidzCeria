import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../avatar/domain/avatar_catalog.dart';
import '../../../avatar/presentation/widgets/profile_border_avatar.dart';
import '../../../avatar/providers/avatar_provider.dart';
import '../../providers/home_profile_provider.dart';

/// Header Beranda ramah anak (Fase 5B — Anti-Truncate):
/// Menampilkan `AnimatedMuslimAvatar` aktif lengkap dengan border aktif,
/// nama panggilan anak utuh tanpa terpotong, serta tombol Mode Orang Tua.
class HomeTopBar extends ConsumerWidget {
  const HomeTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(homeProfileProvider);
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: BouncyTapWrapper(
            semanticLabel: 'Ubah nama panggilan dan buka profil Hafidz Cilik',
            onTap: () => _showEditProfileDialog(context, ref),
            child: Row(
              children: [
                BouncyTapWrapper(
                  semanticLabel: 'Buka Avatar Studio',
                  onTap: () => context.push('/avatar-studio'),
                  child: const AvatarWithProfileBorder(
                    size: 56,
                    interactive: false,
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
                        softWrap: true,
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
                              softWrap: true,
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

  Future<void> _showEditProfileDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final current = ref.read(homeProfileProvider);
    final controller = TextEditingController(text: current.nickname);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Consumer(
          builder: (context, dialogRef, _) {
            final avatarCfg = dialogRef.watch(
              avatarProvider.select((s) => s.config),
            );
            final borderColors = AvatarCatalog.activeBorderColorsFor(avatarCfg);
            final borderLabel = AvatarCatalog.activeBorderLabelFor(avatarCfg);
            final textTheme = Theme.of(context).textTheme;

            return ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                final trimmedName = value.text.trim();
                final canSave = trimmedName.isNotEmpty;

                return AlertDialog(
                  backgroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      CurvedSafePadding.cardRadiusLarge,
                    ),
                  ),
                  title: Text(
                    'Profil Hafidz Cilik',
                    textAlign: TextAlign.center,
                    style: textTheme.titleLarge,
                  ),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(
                          child: AvatarWithProfileBorder(
                            size: 108,
                            interactive: true,
                          ),
                        ),
                        if (borderLabel != null) ...[
                          const SizedBox(height: 10),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: borderColors.first.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: borderColors.first.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    size: 14,
                                    color: borderColors.first,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      borderLabel,
                                      softWrap: true,
                                      style: const TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          canSave
                              ? 'Assalamu\'alaikum, $trimmedName!'
                              : 'Ketuk avatar untuk melihat dia melompat!',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () {
                            if (canSave) {
                              ref
                                  .read(homeProfileProvider.notifier)
                                  .updateProfile(nickname: trimmedName);
                            }
                            Navigator.of(dialogContext).pop();
                            context.push('/avatar-studio');
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.purplePlayful,
                            backgroundColor: AppColors.purpleSoft.withValues(
                              alpha: 0.55,
                            ),
                            side: BorderSide(
                              color: AppColors.purplePlayful.withValues(
                                alpha: 0.55,
                              ),
                              width: 1.5,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(Icons.checkroom_rounded, size: 19),
                          label: const Text(
                            'Buka Avatar Studio',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text('Nama Panggilan:', style: textTheme.bodyLarge),
                        const SizedBox(height: 8),
                        TextField(
                          controller: controller,
                          maxLength: 24,
                          textCapitalization: TextCapitalization.words,
                          onSubmitted: (_) {
                            if (!canSave) return;
                            ref
                                .read(homeProfileProvider.notifier)
                                .updateProfile(nickname: trimmedName);
                            Navigator.of(dialogContext).pop();
                          },
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.surfaceCard,
                            hintText: 'Contoh: Muhammad / Aisyah',
                            prefixIcon: const Icon(
                              Icons.person_rounded,
                              color: AppColors.primaryDark,
                            ),
                            suffixIcon: value.text.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Hapus teks',
                                    onPressed: controller.clear,
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                    ),
                                  )
                                : null,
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
                      onPressed: canSave
                          ? () {
                              ref
                                  .read(homeProfileProvider.notifier)
                                  .updateProfile(nickname: trimmedName);
                              Navigator.of(dialogContext).pop();
                            }
                          : null,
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
      },
    );
    controller.dispose();
  }
}
