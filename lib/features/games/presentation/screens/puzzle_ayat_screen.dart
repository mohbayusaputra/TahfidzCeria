import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../gamification/providers/gamification_provider.dart';
import '../../../mushaf/providers/mushaf_providers.dart';
import '../../data/juz30_quiz_generator.dart';
import '../../domain/quiz_models.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../services/game_sfx_service.dart';
import '../widgets/memorization_source_chip.dart';
import '../widgets/quiz_result_view.dart';

/// Mini-Game 3: Susun Puzzle Ayat Juz 30 dalam urutan RTL (Tantangan Harian & Latihan Bebas).
class PuzzleAyatScreen extends ConsumerStatefulWidget {
  const PuzzleAyatScreen({
    super.key,
    this.customQuestions,
    this.isDailyChallenge = false,
  });

  final List<PuzzleAyatQuestion>? customQuestions;
  final bool isDailyChallenge;

  @override
  ConsumerState<PuzzleAyatScreen> createState() => _PuzzleAyatScreenState();
}

class _PuzzleAyatScreenState extends ConsumerState<PuzzleAyatScreen> {
  final GameSfxService _sfx = GameSfxService();
  late List<PuzzleAyatQuestion> _questions;
  int _currentIndex = 0;
  final List<int> _pickedTokenPositions = <int>[];
  bool? _isCurrentCorrect;
  int _correctCount = 0;
  bool _isFinished = false;
  bool _earnedDailyBonus = false;

  static const List<Color> _tileColors = [
    Color(0xFFE0F7FA),
    Color(0xFFFFF3DF),
    Color(0xFFF1ECFA),
    Color(0xFFFFEBF0),
    Color(0xFFE8F5E9),
  ];

  @override
  void initState() {
    super.initState();
    _startNewRound(initial: true);
  }

  void _startNewRound({bool initial = false}) {
    final repo = ref.read(mushafRepositoryProvider);
    final rng = widget.isDailyChallenge
        ? math.Random(ref.read(dailyChallengeProvider).dailySeed)
        : null;
    _questions =
        widget.customQuestions ??
        Juz30QuizGenerator.buildPuzzleAyatRound(
          rng: rng,
          juz30Pages: repo.getBundledJuz30PagesSync(),
        );
    _currentIndex = 0;
    _pickedTokenPositions.clear();
    _isCurrentCorrect = null;
    _correctCount = 0;
    _isFinished = false;
    _earnedDailyBonus = false;
    if (!initial) {
      setState(() {});
    }
    _playClueAudio();
    if (widget.customQuestions == null) {
      unawaited(_loadMemorizationPrioritizedRound());
    }
  }

  Future<void> _loadMemorizationPrioritizedRound() async {
    final historyService = ref.read(memorizationHistoryServiceProvider);
    final repo = ref.read(mushafRepositoryProvider);
    final records = await historyService.loadRecordsMap();
    await repo.ensureInitialized();
    final pages = repo.getBundledJuz30PagesSync();

    if (!mounted ||
        widget.customQuestions != null ||
        _currentIndex != 0 ||
        _pickedTokenPositions.isNotEmpty ||
        _isCurrentCorrect != null ||
        _isFinished) {
      return;
    }
    if (records.isEmpty && pages.isEmpty) return;

    final rng = widget.isDailyChallenge
        ? math.Random(ref.read(dailyChallengeProvider).dailySeed)
        : null;
    final prevFirst = _questions.isNotEmpty
        ? '${_questions.first.surahNumber}:${_questions.first.ayahNumber}'
        : '';
    setState(() {
      _questions = Juz30QuizGenerator.buildPuzzleAyatRound(
        rng: rng,
        memorizationRecords: records,
        juz30Pages: pages,
      );
    });
    final nextFirst = _questions.isNotEmpty
        ? '${_questions.first.surahNumber}:${_questions.first.ayahNumber}'
        : '';
    if (prevFirst != nextFirst) {
      _playClueAudio();
    }
  }

  void _playClueAudio() {
    if (_questions.isEmpty || _isFinished) return;
    final q = _questions[_currentIndex];
    unawaited(
      _sfx.playAyahClue(
        surahNumber: q.surahNumber,
        ayahNumber: q.ayahNumber,
      ),
    );
  }

  void _tapPoolTile(int scrambledSlotIndex) {
    if (_isCurrentCorrect != null) return;
    if (_pickedTokenPositions.contains(scrambledSlotIndex)) return;

    final q = _questions[_currentIndex];
    setState(() {
      _pickedTokenPositions.add(scrambledSlotIndex);
    });

    if (_pickedTokenPositions.length == q.orderedTokens.length) {
      _evaluateArrangement();
    }
  }

  void _removePlacedTile(int placedIdx) {
    if (_isCurrentCorrect != null) return;
    setState(() {
      _pickedTokenPositions.removeAt(placedIdx);
    });
  }

  void _resetCurrentArrangement() {
    if (_isCurrentCorrect == true) return;
    setState(() {
      _pickedTokenPositions.clear();
      _isCurrentCorrect = null;
    });
  }

  void _evaluateArrangement() {
    final q = _questions[_currentIndex];
    final arrangedWords = _pickedTokenPositions
        .map((slot) => q.orderedTokens[q.scrambledTokenOrder[slot]])
        .toList();

    final matches = arrangedWords.join(' ') == q.orderedTokens.join(' ');
    setState(() {
      _isCurrentCorrect = matches;
      if (matches) _correctCount++;
    });

    if (matches) {
      unawaited(_sfx.playCorrect());
    } else {
      unawaited(_sfx.playWrongGentle());
    }
  }

