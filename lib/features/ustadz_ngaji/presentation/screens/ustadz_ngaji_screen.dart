import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../mushaf/data/repositories/mushaf_repository.dart';
import '../../domain/recitation_evaluation.dart';
import '../../domain/tajwid_lesson_models.dart';
import '../../providers/ustadz_ngaji_provider.dart';

/// Layar Mode Ustadz & Mode Ngaji (Open Mic):
/// Terbuka penuh untuk seluruh 30 Juz (114 Surah / 604 Halaman) dengan default
/// murottal Syaikh Abdurrahman As-Sudais.
class UstadzNgajiScreen extends ConsumerWidget {
  const UstadzNgajiScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<int>(
      ustadzNgajiProvider.select((s) => s.audioNoticeSerial),
      (prev, next) {
        if (prev == next) return;
        final msg = ref.read(ustadzNgajiProvider).audioNoticeMessage;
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

    final state = ref.watch(ustadzNgajiProvider);
    final notifier = ref.read(ustadzNgajiProvider.notifier);
    final lesson = state.currentLesson;
    final textTheme = Theme.of(context).textTheme;

    return DefaultTabController(
      length: 2,
      child: CurvedSafeScaffold(
        verticalPadding: CurvedSafePadding.verticalStandard,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header + Pemilih Surah/Ayat Juz 30 + Pengaturan AI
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
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BouncyTapWrapper(
                    semanticLabel: 'Pilih Juz, Surah, dan Ayat (30 Juz Penuh)',
                    onTap: () => _showFull30JuzPickerSheet(
                      context,
                      notifier,
                    ),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          width: 1.6,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_stories_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${lesson.surahName} • Ayat ${lesson.ayahNumber}',
                                  softWrap: true,
                                  style: textTheme.titleMedium?.copyWith(
                                    height: 1.15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  state.sourceMushafPage != null
                                      ? 'Juz ${state.currentJuz} • Hal. ${state.sourceMushafPage} • 30 Juz Terbuka'
                                      : '30 Juz Terbuka • Ketuk pilih Surah/Juz',
                                  softWrap: true,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontSize: 11,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 20,
                            color: AppColors.textPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                BouncyTapWrapper(
                  semanticLabel: 'Pengaturan AI Speech-to-Text',
                  onTap: () => _showAiConfigDialog(context, notifier, state),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: state.hasConfiguredAiKey
                          ? AppColors.primarySoft
                          : AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: state.hasConfiguredAiKey
                            ? AppColors.primary
                            : AppColors.cardBorder,
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      Icons.psychology_rounded,
                      color: state.hasConfiguredAiKey
                          ? AppColors.primaryDark
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 2. Navigasi cepat Ayat Sebelumnya / Berikutnya di Mushaf
            Row(
              children: [
                IconButton.outlined(
                  tooltip: 'Ayat Sebelumnya',
                  onPressed: state.canGoPreviousAyah
                      ? notifier.previousAyah
                      : null,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.chevron_left_rounded, size: 22),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.push('/latihan-lafal'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE4F9F6), Color(0xFFFFF3DF)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.graphic_eq_rounded,
                            size: 18,
                            color: AppColors.primaryDark,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Studio Lafal Huruf & Kata →',
                              softWrap: true,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 12,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  tooltip: 'Ayat Berikutnya',
                  onPressed: state.canGoNextAyah ? notifier.nextAyah : null,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.chevron_right_rounded, size: 22),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 3. Tab Switcher Ceria
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.cardBorder, width: 1.5),
              ),
              child: TabBar(
                indicator: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textPrimary,
                labelStyle: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(
                    icon: Icon(Icons.school_rounded, size: 18),
                    text: 'Mode Ustadz',
                  ),
                  Tab(
                    icon: Icon(Icons.mic_rounded, size: 18),
                    text: 'Mode Ngaji (Mic)',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: TabBarView(
                children: [
                  _ModeUstadzTab(
                    lesson: lesson,
                    state: state,
                    notifier: notifier,
                  ),
                  _ModeNgajiOpenMicTab(
                    lesson: lesson,
                    state: state,
                    notifier: notifier,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFull30JuzPickerSheet(
    BuildContext context,
    UstadzNgajiNotifier notifier,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return FractionallySizedBox(
          heightFactor: 0.82,
          child: _Full30JuzPickerSheet(notifier: notifier),
        );
      },
    );
  }

  Future<void> _showAiConfigDialog(
    BuildContext context,
    UstadzNgajiNotifier notifier,
    UstadzNgajiState state,
  ) async {
    final keyCtrl = TextEditingController();
    final urlCtrl = TextEditingController(text: notifier.currentAiEndpoint);

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text('Pengaturan AI Speech-to-Text'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Opsional: Isi API Key (OpenAI Whisper / kompatibel) untuk memakai evaluasi AI Cloud saat online. Jika dikosongkan, aplikasi otomatis memakai Evaluator Lokal Offline.',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: urlCtrl,
                  decoration: InputDecoration(
                    labelText: 'Endpoint STT',
                    filled: true,
                    fillColor: AppColors.surfaceCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: keyCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: state.hasConfiguredAiKey
                        ? 'API Key Baru (Kosongkan untuk kembali ke Lokal)'
                        : 'API Key (sk-...)',
                    filled: true,
                    fillColor: AppColors.surfaceCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                await notifier.saveAiSttConfig(
                  apiKey: keyCtrl.text,
                  endpointUrl: urlCtrl.text,
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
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
    keyCtrl.dispose();
    urlCtrl.dispose();
  }
}

class _ModeUstadzTab extends StatelessWidget {
  const _ModeUstadzTab({
    required this.lesson,
    required this.state,
    required this.notifier,
  });

  final UstadzAyahLesson lesson;
  final UstadzNgajiState state;
  final UstadzNgajiNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    if (lesson.words.isEmpty) {
      return const Center(child: Text('Pilih ayat untuk mulai belajar.'));
    }

    final activeWordIdx = state.selectedWordIndex.clamp(
      0,
      lesson.words.length - 1,
    );
    final activeWord = lesson.words[activeWordIdx];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.mushafPaperSepia,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.secondary, width: 2),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Ketuk kotak kata berwarna untuk belajar Tajwid & Makhraj!',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: List.generate(lesson.words.length, (idx) {
                      final w = lesson.words[idx];
                      final isPicked = idx == activeWordIdx;
                      return BouncyTapWrapper(
                        semanticLabel: 'Kata ${w.arabicWord}',
                        onTap: () => notifier.selectWordForTip(idx),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: w.tajwidRule.softBg,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isPicked
                                  ? w.tajwidRule.badgeColor
                                  : w.tajwidRule.badgeColor.withValues(
                                      alpha: 0.35,
                                    ),
                              width: isPicked ? 2.8 : 1.5,
                            ),
                            boxShadow: isPicked
                                ? [
                                    BoxShadow(
                                      color: w.tajwidRule.badgeColor.withValues(
                                        alpha: 0.22,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                w.arabicWord,
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontFamily: 'Amiri',
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: w.tajwidRule.badgeColor,
                                ),
                              ),
                              Text(
                                w.latinReading,
                                style: const TextStyle(
                                  fontFamily: 'Nunito',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  lesson.translationId,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.record_voice_over_rounded,
                        size: 14,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Qari: ${state.qariName}${state.isCurrentAyahCached ? ' (Tersimpan Offline)' : ''}',
                          softWrap: true,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: notifier.togglePlayUstadzExample,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: state.isPlayingUstadz
                            ? AppColors.accent
                            : AppColors.primary,
                      ),
                      icon: Icon(
                        state.isPlayingUstadz
                            ? Icons.stop_rounded
                            : Icons.volume_up_rounded,
                      ),
                      label: Text(
                        state.isPlayingUstadz
                            ? 'Berhenti'
                            : 'Dengar Syaikh As-Sudais',
                      ),
                    ),
                    FilterChip(
                      label: Text(
                        state.tartilSlowMode
                            ? 'Tartil Pelan (0.75x)'
                            : 'Tempo Normal (1.0x)',
                      ),
                      selected: state.tartilSlowMode,
                      selectedColor: AppColors.secondarySoft,
                      onSelected: (_) => notifier.toggleTartilSlowMode(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Kartu Interaktif Penjelasan Kata Aktif
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: activeWord.tajwidRule.badgeColor.withValues(alpha: 0.55),
                width: 2.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: activeWord.tajwidRule.softBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        activeWord.tajwidRule.label,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12,
                          color: activeWord.tajwidRule.badgeColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      activeWord.arabicWord,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.auto_fix_high_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        activeWord.tajwidTip,
                        style: textTheme.bodyLarge?.copyWith(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.record_voice_over_rounded,
                      size: 18,
                      color: AppColors.accentDark,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Makhraj (${activeWord.makhrajLetter}): ${activeWord.makhrajTip}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Text('Panduan Makhrajul Huruf Utama', style: textTheme.titleLarge),
          const SizedBox(height: 10),
          ...lesson.makhrajGuides.map((m) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        m.letterArabic,
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${m.letterName} • ${m.articulationPlace}',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(m.howToTip, style: textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _Full30JuzPickerSheet extends ConsumerStatefulWidget {
  const _Full30JuzPickerSheet({required this.notifier});

  final UstadzNgajiNotifier notifier;

  @override
  ConsumerState<_Full30JuzPickerSheet> createState() =>
      _Full30JuzPickerSheetState();
}

class _Full30JuzPickerSheetState extends ConsumerState<_Full30JuzPickerSheet> {
  String _surahQuery = '';

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ustadzNgajiProvider);
    final textTheme = Theme.of(context).textTheme;
    final items = state.availableHotspots;
    final q = _surahQuery.trim().toLowerCase();
    final filteredSurahs = state.allSurahs.where((s) {
      if (q.isEmpty) return true;
      return '${s.number}' == q ||
          s.latin.toLowerCase().contains(q) ||
          s.meaningId.toLowerCase().contains(q);
    }).toList();

    return DefaultTabController(
      length: 3,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CurvedSafePadding.horizontalMin,
            vertical: 14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Pilih Materi Ngaji (30 Juz Penuh)',
                      style: textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: TabBar(
                  indicator: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: Colors.white,
                  unselectedLabelColor: AppColors.textPrimary,
                  labelStyle: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: [
                    const Tab(text: '114 Surah'),
                    const Tab(text: '30 Juz'),
                    Tab(text: 'Ayat (${items.length})'),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: TabBarView(
                  children: [
                    // Tab 1: Seluruh 114 Surah
                    Column(
                      children: [
                        TextField(
                          onChanged: (v) => setState(() => _surahQuery = v),
                          decoration: InputDecoration(
                            hintText: 'Cari surah 1–114 (misal: Al-Fatihah, Yasin, Al-Mulk)...',
                            prefixIcon: const Icon(Icons.search_rounded, size: 20),
                            filled: true,
                            fillColor: AppColors.surfaceCard,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: AppColors.cardBorder,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: filteredSurahs.isEmpty
                              ? const Center(
                                  child: Text('Surah tidak ditemukan.'),
                                )
                              : ListView.separated(
                                  itemCount: filteredSurahs.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 8),
                                  itemBuilder: (ctx, idx) {
                                    final s = filteredSurahs[idx];
                                    final active =
                                        s.number ==
                                        state.currentLesson.surahNumber;
                                    final juz = MushafRepository.juzForPage(
                                      s.startPage,
                                    );
                                    return ListTile(
                                      tileColor: active
                                          ? AppColors.primarySoft
                                          : AppColors.surfaceCard,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                        side: BorderSide(
                                          color: active
                                              ? AppColors.primary
                                              : AppColors.cardBorder,
                                        ),
                                      ),
                                      leading: CircleAvatar(
                                        backgroundColor: active
                                            ? AppColors.primary
                                            : AppColors.primarySoft,
                                        child: Text(
                                          '${s.number}',
                                          style: TextStyle(
                                            fontFamily: 'Fredoka',
                                            fontSize: 13,
                                            color: active
                                                ? Colors.white
                                                : AppColors.primaryDark,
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
                                        'Juz $juz • ${s.verses} Ayat • Hal. ${s.startPage}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      trailing: Text(
                                        s.arabic,
                                        textDirection: TextDirection.rtl,
                                        style: const TextStyle(
                                          fontFamily: 'Amiri',
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      onTap: () {
                                        Navigator.of(context).pop();
                                        widget.notifier.loadSurah(s.number);
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),

                    // Tab 2: Seluruh 30 Juz Terbuka Penuh
                    GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 135,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 1.45,
                          ),
                      itemCount: 30,
                      itemBuilder: (ctx, idx) {
                        final juzNum = idx + 1;
                        final startPage =
                            MushafRepository.juzStartPages[idx];
                        final isCurr = state.currentJuz == juzNum;
                        return BouncyTapWrapper(
                          semanticLabel: 'Pilih Juz $juzNum',
                          onTap: () {
                            Navigator.of(context).pop();
                            widget.notifier.loadJuz(juzNum);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isCurr
                                  ? AppColors.primarySoft
                                  : AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isCurr
                                    ? AppColors.primary
                                    : AppColors.cardBorder,
                                width: isCurr ? 2 : 1.3,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Juz $juzNum',
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: isCurr
                                        ? AppColors.primaryDark
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Mulai Hal. $startPage',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    // Tab 3: Daftar Ayat pada Surah / Halaman Aktif
                    items.isEmpty
                        ? const Center(child: Text('Memuat daftar ayat...'))
                        : ListView.separated(
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (ctx, idx) {
                              final h = items[idx];
                              final selected =
                                  idx == state.currentHotspotIndex;

                              return ListTile(
                                tileColor: selected
                                    ? AppColors.primarySoft
                                    : AppColors.surfaceCard,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: selected
                                        ? AppColors.primary
                                        : AppColors.cardBorder,
                                  ),
                                ),
                                title: Text(
                                  '${h.surahNameLatin} • Ayat ${h.ayahNumber}',
                                  style: const TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  h.arabicSnippet,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 18,
                                    height: 1.6,
                                  ),
                                ),
                                onTap: () {
                                  Navigator.of(context).pop();
                                  widget.notifier.selectHotspotByIndex(idx);
                                },
                              );
                            },
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeNgajiOpenMicTab extends StatelessWidget {
  const _ModeNgajiOpenMicTab({
    required this.lesson,
    required this.state,
    required this.notifier,
  });

  final UstadzAyahLesson lesson;
  final UstadzNgajiState state;
  final UstadzNgajiNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final eval = state.evaluationResult;
    final starRating = eval == null
        ? 0
        : eval.score >= 90
        ? 3
        : eval.score >= 75
        ? 2
        : 1;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.primary, width: 1.8),
            ),
            child: Column(
              children: [
                Text(
                  'Bacalah ayat ini dengan suara jelas & tartil:',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                if (eval == null)
                  Text(
                    lesson.fullArabic,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      height: 1.75,
                    ),
                  )
                else
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: eval.wordFeedbacks.map((wf) {
                        final Color bg;
                        final Color fg;
                        switch (wf.category) {
                          case WordIssueCategory.correct:
                            bg = const Color(0xFFD8F8E8);
                            fg = AppColors.primaryDark;
                          case WordIssueCategory.tajwidIssue:
                            bg = AppColors.secondarySoft;
                            fg = AppColors.accentDark;
                          case WordIssueCategory.makhrajIssue:
                            bg = AppColors.coralSoft;
                            fg = const Color(0xFFBE123C);
                        }
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: fg, width: 1.8),
                          ),
                          child: Text(
                            wf.arabicWord,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: fg,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 16),

                if (state.isRecordingMic) ...[
                  SizedBox(
                    height: 38,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(11, (barIdx) {
                        final colors = [
                          AppColors.primary,
                          AppColors.accent,
                          AppColors.coralReminder,
                        ];
                        final factor =
                            0.35 + ((barIdx % 3) * 0.25) * state.micLevel;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 100),
                          width: 7,
                          height: (36 * factor * (0.4 + state.micLevel)).clamp(
                            6.0,
                            36.0,
                          ),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: colors[barIdx % colors.length],
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                ElevatedButton.icon(
                  onPressed: state.isEvaluating
                      ? null
                      : () async {
                          if (state.isRecordingMic) {
                            await notifier.stopAndEvaluateOpenMic();
                          } else {
                            final ok = await notifier.startOpenMic();
                            if (!ok && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Izin mikrofon diperlukan untuk Mode Ngaji Open Mic (atau gunakan tombol Uji Koreksi di bawah).',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: state.isRecordingMic
                        ? const Color(0xFFE63946)
                        : AppColors.coralReminder,
                    minimumSize: const Size(230, 54),
                  ),
                  icon: Icon(
                    state.isRecordingMic
                        ? Icons.stop_circle_rounded
                        : Icons.mic_rounded,
                    size: 26,
                  ),
                  label: Text(
                    state.isEvaluating
                        ? 'Menilai Bacaan...'
                        : state.isRecordingMic
                        ? 'Selesai & Nilai Bacaanku'
                        : 'Mulai Ngaji (Open Mic)',
                  ),
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: state.isRecordingMic
                          ? null
                          : () => notifier.runSampleEvaluation(
                              simulateMistakes: true,
                            ),
                      icon: const Icon(Icons.fact_check_rounded, size: 16),
                      label: const Text('Contoh Uji Koreksi'),
                    ),
                    TextButton.icon(
                      onPressed: state.isRecordingMic
                          ? null
                          : () => notifier.runSampleEvaluation(
                              simulateMistakes: false,
                            ),
                      icon: const Icon(Icons.verified_rounded, size: 16),
                      label: const Text('Contoh Uji Mumtaz'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (eval != null) ...[
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: eval.score >= 85
                    ? const Color(0xFFE6FAF5)
                    : AppColors.secondarySoft,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: eval.score >= 85
                      ? AppColors.primary
                      : AppColors.accent,
                  width: 1.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: eval.score >= 85
                              ? AppColors.primary
                              : AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${eval.score}',
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: List.generate(3, (sIdx) {
                                return Icon(
                                  sIdx < starRating
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  color: AppColors.starGold,
                                  size: 24,
                                );
                              }),
                            ),
                            Text(
                              eval.predicateTitle,
                              style: textTheme.titleLarge,
                            ),
                            Text(
                              'Mode: ${eval.evaluatorSource}',
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    eval.summaryFeedback,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (state.latestAudioPath != null)
                        OutlinedButton.icon(
                          onPressed: notifier.togglePlayMyRecordedVoice,
                          icon: Icon(
                            state.isPlayingMyVoice
                                ? Icons.stop_rounded
                                : Icons.play_arrow_rounded,
                          ),
                          label: Text(
                            state.isPlayingMyVoice
                                ? 'Berhenti'
                                : 'Putar Suaraku',
                          ),
                        ),
                      ElevatedButton.icon(
                        onPressed: notifier.togglePlayUstadzExample,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: state.isPlayingUstadz
                              ? AppColors.accent
                              : AppColors.primary,
                        ),
                        icon: Icon(
                          state.isPlayingUstadz
                              ? Icons.stop_rounded
                              : Icons.volume_up_rounded,
                        ),
                        label: Text(
                          state.isPlayingUstadz
                              ? 'Berhenti'
                              : 'Dengar Syaikh As-Sudais',
                        ),
                      ),
                      if (state.canGoNextAyah)
                        ElevatedButton.icon(
                          onPressed: notifier.nextAyah,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                          ),
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Ayat Berikutnya'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (eval.mistakes.isNotEmpty) ...[
              Text(
                'Bagian yang Perlu Diperbaiki (${eval.mistakes.length} Kata):',
                style: textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              ...eval.mistakes.map((m) {
                final isTajwid = m.category == WordIssueCategory.tajwidIssue;
                final accent = isTajwid
                    ? AppColors.accentDark
                    : const Color(0xFFBE123C);
                final soft = isTajwid
                    ? AppColors.secondarySoft
                    : AppColors.coralSoft;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.45),
                        width: 1.6,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: soft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                isTajwid ? 'Koreksi Tajwid' : 'Koreksi Makhraj',
                                style: TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 12,
                                  color: accent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                m.issueTitle ?? '',
                                style: textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              m.arabicWord,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          m.correctionGuide ?? '',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}
