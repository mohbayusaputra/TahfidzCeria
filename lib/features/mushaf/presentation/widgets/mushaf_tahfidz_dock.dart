import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../data/models/ayah_hotspot_model.dart';
import '../../data/repositories/mushaf_repository.dart';
import '../../domain/mushaf_session_state.dart';

/// Dock kontrol Tahfidz bawah yang ringkas (Compact Mode):
/// Memastikan seluruh tombol (Navigasi RTL, Repeat, Play Ustadz, Ngaji Mic,
/// dan Tandai Hafal) mudah dijangkau anak tanpa memakan ruang kanvas Mushaf.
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
    final borderColor = isDark ? const Color(0xFF3A3F54) : AppColors.cardBorder;

    final canGoNext = currentPage < MushafRepository.maxMushafPage;
    final canGoPrev = currentPage > MushafRepository.minMushafPage;

    final statusLabel = selectedHotspot == null
        ? 'Ketuk ayat untuk dengar Ustadz'
        : isRangeLoopActive
        ? '${selectedHotspot!.surahNameLatin} • Ayat $rangeStartAyah–$rangeEndAyah (Aktif: ${selectedHotspot!.ayahNumber})'
        : '${selectedHotspot!.surahNameLatin} : Ayat ${selectedHotspot!.ayahNumber}';

    if (isLandscape) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: dockBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.3),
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
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  statusLabel,
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12.5,
                    color: fgColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            _SmallDockChipButton(
              label: repeatCount.label,
              icon: Icons.repeat_rounded,
              active: repeatCount != AyahRepeatCount.once,
              isDark: isDark,
              onTap: onCycleRepeat,
            ),
            const SizedBox(width: 5),
            _SmallDockIconButton(
              icon: Icons.playlist_play_rounded,
              tooltip: 'Ulang Rentang Ayat',
              active: isRangeLoopActive,
              isDark: isDark,
              onTap: onOpenRangeRepeatDialog,
            ),
            const SizedBox(width: 5),
            _PrimaryPlayButton(
              isPlaying: isPlayingAudio,
              onTap: onTogglePlayPause,
            ),
            const SizedBox(width: 5),
            _SmallDockChipButton(
              label: 'Ngaji',
              icon: Icons.mic_rounded,
              active: true,
              customActiveColor: AppColors.coralReminder,
              isDark: isDark,
              onTap: onOpenUstadzNgajiForAyah,
            ),
            const SizedBox(width: 5),
            _SmallDockChipButton(
              label: isCurrentAyahMemorized ? 'Sudah Hafal' : 'Tandai Hafal',
              icon: isCurrentAyahMemorized
                  ? Icons.verified_rounded
                  : Icons.check_circle_outline_rounded,
              active: isCurrentAyahMemorized,
              isDark: isDark,
              onTap: onToggleMemorized,
            ),
            const SizedBox(width: 5),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: dockBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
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
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    statusLabel,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: fgColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _SmallDockChipButton(
                label: isCurrentAyahMemorized ? 'Sudah Hafal' : 'Tandai Hafal',
                icon: isCurrentAyahMemorized
                    ? Icons.verified_rounded
                    : Icons.check_circle_outline_rounded,
                active: isCurrentAyahMemorized,
                isDark: isDark,
                height: 32,
                onTap: onToggleMemorized,
              ),
            ],
          ),
          const SizedBox(height: 5),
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
                      const SizedBox(width: 5),
                      _SmallDockChipButton(
                        label: repeatCount.label,
                        icon: Icons.repeat_rounded,
                        active: repeatCount != AyahRepeatCount.once,
                        isDark: isDark,
                        onTap: onCycleRepeat,
                      ),
                      const SizedBox(width: 5),
                      _SmallDockIconButton(
                        icon: Icons.playlist_play_rounded,
                        tooltip: 'Ulang Rentang Ayat',
                        active: isRangeLoopActive,
                        isDark: isDark,
                        onTap: onOpenRangeRepeatDialog,
                      ),
                      const SizedBox(width: 5),
                      _PrimaryPlayButton(
                        isPlaying: isPlayingAudio,
                        onTap: onTogglePlayPause,
                      ),
                      const SizedBox(width: 5),
                      _SmallDockChipButton(
                        label: 'Ngaji',
                        icon: Icons.mic_rounded,
                        active: true,
                        customActiveColor: AppColors.coralReminder,
                        isDark: isDark,
                        onTap: onOpenUstadzNgajiForAyah,
                      ),
                      const SizedBox(width: 5),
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
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.accent, AppColors.streakFlame],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(13),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.25),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 22,
            ),
            const SizedBox(width: 3),
            Text(
              isPlaying ? 'Jeda' : 'Ustadz',
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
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
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active
                  ? baseColor
                  : (isDark ? const Color(0xFF434861) : AppColors.cardBorder),
              width: 1.3,
            ),
          ),
          child: Icon(icon, color: fg, size: 20),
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
    this.height = 38,
  });

  final String label;
  final IconData icon;
  final bool active;
  final bool isDark;
  final VoidCallback onTap;
  final Color? customActiveColor;
  final double height;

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
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active
                ? activeColor
                : (isDark ? const Color(0xFF434861) : AppColors.cardBorder),
            width: 1.3,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 11.5,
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
