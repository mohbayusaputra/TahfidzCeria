import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../data/models/ayah_hotspot_model.dart';
import '../../data/repositories/mushaf_repository.dart';
import '../../domain/mushaf_session_state.dart';

/// Dock kontrol Tahfidz bawah pada layar Mushaf (Fase 5A):
/// - Panah halaman RTL di area aman bottom bar
/// - Play / Pause audio ayat, Repeat Ayat (`1x`, `3x`, `5x`, `∞`) & Rentang
/// - Tombol langsung **Ustadz & Ngaji (Mic)** untuk ayat aktif mana saja!
/// - Tombol "Tandai Sudah Hafal"
class MushafTahfidzDock extends StatelessWidget {
  const MushafTahfidzDock({
    super.key,
    required this.isLandscape,
    required this.currentPage,
    required this.paperTheme,
    required this.isPlayingAudio,
    required this.isRangeLoopActive,
    required this.repeatCount,
    required this.isCurrentAyahMemorized,
    required this.onNextMushafPage,
    required this.onPrevMushafPage,
    required this.onTogglePlayPause,
    required this.onCycleRepeat,
    required this.onOpenRangeRepeatDialog,
    required this.onOpenUstadzNgajiForAyah,
    required this.onToggleMemorized,
    this.selectedHotspot,
    this.rangeStartAyah,
    this.rangeEndAyah,
  });

  final bool isLandscape;
  final int currentPage;
  final MushafPaperTheme paperTheme;
  final bool isPlayingAudio;
  final bool isRangeLoopActive;
  final AyahRepeatCount repeatCount;
  final bool isCurrentAyahMemorized;
  final VoidCallback onNextMushafPage;
  final VoidCallback onPrevMushafPage;
  final VoidCallback onTogglePlayPause;
  final VoidCallback onCycleRepeat;
  final VoidCallback onOpenRangeRepeatDialog;
  final VoidCallback onOpenUstadzNgajiForAyah;
  final VoidCallback onToggleMemorized;
  final AyahHotspot? selectedHotspot;
  final int? rangeStartAyah;
  final int? rangeEndAyah;