  void _nextQuestion() {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _pickedTokenPositions.clear();
        _isCurrentCorrect = null;
      });
      _playClueAudio();
    } else {
      ref.read(gamificationProvider.notifier).recordMiniGameResult(
        gameId: 'puzzle_ayat',
        correctCount: _correctCount,
        totalQuestions: _questions.length,
        isDailyChallenge: widget.isDailyChallenge,
      );
      bool gotBonus = false;
      if (widget.isDailyChallenge) {
        gotBonus = ref
            .read(dailyChallengeProvider.notifier)
            .completeTodayChallenge(
              correctCount: _correctCount,
              totalQuestions: _questions.length,
            );
      }
      unawaited(_sfx.playWinFanfare());
      setState(() {
        _earnedDailyBonus = gotBonus;
        _isFinished = true;
      });
    }
  }

  @override
  void dispose() {
    unawaited(_sfx.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return CurvedSafeScaffold(
      verticalPadding: CurvedSafePadding.verticalStandard,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              BouncyTapWrapper(
                semanticLabel: 'Kembali',
                onTap: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/games');
                  }
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder, width: 1.5),
                  ),
                  child: const Icon(Icons.arrow_back_rounded),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.isDailyChallenge
                      ? 'Tantangan Harian'
                      : 'Susun Puzzle Ayat',
                  softWrap: true,
                  style: textTheme.headlineMedium?.copyWith(fontSize: 20),
                ),
              ),
              if (!_isFinished)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.purpleSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Soal ${_currentIndex + 1}/${_questions.length}',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w600,
                      color: AppColors.purplePlayful,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),

          Expanded(
            child: _isFinished
                ? QuizResultView(
                    gameTitle: widget.isDailyChallenge
                        ? 'Tantangan Puzzle Ayat'
                        : 'Susun Puzzle Ayat',
                    correctCount: _correctCount,
                    totalQuestions: _questions.length,
                    onPlayAgain: _startNewRound,
                    earnedDailyBonus: _earnedDailyBonus,
                  )
                : _buildPuzzleBody(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPuzzleBody(BuildContext context) {
    final q = _questions[_currentIndex];
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Info Surah + Tombol Dengar Contoh
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.purpleSoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (q.sourceBadge != null)
                        MemorizationSourceChip(badgeText: q.sourceBadge!),
                      Text(
                        '${q.surahName} • Ayat ${q.ayahNumber}',
                        style: textTheme.titleLarge,
                      ),
                      Text(
                        'Ketuk balok kata sesuai urutan bacaan dari kanan ke kiri!',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _playClueAudio,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.purplePlayful,
                    minimumSize: const Size(48, 48),
                  ),
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    color: Colors.white,
                  ),
                  tooltip: 'Dengar Contoh Ayat',
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Papan Jawaban RTL (kanan ke kiri)
          Container(
            constraints: const BoxConstraints(minHeight: 118),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _isCurrentCorrect == true
                  ? const Color(0xFFD8F8E8)
                  : _isCurrentCorrect == false
                  ? AppColors.coralSoft
                  : AppColors.mushafPaperSepia,
              borderRadius: BorderRadius.circular(
                CurvedSafePadding.cardRadiusLarge,
              ),
              border: Border.all(
                color: _isCurrentCorrect == true
                    ? AppColors.primary
                    : _isCurrentCorrect == false
                    ? AppColors.coralReminder
                    : AppColors.secondary,
                width: 2.0,
              ),
            ),
            child: _pickedTokenPositions.isEmpty
                ? Center(
                    child: Text(
                      'Ketuk balok di bawah untuk menyusun ayat di sini →',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium,
                    ),
                  )
                : Directionality(
                    textDirection: TextDirection.rtl,
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: List.generate(
                        _pickedTokenPositions.length,
                        (placedIdx) {
                          final slot = _pickedTokenPositions[placedIdx];
                          final tokenIdx = q.scrambledTokenOrder[slot];
                          final word = q.orderedTokens[tokenIdx];
                          return GestureDetector(
                            onTap: () => _removePlacedTile(placedIdx),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: 1.8,
                                ),
                              ),
                              child: Text(
                                word,
                                textDirection: TextDirection.rtl,
                                style: const TextStyle(
                                  fontFamily: 'UthmanicHafs',
                                  fontFamilyFallback: ['Amiri'],
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                  height: 1.65,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 18),

          Text('Balok Kata Tersedia:', style: textTheme.titleMedium),
          const SizedBox(height: 10),

          // Kumpulan balok acak warna-warni
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: List.generate(q.scrambledTokenOrder.length, (slotIdx) {
              final isUsed = _pickedTokenPositions.contains(slotIdx);
              final tokenIdx = q.scrambledTokenOrder[slotIdx];
              final word = q.orderedTokens[tokenIdx];
              final color = _tileColors[slotIdx % _tileColors.length];

              return Opacity(
                opacity: isUsed ? 0.28 : 1.0,
                child: BouncyTapWrapper(
                  semanticLabel: 'Balok kata $word',
                  onTap: isUsed ? null : () => _tapPoolTile(slotIdx),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.textPrimary.withValues(alpha: 0.22),
                        width: 1.6,
                      ),
                    ),
                    child: Text(
                      word,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontFamily: 'UthmanicHafs',
                        fontFamilyFallback: ['Amiri'],
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        height: 1.65,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 18),

          if (_isCurrentCorrect == false) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.secondarySoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text(
                    'Hampir tepat! Urutan yang benar adalah:',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    q.fullArabic,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          Row(
            children: [
              if (_pickedTokenPositions.isNotEmpty && _isCurrentCorrect == null)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _resetCurrentArrangement,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Susun Ulang'),
                  ),
                ),
              if (_isCurrentCorrect != null)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _nextQuestion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(
                      _currentIndex + 1 < _questions.length
                          ? 'Lanjut Soal Berikutnya'
                          : 'Lihat Hadiah Bintang!',
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
