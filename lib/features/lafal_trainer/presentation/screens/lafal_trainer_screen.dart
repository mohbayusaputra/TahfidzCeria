import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/services/structured_arabic_audio_service.dart';
import '../../../../core/utils/arabic_tajwid_analyzer.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../avatar/presentation/widgets/animated_muslim_avatar.dart';
import '../../data/lafal_practice_catalog.dart';
import '../../domain/lafal_models.dart';
import '../../providers/lafal_trainer_provider.dart';

/// Layar **Studio Lafal Ceria** (Fase 6B — 100% Desain Orisinal TahfidzCeria):
/// Latihan membaca & pelafalan interaktif per Huruf, Potongan Kata, dan Ayat Pendek
/// lengkap dengan feedback visual real-time pada makhraj & tajwid serta animasi apresiasi.
class LafalTrainerScreen extends ConsumerStatefulWidget {
  const LafalTrainerScreen({super.key});

  @override
  ConsumerState<LafalTrainerScreen> createState() => _LafalTrainerScreenState();
}

class _LafalTrainerScreenState extends ConsumerState<LafalTrainerScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _burstCtrl;
  int _lastSeenCelebration = 0;

  @override
  void initState() {
    super.initState();
    _burstCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void dispose() {
    _burstCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(
      lafalTrainerProvider.select((s) => s.audioNoticeSerial),
      (prev, next) {
        if (prev == next) return;
        final msg = ref.read(lafalTrainerProvider).audioNoticeMessage;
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

    final state = ref.watch(lafalTrainerProvider);
    final notifier = ref.read(lafalTrainerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    if (state.celebrationCount > _lastSeenCelebration) {
      _lastSeenCelebration = state.celebrationCount;
      _burstCtrl.forward(from: 0.0);
    }

    final card = state.currentCard;
    final levelCards = state.levelCards;
    final feedback = state.feedbackResult;
    final isCardDone = state.completedCardIds.contains(card.id);

    return CurvedSafeScaffold(
      verticalPadding: 12,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Header Kembali + Progres Lulus X/30
          Row(
            children: [
              BouncyTapWrapper(
                semanticLabel: 'Kembali',
                onTap: () {
                  unawaited(notifier.stopExampleAudio());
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
                    border: Border.all(color: AppColors.cardBorder, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Studio Lafal Ceria',
                      softWrap: true,
                      style: textTheme.headlineMedium?.copyWith(fontSize: 20),
                    ),
                    Text(
                      'Latihan Huruf, Kata & Ayat Interaktif',
                      softWrap: true,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${state.completedCardIds.length}/${LafalPracticeCatalog.cards.length} Lulus',
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 2. Pemilih 3 Jenjang Latihan (Huruf • Kata • Ayat)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.cardBorder, width: 1.4),
            ),
            child: Row(
              children: LafalStageLevel.values.map((lvl) {
                final selected = state.selectedLevel == lvl;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => notifier.selectLevel(lvl),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? lvl.accentColor : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            lvl.icon,
                            size: 16,
                            color: selected
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                lvl.shortLabel,
                                maxLines: 1,
                                style: TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),

          // 3. Pemilih Nomor Materi pada Jenjang Aktif (Terikat ID Materi)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(levelCards.length, (idx) {
                final item = levelCards[idx];
                final isCurr = item.id == card.id;
                final isDone = state.completedCardIds.contains(item.id);
                return Padding(
                  padding: EdgeInsets.only(
                    right: idx + 1 < levelCards.length ? 6 : 0,
                  ),
                  child: GestureDetector(
                    onTap: () => notifier.selectCardById(item.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      constraints: const BoxConstraints(minHeight: 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isCurr
                            ? state.selectedLevel.accentColor
                            : (isDone
                                  ? const Color(0xFFE1F9F2)
                                  : AppColors.surfaceCard),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isCurr
                              ? state.selectedLevel.accentColor
                              : (isDone
                                    ? AppColors.primary
                                    : AppColors.cardBorder),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isDone) ...[
                            Icon(
                              Icons.check_circle_rounded,
                              size: 13,
                              color: isCurr
                                  ? Colors.white
                                  : AppColors.primaryDark,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            'Materi ${idx + 1}',
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 12,
                              color: isCurr
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),

          // 4. Area Konten Utama Scrollable (Panggung Lentera Lafal + Feedback)
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Panggung Lentera Lafal Orisinal TahfidzCeria
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: feedback == null
                                ? const [Color(0xFFFFFDF7), Color(0xFFFFF6E5)]
                                : (feedback.isPassed
                                      ? const [
                                          Color(0xFFE6FCF5),
                                          Color(0xFFFFFBEB),
                                        ]
                                      : const [
                                          Color(0xFFFFF8EC),
                                          Color(0xFFFFEFEF),
                                        ]),
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: state.isRecording
                                ? AppColors.primary
                                : (feedback == null
                                      ? AppColors.secondary
                                      : (feedback.isPassed
                                            ? AppColors.primary
                                            : AppColors.coralReminder)),
                            width: state.isRecording || feedback != null
                                ? 2.4
                                : 1.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  (state.isRecording
                                          ? AppColors.primary
                                          : AppColors.secondary)
                                      .withValues(
                                        alpha: state.isRecording
                                            ? 0.20 + (state.micLevel * 0.20)
                                            : 0.14,
                                      ),
                              blurRadius: state.isRecording
                                  ? 20 + (state.micLevel * 14)
                                  : 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Lencana Zona Makhraj & Fokus Tajwid
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              alignment: WrapAlignment.center,
                              children: [
                                _InfoPill(
                                  icon: Icons.record_voice_over_rounded,
                                  label: 'Zona: ${card.makhrajZone.label}',
                                  color: card.makhrajZone.color,
                                ),
                                _InfoPill(
                                  icon: Icons.auto_awesome_rounded,
                                  label: card.tajwidFocusLabel,
                                  color: AppColors.accentDark,
                                ),
                                if (isCardDone)
                                  const _InfoPill(
                                    icon: Icons.verified_rounded,
                                    label: 'Sudah Lulus ✓',
                                    color: AppColors.primaryDark,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              card.title,
                              textAlign: TextAlign.center,
                              style: textTheme.titleLarge?.copyWith(
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Barisan Balok Huruf / Kata dengan Indikator Warna Real-Time
                            Directionality(
                              textDirection: TextDirection.rtl,
                              child: Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                alignment: WrapAlignment.center,
                                children: List.generate(card.tokens.length, (
                                  idx,
                                ) {
                                  final tok = card.tokens[idx];
                                  final hasEval =
                                      feedback != null &&
                                      idx < feedback.tokenPassFlags.length;
                                  final passedTok =
                                      hasEval && feedback.tokenPassFlags[idx];

                                  final tileBg = !hasEval
                                      ? Colors.white
                                      : (passedTok
                                            ? const Color(0xFFD9F9EB)
                                            : const Color(0xFFFFE7E9));
                                  final tileBorder = !hasEval
                                      ? AppColors.cardBorder
                                      : (passedTok
                                            ? AppColors.primary
                                            : AppColors.coralReminder);

                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 240),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: tileBg,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: tileBorder,
                                        width: hasEval ? 2.0 : 1.4,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        RichText(
                                          textDirection: TextDirection.rtl,
                                          text: TextSpan(
                                            children: !hasEval
                                                ? ArabicTajwidAnalyzer
                                                      .buildColoredTajwidSpans(
                                                        arabicText: tok,
                                                        baseStyle:
                                                            const TextStyle(
                                                              fontFamily:
                                                                  'Amiri',
                                                              fontSize: 34,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: AppColors
                                                                  .textPrimary,
                                                              height: 1.5,
                                                            ),
                                                        isDarkTheme: false,
                                                      )
                                                : [
                                                    TextSpan(
                                                      text: tok,
                                                      style: TextStyle(
                                                        fontFamily: 'Amiri',
                                                        fontSize: 34,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: passedTok
                                                            ? AppColors
                                                                  .primaryDark
                                                            : const Color(
                                                                0xFFC81E3A,
                                                              ),
                                                        height: 1.5,
                                                      ),
                                                    ),
                                                  ],
                                          ),
                                        ),
                                        if (hasEval)
                                          Icon(
                                            passedTok
                                                ? Icons.check_circle_rounded
                                                : Icons.info_rounded,
                                            size: 15,
                                            color: passedTok
                                                ? AppColors.primaryDark
                                                : AppColors.coralReminder,
                                          ),
                                      ],
                                    ),
                                  );
                                }),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Panduan Bacaan Latin
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                card.latinGuide,
                                textAlign: TextAlign.center,
                                style: textTheme.bodyLarge?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Indikator Visual Sumber Audio (MP3 Lokal vs Fallback TTS Arab)
                            _AudioSourceIndicatorChip(
                              hasLocalMp3: state.currentCardHasLocalMp3,
                              isPlaying: state.isPlayingCurrentCard,
                              activeMode: state.activeAudioMode,
                              fileName: '${card.id}.mp3',
                            ),

                            // Gelombang Suara Real-Time saat Mikrofon Aktif
                            if (state.isRecording) ...[
                              const SizedBox(height: 14),
                              _LiveVoiceBars(level: state.micLevel),
                              const SizedBox(height: 6),
                              const Text(
                                'Mendengarkan suaramu... Ucapkan dengan jelas ya!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Fredoka',
                                  fontSize: 13,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Overlay Animasi Pancaran Bintang Emas saat Lulus Fasih!
                      Positioned.fill(
                        child: IgnorePointer(
                          child: AnimatedBuilder(
                            animation: _burstCtrl,
                            builder: (context, _) {
                              if (!_burstCtrl.isAnimating &&
                                  _burstCtrl.value == 0) {
                                return const SizedBox.shrink();
                              }
                              return CustomPaint(
                                painter: _StarBurstCelebrationPainter(
                                  progress: _burstCtrl.value,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 5. Kartu Feedback Diagnostik Real-Time atau Petunjuk Awal Sahabat Tahfidz
                  if (feedback != null)
                    _DiagnosticFeedbackCard(
                      feedback: feedback,
                      hasRecordedVoice: state.latestAudioPath != null,
                      isPlayingMyVoice: state.isPlayingMyVoice,
                      onPlayMyVoice: notifier.togglePlayMyVoice,
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          const AnimatedMuslimAvatar(
                            size: 48,
                            interactive: false,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tip Sahabat Tahfidz (+${card.rewardStars} ⭐):',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontSize: 14,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  card.coachTip,
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontSize: 12.5,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),

                  // Baris Pratinjau Cepat Evaluasi (memudahkan uji mandiri tanpa mikrofon)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: () => notifier.runInteractivePreview(
                          simulateAccurate: true,
                        ),
                        icon: const Icon(
                          Icons.stars_rounded,
                          size: 17,
                          color: AppColors.primaryDark,
                        ),
                        label: const Text('Contoh Bacaan Tepat'),
                      ),
                      TextButton.icon(
                        onPressed: () => notifier.runInteractivePreview(
                          simulateAccurate: false,
                        ),
                        icon: const Icon(
                          Icons.tune_rounded,
                          size: 17,
                          color: AppColors.coralReminder,
                        ),
                        label: const Text('Contoh Perlu Perbaikan'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // 6. Dock Kontrol 3 Tombol Utama (Dengar Contoh • Ucapkan Mic • Ulangi/Lanjut)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.cardBorder, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        notifier.togglePlayExample(cardId: card.id),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 50),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: Icon(
                      state.isPlayingCurrentCard
                          ? Icons.stop_rounded
                          : Icons.volume_up_rounded,
                      size: 20,
                      color: AppColors.primaryDark,
                    ),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        state.isPlayingCurrentCard ? 'Berhenti' : 'Contoh',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (state.isRecording) {
                        await notifier.stopListeningAndEvaluate();
                        return;
                      }
                      final ok = await notifier.startListeningPractice();
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: AppColors.textPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              content: const Text(
                                'Izinkan akses mikrofon untuk mulai latihan suara, atau gunakan tombol Contoh di atas.',
                              ),
                            ),
                          );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: state.isRecording
                          ? AppColors.coralReminder
                          : AppColors.accent,
                      minimumSize: const Size(48, 50),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    icon: Icon(
                      state.isRecording
                          ? Icons.stop_circle_rounded
                          : Icons.mic_rounded,
                      size: 22,
                    ),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        state.isRecording ? 'Selesai Baca' : 'Ucapkan (Mic)',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: feedback != null && !feedback.isPassed
                        ? notifier.resetCurrentAttempt
                        : notifier.nextCard,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 50),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: Icon(
                      feedback != null && !feedback.isPassed
                          ? Icons.refresh_rounded
                          : Icons.arrow_forward_rounded,
                      size: 20,
                    ),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        feedback != null && !feedback.isPassed
                            ? 'Ulangi'
                            : 'Lanjut',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AudioSourceIndicatorChip extends StatelessWidget {
  const _AudioSourceIndicatorChip({
    required this.hasLocalMp3,
    required this.isPlaying,
    required this.activeMode,
    required this.fileName,
  });

  final bool hasLocalMp3;
  final bool isPlaying;
  final StructuredAudioSourceMode? activeMode;
  final String fileName;

  @override
  Widget build(BuildContext context) {
    final usingMp3 = isPlaying
        ? activeMode == StructuredAudioSourceMode.localMp3
        : hasLocalMp3;

    final Color fg = usingMp3
        ? AppColors.primaryDark
        : AppColors.purplePlayful;
    final Color bg = usingMp3
        ? AppColors.primarySoft.withValues(alpha: isPlaying ? 0.95 : 0.7)
        : AppColors.purpleSoft.withValues(alpha: isPlaying ? 0.95 : 0.65);

    final String label = usingMp3
        ? (isPlaying
              ? 'Memutar MP3 Lokal ($fileName)'
              : 'Audio MP3 Lokal Tersedia ($fileName)')
        : (isPlaying
              ? 'Memutar Panduan TTS Arab (Fallback)'
              : 'Mode Panduan TTS Arab • MP3 $fileName belum diisi');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: fg.withValues(alpha: isPlaying ? 0.8 : 0.35),
          width: isPlaying ? 1.6 : 1.1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            usingMp3
                ? Icons.music_note_rounded
                : Icons.record_voice_over_rounded,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              softWrap: true,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              softWrap: true,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 11.5,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveVoiceBars extends StatelessWidget {
  const _LiveVoiceBars({required this.level});

  final double level;

  @override
  Widget build(BuildContext context) {
    const multipliers = [0.45, 0.75, 1.0, 0.65, 0.90, 0.55, 0.80];
    return SizedBox(
      height: 30,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(multipliers.length, (i) {
          final h = (8.0 + (22.0 * level * multipliers[i])).clamp(8.0, 30.0);
          return AnimatedContainer(
            duration: const Duration(milliseconds: 110),
            width: 6,
            height: h,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: i.isEven ? AppColors.primary : AppColors.accent,
              borderRadius: BorderRadius.circular(999),
            ),
          );
        }),
      ),
    );
  }
}

class _DiagnosticFeedbackCard extends StatelessWidget {
  const _DiagnosticFeedbackCard({
    required this.feedback,
    required this.hasRecordedVoice,
    required this.isPlayingMyVoice,
    required this.onPlayMyVoice,
  });

  final LafalFeedbackResult feedback;
  final bool hasRecordedVoice;
  final bool isPlayingMyVoice;
  final VoidCallback onPlayMyVoice;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final passed = feedback.isPassed;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: passed ? const Color(0xFFECFDF7) : const Color(0xFFFFF6F5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: passed ? AppColors.primary : AppColors.coralReminder,
          width: 1.7,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: passed ? AppColors.primary : AppColors.coralReminder,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Skor ${feedback.score}',
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  feedback.headline,
                  style: textTheme.titleMedium?.copyWith(fontSize: 15),
                ),
              ),
              if (feedback.newlyAwardedStars > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.secondarySoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '+${feedback.newlyAwardedStars} ⭐',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 12,
                      color: AppColors.accentDark,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _IndicatorBadge(
                label: 'Makhraj: ${feedback.makhrajStatusText}',
                ok: feedback.makhrajAccurate,
              ),
              _IndicatorBadge(
                label: 'Tajwid: ${feedback.tajwidStatusText}',
                ok: feedback.tajwidRhythmAccurate,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            feedback.coachingNote,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontSize: 12.5,
            ),
          ),
          if (hasRecordedVoice) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onPlayMyVoice,
                icon: Icon(
                  isPlayingMyVoice
                      ? Icons.stop_rounded
                      : Icons.play_circle_outline_rounded,
                ),
                label: Text(
                  isPlayingMyVoice
                      ? 'Hentikan Rekaman'
                      : 'Dengar Rekaman Suaraku',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _IndicatorBadge extends StatelessWidget {
  const _IndicatorBadge({required this.label, required this.ok});

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final c = ok ? AppColors.primaryDark : const Color(0xFFC81E3A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.error_outline_rounded,
            size: 15,
            color: c,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              softWrap: true,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 11.5,
                color: c,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarBurstCelebrationPainter extends CustomPainter {
  const _StarBurstCelebrationPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) * 0.56;
    final fade = (1.0 - progress).clamp(0.0, 1.0);

    const colors = [
      AppColors.starGold,
      AppColors.primary,
      AppColors.accent,
      AppColors.purplePlayful,
    ];

    for (int i = 0; i < 12; i++) {
      final angle = (i * math.pi * 2) / 12;
      final dist = maxR * (0.25 + (0.75 * Curves.easeOut.transform(progress)));
      final pos = Offset(
        center.dx + math.cos(angle) * dist,
        center.dy + math.sin(angle) * dist,
      );
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: fade);
      canvas.drawCircle(pos, 6.5 * fade + 2.0, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarBurstCelebrationPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
