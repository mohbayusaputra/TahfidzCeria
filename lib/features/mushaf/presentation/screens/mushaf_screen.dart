import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../ustadz_ngaji/providers/ustadz_ngaji_provider.dart';
import '../../data/models/ayah_hotspot_model.dart';
import '../../data/repositories/mushaf_repository.dart';
import '../../domain/mushaf_session_state.dart';
import '../../providers/mushaf_providers.dart';
import '../widgets/book_flip_rtl_pager.dart';
import '../widgets/mushaf_tahfidz_dock.dart';
import '../widgets/mushaf_top_toolbar.dart';
import '../widgets/tajwid_legend_bar.dart';

/// Layar utama Mushaf 15 Baris Standar Indonesia (Fase 5A: Tajwid Warna,
/// Legenda, Page-Curl RTL Realistis, & Integrasi langsung Mode Ustadz/Ngaji).
class MushafScreen extends ConsumerWidget {
  const MushafScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(mushafSessionProvider);
    final notifier = ref.read(mushafSessionProvider.notifier);
    final repo = ref.watch(mushafRepositoryProvider);

    final bgColor = session.paperTheme.isDark
        ? const Color(0xFF151722)
        : AppColors.background;

    if (!session.isInitialized) {
      return CurvedSafeScaffold(
        backgroundColor: bgColor,
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_stories_rounded,
                size: 48,
                color: AppColors.primary,
              ),
              SizedBox(height: 12),
              Text(
                'Membuka Mushaf Juz 30...',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final currentPageData = repo.getPageSync(session.currentPage);
    final selected = session.selectedHotspot;
    final isCurrentMemorized =
        selected != null && session.memorizedAyahKeys.contains(selected.ayahKey);

    return CurvedSafeScaffold(
      backgroundColor: bgColor,
      horizontalPadding: CurvedSafePadding.horizontalMin,
      verticalPadding: 8.0,
      body: OrientationBuilder(
        builder: (context, orientation) {
          final isLandscape = orientation == Orientation.landscape;

          return Column(
            children: [
              MushafTopToolbar(
                pageData: currentPageData,
                isLandscape: isLandscape,
                paperTheme: session.paperTheme,
                tajwidColorMode: session.tajwidColorMode,
                hideVersesMode: session.hideVersesMode,
                hasPeekedVerses: session.peekedHotspotIds.isNotEmpty,
                onToggleTajwidColor: notifier.toggleTajwidColorMode,
                onToggleHideVerses: notifier.toggleHideVersesMode,
                onCloseAllPeeked: notifier.closeAllPeekedVerses,
                onOpenPageJumpPicker: () =>
                    _showPageJumpSheet(context, ref, session.currentPage),
                onOpenDisplaySettings: () =>
                    _showDisplayAndAudioSettingsSheet(context),
              ),
              if (session.tajwidColorMode) ...[
                const SizedBox(height: 6),
                TajwidLegendBar(isDark: session.paperTheme.isDark),
              ],
              SizedBox(height: isLandscape ? 4 : 6),
              Expanded(
                child: BookFlipRtlPager(
                  isLandscape: isLandscape,
                  currentPage: session.currentPage,
                  use3dPageFlip: session.use3dPageFlip,
                  tajwidColorMode: session.tajwidColorMode,
                  isZoomLocked: session.isZoomedOrMultiTouch,
                  paperTheme: session.paperTheme,
                  hideVersesMode: session.hideVersesMode,
                  peekedHotspotIds: session.peekedHotspotIds,
                  memorizedAyahKeys: session.memorizedAyahKeys,
                  selectedHotspotId: selected?.id,
                  pageResolver: repo.getPageSync,
                  onPageChanged: notifier.setPage,
                  onTapHotspot: notifier.onTapHotspot,
                  onZoomStateChanged: notifier.setZoomedOrMultiTouch,
                ),
              ),
              SizedBox(height: isLandscape ? 4 : 6),
              MushafTahfidzDock(
                isLandscape: isLandscape,
                currentPage: session.currentPage,
                paperTheme: session.paperTheme,
                isPlayingAudio: session.isPlayingAudio,
                isRangeLoopActive: session.isRangeLoopActive,
                repeatCount: session.repeatCount,
                isCurrentAyahMemorized: isCurrentMemorized,
                selectedHotspot: selected,
                rangeStartAyah: session.rangeStartAyah,
                rangeEndAyah: session.rangeEndAyah,
                onNextMushafPage: () => notifier.setPage(
                  isLandscape
                      ? (session.currentPage + 2).clamp(
                          MushafRepository.juz30StartPage,
                          MushafRepository.juz30EndPage,
                        )
                      : session.currentPage + 1,
                ),
                onPrevMushafPage: () => notifier.setPage(
                  isLandscape
                      ? (session.currentPage - 2).clamp(
                          MushafRepository.juz30StartPage,
                          MushafRepository.juz30EndPage,
                        )
                      : session.currentPage - 1,
                ),
                onTogglePlayPause: notifier.togglePlayPauseCurrent,
                onCycleRepeat: notifier.cycleRepeatCount,
                onOpenRangeRepeatDialog: () => _showRangeRepeatDialog(
                  context,
                  ref,
                  currentPageData.hotspots,
                  selected,
                ),
                onOpenUstadzNgajiForAyah: () {
                  notifier.stopAudio();
                  final targetHotspot =
                      selected ??
                      (currentPageData.hotspots.isNotEmpty
                          ? currentPageData.hotspots.first
                          : null);
                  if (targetHotspot != null) {
                    ref
                        .read(ustadzNgajiProvider.notifier)
                        .openFromMushafHotspot(
                          pageNumber: session.currentPage,
                          hotspot: targetHotspot,
                        );
                  }
                  context.push('/ustadz-ngaji');
                },
                onToggleMemorized: () async {
                  final added = await notifier.toggleMemorizedCurrentAyah();
                  if (!context.mounted || selected == null) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AppColors.textPrimary,
                        duration: const Duration(seconds: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        content: Text(
                          added
                              ? 'MasyaAllah! ${selected.surahNameLatin} Ayat ${selected.ayahNumber} ditandai Hafal (+5 ⭐ & masuk Mini-Game)!'
                              : 'Status hafal ${selected.surahNameLatin} Ayat ${selected.ayahNumber} dibatalkan.',
                        ),
                      ),
                    );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _showPageJumpSheet(
    BuildContext context,
    WidgetRef ref,
    int activePage,
  ) {
    final pages = ref.read(mushafRepositoryProvider).getBundledJuz30PagesSync();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CurvedSafePadding.horizontalMin,
              vertical: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Halaman Juz 30 (Hal. 582–604)',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: pages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, idx) {
                      final page = pages[pages.length - 1 - idx];
                      final isSelected = page.pageNumber == activePage;
                      return ListTile(
                        tileColor: isSelected
                            ? AppColors.primarySoft
                            : AppColors.surfaceCard,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.cardBorder,
                            width: 1.5,
                          ),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: isSelected
                              ? AppColors.primary
                              : AppColors.secondarySoft,
                          child: Text(
                            '${page.pageNumber}',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 13,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        title: Text(
                          page.surahNameLatin,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: Text(
                          page.surahNameArabic,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onTap: () {
                          Navigator.of(sheetCtx).pop();
                          ref
                              .read(mushafSessionProvider.notifier)
                              .setPage(page.pageNumber);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDisplayAndAudioSettingsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _MushafSettingsSheet(),
    );
  }

  void _showRangeRepeatDialog(
    BuildContext context,
    WidgetRef ref,
    List<AyahHotspot> hotspots,
    AyahHotspot? selected,
  ) {
    if (hotspots.isEmpty) return;
    final targetSurah = selected?.surahNumber ?? hotspots.first.surahNumber;
    final surahHotspots = hotspots
        .where((h) => h.surahNumber == targetSurah)
        .toList();
    if (surahHotspots.isEmpty) return;

    final surahName = surahHotspots.first.surahNameLatin;
    final ayahNumbers =
        surahHotspots.map((h) => h.ayahNumber).toSet().toList()..sort();

    int startAyah = ayahNumbers.first;
    int endAyah = ayahNumbers.last;

    showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Text('Ulang Rentang Ayat ($surahName)'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Expanded(child: Text('Dari Ayat:')),
                      DropdownButton<int>(
                        value: startAyah,
                        items: ayahNumbers
                            .map(
                              (n) => DropdownMenuItem(
                                value: n,
                                child: Text('Ayat $n'),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          setDialogState(() {
                            startAyah = v;
                            if (endAyah < startAyah) endAyah = startAyah;
                          });
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Expanded(child: Text('Sampai Ayat:')),
                      DropdownButton<int>(
                        value: endAyah,
                        items: ayahNumbers
                            .map(
                              (n) => DropdownMenuItem(
                                value: n,
                                child: Text('Ayat $n'),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          setDialogState(() {
                            endAyah = v;
                            if (startAyah > endAyah) startAyah = endAyah;
                          });
                        },
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    ref.read(mushafSessionProvider.notifier).stopAudio();
                    Navigator.of(dialogCtx).pop();
                  },
                  child: const Text('Matikan Loop'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogCtx).pop();
                    ref.read(mushafSessionProvider.notifier).startRangeRepeat(
                      surahNumber: targetSurah,
                      startAyah: startAyah,
                      endAyah: endAyah,
                      pageHotspots: hotspots,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: const Text('Mulai Ulang Rentang'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _MushafSettingsSheet extends ConsumerWidget {
  const _MushafSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(mushafSessionProvider);
    final notifier = ref.read(mushafSessionProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          CurvedSafePadding.horizontalMin,
          16,
          CurvedSafePadding.horizontalMin,
          20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tampilan Mushaf & Suara Qari', style: textTheme.titleLarge),
            const SizedBox(height: 14),

            Text('Tema Kertas Mushaf:', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: MushafPaperTheme.values.map((theme) {
                final selected = session.paperTheme == theme;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => notifier.setPaperTheme(theme),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: theme.paperColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : theme.borderColor,
                            width: selected ? 2.5 : 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              theme.isDark
                                  ? Icons.nightlight_round
                                  : Icons.wb_sunny_rounded,
                              size: 20,
                              color: theme.isDark
                                  ? AppColors.secondary
                                  : AppColors.accent,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              theme.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 12,
                                color: theme.isDark
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            Text('Pilihan Suara Qari:', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            ...QariProfile.values.map((qari) {
              final selected = session.qariProfile == qari;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  tileColor: selected
                      ? AppColors.primarySoft
                      : AppColors.surfaceCard,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: selected
                          ? AppColors.primary
                          : AppColors.cardBorder,
                      width: 1.5,
                    ),
                  ),
                  leading: Icon(
                    qari == QariProfile.childFriendly
                        ? Icons.child_care_rounded
                        : Icons.record_voice_over_rounded,
                    color: AppColors.primaryDark,
                  ),
                  title: Text(
                    qari.displayName,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(qari.subtitle),
                  trailing: selected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                        )
                      : null,
                  onTap: () => notifier.setQariProfile(qari),
                ),
              );
            }),
            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: Text('Kecepatan Baca:', style: textTheme.titleMedium),
                ),
                for (final spd in const [0.75, 1.0, 1.25])
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text('${spd}x'),
                      selected: session.playbackSpeed == spd,
                      onSelected: (_) => notifier.setPlaybackSpeed(spd),
                    ),
                  ),
              ],
            ),
            const Divider(height: 20),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Tajwid Warna & Bar Legenda',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text(
                'Warnai huruf Ghunnah, Ikhfa/Idgham, Qalqalah, dan Mad Panjang',
              ),
              value: session.tajwidColorMode,
              onChanged: (_) => notifier.toggleTajwidColorMode(),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Animasi Lipatan Kertas Buku (Page-Curl RTL)',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text(
                'Matikan untuk beralih ke mode geser ringan (Slide)',
              ),
              value: session.use3dPageFlip,
              onChanged: notifier.setUse3dPageFlip,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Efek Suara Lembaran Kertas (SFX)',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text('Bunyi halus saat membalik halaman Mushaf'),
              value: session.enablePaperSfx,
              onChanged: notifier.setEnablePaperSfx,
            ),
          ],
        ),
      ),
    );
  }
}
