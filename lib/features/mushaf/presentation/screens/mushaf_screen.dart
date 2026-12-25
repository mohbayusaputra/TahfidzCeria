import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../ustadz_ngaji/providers/ustadz_ngaji_provider.dart';
import '../../data/models/ayah_hotspot_model.dart';
import '../../data/repositories/mushaf_repository.dart';
import '../../domain/mushaf_session_state.dart';
import '../../providers/mushaf_providers.dart';
import '../widgets/mushaf_flipbook.dart';
import '../widgets/mushaf_hafalan_page.dart';
import '../widgets/mushaf_tahfidz_dock.dart';
import '../widgets/mushaf_top_toolbar.dart';
import '../widgets/murottal_widgets.dart';
import '../widgets/mushaf_translation_panel.dart';
import '../widgets/tajwid_legend_bar.dart';

/// Layar utama Mushaf 15 Baris Standar Indonesia (30 Juz Penuh, 604 Halaman):
/// - Portrait: 1 halaman tunggal penuh (~88–95% tinggi & lebar layar).
/// - Landscape: 2 halaman RTL berdampingan.
/// - Header & kontrol bawah super ringkas dengan dukungan tap-to-toggle layar penuh.
class MushafScreen extends ConsumerWidget {
  const MushafScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<int>(
      mushafSessionProvider.select((s) => s.audioNoticeSerial),
      (prev, next) {
        if (prev == next) return;
        final msg = ref.read(mushafSessionProvider).audioNoticeMessage;
        if (msg == null || msg.isEmpty || !context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.textPrimary,
              duration: const Duration(seconds: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              content: Text(msg),
            ),
          );
      },
    );

    final session = ref.watch(mushafSessionProvider);
    final notifier = ref.read(mushafSessionProvider.notifier);
    final repo = ref.watch(mushafRepositoryProvider);

    final bgColor = session.paperTheme.isDark
        ? const Color(0xFF151722)
        : AppColors.background;