  @override
  Widget build(BuildContext context) {
    final isDark = paperTheme.isDark;
    final dockBg = isDark ? const Color(0xFF262938) : AppColors.surfaceCard;
    final fgColor = isDark ? Colors.white : AppColors.textPrimary;
    final subColor = isDark ? Colors.white70 : AppColors.textSecondary;
    final borderColor = isDark ? const Color(0xFF3A3F54) : AppColors.cardBorder;

    final canGoNext = currentPage < MushafRepository.juz30EndPage;
    final canGoPrev = currentPage > MushafRepository.juz30StartPage;

    final statusLabel = selectedHotspot == null
        ? 'Ketuk ayat untuk dengar murottal'
        : isRangeLoopActive
        ? '${selectedHotspot!.surahNameLatin} • Ayat $rangeStartAyah–$rangeEndAyah (Aktif: ${selectedHotspot!.ayahNumber})'
        : '${selectedHotspot!.surahNameLatin} : Ayat ${selectedHotspot!.ayahNumber}';

    if (isLandscape) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: dockBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            _SmallDockIconButton(
              icon: Icons.chevron_left_rounded,
              tooltip: 'Halaman Berikutnya (RTL)',
              enabled: canGoNext,
              isDark: isDark,
              onTap: onNextMushafPage,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                statusLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 13,
                  color: fgColor,
                ),
              ),
            ),
            _SmallDockChipButton(
              label: repeatCount.label,
              icon: Icons.repeat_rounded,
              active: repeatCount != AyahRepeatCount.once,
              isDark: isDark,
              onTap: onCycleRepeat,
            ),
            const SizedBox(width: 6),
            _SmallDockIconButton(
              icon: Icons.playlist_play_rounded,
              tooltip: 'Ulang Rentang Ayat',
              active: isRangeLoopActive,
              isDark: isDark,
              onTap: onOpenRangeRepeatDialog,
            ),
            const SizedBox(width: 6),
            _PrimaryPlayButton(
              isPlaying: isPlayingAudio,
              onTap: onTogglePlayPause,
            ),
            const SizedBox(width: 6),
            _SmallDockChipButton(
              label: 'Ngaji',
              icon: Icons.mic_rounded,
              active: true,
              customActiveColor: AppColors.coralReminder,
              isDark: isDark,
              onTap: onOpenUstadzNgajiForAyah,
            ),
            const SizedBox(width: 6),
            _SmallDockChipButton(
              label: isCurrentAyahMemorized ? 'Hafal ✓' : 'Hafal',
              icon: isCurrentAyahMemorized
                  ? Icons.verified_rounded
                  : Icons.check_circle_outline_rounded,
              active: isCurrentAyahMemorized,
              isDark: isDark,
              onTap: onToggleMemorized,
            ),
            const SizedBox(width: 6),
            _SmallDockIconButton(
              icon: Icons.chevron_right_rounded,
              tooltip: 'Halaman Sebelumnya (RTL)',
              enabled: canGoPrev,
              isDark: isDark,
              onTap: onPrevMushafPage,
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: dockBg,
        borderRadius: BorderRadius.circular(CurvedSafePadding.cardRadiusLarge),
        border: Border.all(color: borderColor, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.30 : 0.06),
            blurRadius: 14,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.graphic_eq_rounded,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      statusLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: fgColor,
                      ),
                    ),
                    Text(
                      'Ketuk "Ngaji" untuk cek Tajwid & Open Mic ayat ini!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _SmallDockChipButton(
                label: isCurrentAyahMemorized ? 'Sudah Hafal' : 'Tandai Hafal',
                icon: isCurrentAyahMemorized
                    ? Icons.verified_rounded
                    : Icons.check_circle_outline_rounded,
                active: isCurrentAyahMemorized,
                isDark: isDark,
                onTap: onToggleMemorized,
              ),
            ],
          ),
          const SizedBox(height: 8),

          LayoutBuilder(
            builder: (context, rowBox) {
              if (rowBox.maxWidth <= 0) {
                return const SizedBox.shrink();
              }
              return FittedBox(
                fit: BoxFit.scaleDown,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: rowBox.maxWidth),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _SmallDockIconButton(
                        icon: Icons.chevron_left_rounded,
                        tooltip: 'Halaman Berikutnya',
                        enabled: canGoNext,
                        isDark: isDark,
                        onTap: onNextMushafPage,
                      ),
                      const SizedBox(width: 6),
                      _SmallDockChipButton(
                        label: repeatCount.label,
                        icon: Icons.repeat_rounded,
                        active: repeatCount != AyahRepeatCount.once,
                        isDark: isDark,
                        onTap: onCycleRepeat,
                      ),
                      const SizedBox(width: 6),
                      _SmallDockIconButton(
                        icon: Icons.playlist_play_rounded,
                        tooltip: 'Ulang Rentang Ayat',
                        active: isRangeLoopActive,
                        isDark: isDark,
                        onTap: onOpenRangeRepeatDialog,
                      ),
                      const SizedBox(width: 6),
                      _PrimaryPlayButton(
                        isPlaying: isPlayingAudio,
                        onTap: onTogglePlayPause,
                      ),
                      const SizedBox(width: 6),
                      _SmallDockChipButton(
                        label: 'Ngaji',
                        icon: Icons.mic_rounded,
                        active: true,
                        customActiveColor: AppColors.coralReminder,
                        isDark: isDark,
                        onTap: onOpenUstadzNgajiForAyah,
                      ),
                      const SizedBox(width: 6),
                      _SmallDockIconButton(
                        icon: Icons.chevron_right_rounded,
                        tooltip: 'Halaman Sebelumnya',
                        enabled: canGoPrev,
                        isDark: isDark,
                        onTap: onPrevMushafPage,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PrimaryPlayButton extends StatelessWidget {
  const _PrimaryPlayButton({
    required this.isPlaying,
    required this.onTap,
  });

  final bool isPlaying;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BouncyTapWrapper(
      semanticLabel: isPlaying ? 'Jeda Murottal' : 'Putar Murottal',
      onTap: onTap,
      child: Container(
        width: 52,
        height: 48,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.accent, AppColors.streakFlame],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.28),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }
}

class _SmallDockIconButton extends StatelessWidget {
  const _SmallDockIconButton({
    required this.icon,
    required this.tooltip,
    required this.isDark,
    required this.onTap,
    this.enabled = true,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final bool isDark;
  final VoidCallback onTap;
  final bool enabled;
  final bool active;

  @override
  Widget build(BuildContext context) {
    const baseColor = AppColors.primary;
    final bg = active
        ? baseColor
        : (isDark ? const Color(0xFF32364A) : AppColors.background);
    final fg = active
        ? Colors.white
        : (isDark ? Colors.white : AppColors.textPrimary);

    return Opacity(
      opacity: enabled ? 1.0 : 0.35,
      child: BouncyTapWrapper(
        semanticLabel: tooltip,
        onTap: enabled ? onTap : null,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: active
                  ? baseColor
                  : (isDark ? const Color(0xFF434861) : AppColors.cardBorder),
              width: 1.4,
            ),
          ),
          child: Icon(icon, color: fg, size: 22),
        ),
      ),
    );
  }
}

class _SmallDockChipButton extends StatelessWidget {
  const _SmallDockChipButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.isDark,
    required this.onTap,
    this.customActiveColor,
  });

  final String label;
  final IconData icon;
  final bool active;
  final bool isDark;
  final VoidCallback onTap;
  final Color? customActiveColor;

  @override
  Widget build(BuildContext context) {
    final activeColor = customActiveColor ?? AppColors.primary;
    final bg = active
        ? activeColor
        : (isDark ? const Color(0xFF32364A) : AppColors.background);
    final fg = active
        ? Colors.white
        : (isDark ? Colors.white : AppColors.textPrimary);

    return BouncyTapWrapper(
      semanticLabel: label,
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: active
                ? activeColor
                : (isDark ? const Color(0xFF434861) : AppColors.cardBorder),
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: fg),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