    if (!session.isInitialized) {
      return Scaffold(
        backgroundColor: bgColor,
        body: const SafeArea(
          child: Center(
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
                  'Membuka Mushaf 30 Juz...',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final currentPageData = repo.getPageSync(session.currentPage);
    final selected = session.selectedHotspot;
    final isCurrentMemorized =
        selected != null && session.memorizedAyahKeys.contains(selected.ayahKey);

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: OrientationBuilder(
          builder: (context, orientation) {
            final isLandscape = orientation == Orientation.landscape;
            final showChrome = session.isControlsVisible;

            return Column(
              children: [
                if (showChrome) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 2),
                    child: MushafTopToolbar(
                      pageData: currentPageData,
                      isLandscape: isLandscape,
                      paperTheme: session.paperTheme,
                      tajwidColorMode: session.tajwidColorMode,
                      hideVersesMode: session.hideVersesMode,
                      hasPeekedVerses: session.peekedHotspotIds.isNotEmpty,
                      showTranslationPanel: session.showTranslationPanel,
                      onToggleTajwidColor: notifier.toggleTajwidColorMode,
                      onToggleHideVerses: notifier.toggleHideVersesMode,
                      onCloseAllPeeked: notifier.closeAllPeekedVerses,
                      onToggleTranslationPanel: notifier.toggleTranslationPanel,
                      onHideControls: notifier.toggleControlsVisibility,
                      onOpenPageJumpPicker: () =>
                          _showPageJumpSheet(context, ref, session.currentPage),
                      onOpenDisplaySettings: () =>
                          _showDisplayAndAudioSettingsSheet(context),
                    ),
                  ),
                  if (session.tajwidColorMode)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
                      child: TajwidLegendBar(isDark: session.paperTheme.isDark),
                    ),
                ],

                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ValueListenableBuilder<int>(
                        valueListenable: repo.revision,
                        builder: (context, revision, _) {
                          return MushafFlipbook(
                            isLandscape: isLandscape,
                            currentPage: session.currentPage,
                            enableCurl: session.use3dPageFlip,
                            contentVersion: Object.hash(
                              revision,
                              session.paperTheme,
                              session.tajwidColorMode,
                              session.hideVersesMode,
                              session.showKeywordColumn,
                              showChrome,
                            ),
                            backgroundColor: bgColor,
                            paperColor: session.paperTheme.paperColor,
                            isDark: session.paperTheme.isDark,
                            isZoomLocked: session.isZoomedOrMultiTouch,
                            onZoomStateChanged: notifier.setZoomedOrMultiTouch,
                            onFlipSound: notifier.playFlipSound,
                            onPageChanged: (p) =>
                                notifier.setPage(p, playSfx: false),
                            pageBuilder: (ctx, page) => Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: isLandscape ? 8 : 7,
                                vertical: 2,
                              ),
                              child: MushafHafalanPage(
                                pageData: repo.getPageSync(page),
                                paperTheme: session.paperTheme,
                                tajwidColorMode: session.tajwidColorMode,
                                hideVersesMode: session.hideVersesMode,
                                showKeywordColumn: session.showKeywordColumn,
                                peekedHotspotIds: session.peekedHotspotIds,
                                memorizedAyahKeys: session.memorizedAyahKeys,
                                selectedAyahKey: selected?.ayahKey,
                                surahResolver: repo.surahByNumber,
                                onTapHotspot: notifier.onTapHotspot,
                                onTapEmptyArea:
                                    notifier.toggleControlsVisibility,
                              ),
                            ),
                          );
                        },
                      ),
                      const Positioned(
                        bottom: 10,
                        left: 12,
                        child: MurottalEntryButton(followMushaf: true),
                      ),
                      if (!showChrome)
                        Positioned(
                          top: 6,
                          right: 12,
                          child: Material(
                            color: Colors.black.withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => notifier.setControlsVisible(true),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.close_fullscreen_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'Hal. ${session.currentPage} • Tampilkan Kontrol',
                                      style: const TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 11,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const MurottalMiniPlayer(),
                if (showChrome && session.showTranslationPanel)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      alignment: Alignment.bottomCenter,
                      child: MushafTranslationPanel(
                        pageData: currentPageData,
                        selectedHotspot: selected,
                        paperTheme: session.paperTheme,
                        murajaahChecks: session.murajaahChecks,
                        isLandscape: isLandscape,
                        onToggleCheck: notifier.toggleMurajaahCheck,
                        onClose: notifier.toggleTranslationPanel,
                      ),
                    ),
                  ),

                if (showChrome)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 2, 12, 4),
                    child: MushafTahfidzDock(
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
                            ? ((session.currentPage - 1) ~/ 2) * 2 + 3
                            : session.currentPage + 1,
                      ),
                      onPrevMushafPage: () => notifier.setPage(
                        isLandscape
                            ? ((session.currentPage - 1) ~/ 2) * 2 - 1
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
                                pageHotspots: currentPageData.hotspots,
                              );
                        }
                        context.push('/ustadz-ngaji');
                      },
                      onToggleMemorized: () async {
                        final added =
                            await notifier.toggleMemorizedCurrentAyah();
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
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showPageJumpSheet(
    BuildContext context,
    WidgetRef ref,
    int activePage,
  ) {
    final repo = ref.read(mushafRepositoryProvider);
    final surahs = repo.surahs;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        void jump(int page) {
          Navigator.of(sheetCtx).pop();
          ref.read(mushafSessionProvider.notifier).setPage(page);
        }

        final pageController = TextEditingController();
        return DefaultTabController(
          length: 3,
          child: SafeArea(
            child: SizedBox(
              height: MediaQuery.of(sheetCtx).size.height * 0.78,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CurvedSafePadding.horizontalMin,
                  vertical: 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lompat ke... (604 Halaman, 30 Juz)',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const TabBar(
                      tabs: [
                        Tab(text: 'Surah'),
                        Tab(text: 'Juz'),
                        Tab(text: 'Halaman'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: TabBarView(
                        children: [
                          ListView.builder(
                            itemCount: surahs.length,
                            itemBuilder: (ctx, i) {
                              final s = surahs[i];
                              final isHere =
                                  activePage >= s.startPage &&
                                  activePage <= s.endPage;
                              return ListTile(
                                dense: true,
                                selected: isHere,
                                leading: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: AppColors.secondarySoft,
                                  child: Text(
                                    '${s.number}',
                                    style: const TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontSize: 12,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  s.latin,
                                  style: const TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  '${s.meaningId} • ${s.verses} ayat • Hal. ${s.startPage}',
                                ),
                                trailing: Text(
                                  s.arabic,
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(
                                    fontFamily: kMushafFont,
                                    fontSize: 20,
                                  ),
                                ),
                                onTap: () => jump(s.startPage),
                              );
                            },
                          ),
                          GridView.builder(
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 105,
                                  mainAxisExtent: 64,
                                  mainAxisSpacing: 8,
                                  crossAxisSpacing: 8,
                                ),
                            itemCount: 30,
                            itemBuilder: (ctx, index) {
                              final j = index + 1;
                              final startPg =
                                  MushafRepository.juzStartPages[index];
                              final isCurrJuz =
                                  MushafRepository.juzForPage(activePage) == j;
                              return InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => jump(startPg),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isCurrJuz
                                        ? AppColors.primarySoft
                                        : AppColors.surfaceCard,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isCurrJuz
                                          ? AppColors.primary
                                          : AppColors.cardBorder,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          'Juz $j',
                                          style: const TextStyle(
                                            fontFamily: 'Fredoka',
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          'Hal. $startPg',
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          SingleChildScrollView(
                            child: Column(
                              children: [
                                const SizedBox(height: 12),
                                TextField(
                                  controller: pageController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: 'Nomor halaman (1–604)',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  onSubmitted: (v) {
                                    final n = int.tryParse(v);
                                    if (n != null && n >= 1 && n <= 604) {
                                      jump(n);
                                    }
                                  },
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () {
                                    final n = int.tryParse(pageController.text);
                                    if (n != null && n >= 1 && n <= 604) {
                                      jump(n);
                                    }
                                  },
                                  child: const Text('Buka Halaman'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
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
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: MushafPaperTheme.values.map((theme) {
                  final selected = session.paperTheme == theme;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => notifier.setPaperTheme(theme),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 6,
                          ),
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
                            mainAxisAlignment: MainAxisAlignment.center,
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

            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Kecepatan Baca:', style: textTheme.titleMedium),
                for (final spd in const [0.75, 1.0, 1.25])
                  ChoiceChip(
                    label: Text('${spd}x'),
                    selected: session.playbackSpeed == spd,
                    onSelected: (_) => notifier.setPlaybackSpeed(spd),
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
                'Kolom Kata Kunci Ayat',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text(
                'Potongan awal ayat + nomor ayat di samping halaman',
              ),
              value: session.showKeywordColumn,
              onChanged: (_) => notifier.toggleKeywordColumn(),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Panel Terjemahan & Ceklis Murajaah',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text('Terjemahan Indonesia di bawah halaman'),
              value: session.showTranslationPanel,
              onChanged: (_) => notifier.toggleTranslationPanel(),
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
