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

/// Mini-Game 2: Tebak Nama Surah Juz 30 (Mendukung Tantangan Harian & Latihan Bebas).
class TebakSurahScreen extends ConsumerStatefulWidget {
  const TebakSurahScreen({
    super.key,
    this.customQuestions,
    this.isDailyChallenge = false,
  });

  final List<TebakSurahQuestion>? customQuestions;
  final bool isDailyChallenge;

  @override
  ConsumerState<TebakSurahScreen> createState() => _TebakSurahScreenState();
}

class _TebakSurahScreenState extends ConsumerState<TebakSurahScreen> {
  final GameSfxService _sfx = GameSfxService();
  late List<TebakSurahQuestion> _questions;
  int _currentIndex = 0;
  int? _selectedOption;
  int _correctCount = 0;
  bool _isFinished = false;
  bool _earnedDailyBonus = false;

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
        Juz30QuizGenerator.buildTebakSurahRound(
          rng: rng,
          juz30Pages: repo.getBundledJuz30PagesSync(),
        );
    _currentIndex = 0;
    _selectedOption = null;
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
        _selectedOption != null ||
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
      _questions = Juz30QuizGenerator.buildTebakSurahRound(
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

  void _selectAnswer(int idx) {
    if (_selectedOption != null) return;
    final q = _questions[_currentIndex];
    final isCorrect = idx == q.correctIndex;
    setState(() {
      _selectedOption = idx;
      if (isCorrect) _correctCount++;
    });
    if (isCorrect) {
      unawaited(_sfx.playCorrect());
    } else {
      unawaited(_sfx.playWrongGentle());
    }
  }

  void _nextQuestion() {
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
      });
      _playClueAudio();
    } else {
      ref.read(gamificationProvider.notifier).recordMiniGameResult(
        gameId: 'tebak_surah',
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
                      : 'Tebak Nama Surah',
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
                    color: AppColors.accentSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Soal ${_currentIndex + 1}/${_questions.length}',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentDark,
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
                        ? 'Tantangan Tebak Surah'
                        : 'Tebak Nama Surah',
                    correctCount: _correctCount,
                    totalQuestions: _questions.length,
                    onPlayAgain: _startNewRound,
                    earnedDailyBonus: _earnedDailyBonus,
                  )
                : _buildQuestionBody(context),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionBody(BuildContext context) {
    final q = _questions[_currentIndex];
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF4E6), Color(0xFFFFE8CC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(
                CurvedSafePadding.cardRadiusLarge,
              ),
              border: Border.all(color: AppColors.accent, width: 1.8),
            ),
            child: Column(
              children: [
                if (q.sourceBadge != null)
                  MemorizationSourceChip(badgeText: q.sourceBadge!),
                const Icon(
                  Icons.headphones_rounded,
                  size: 40,
                  color: AppColors.accentDark,
                ),
                const SizedBox(height: 8),
                Text(
                  'Dari surah manakah potongan ayat ini?',
                  textAlign: TextAlign.center,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  q.clueArabic,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  softWrap: true,
                  style: const TextStyle(
                    fontFamily: 'UthmanicHafs',
                    fontFamilyFallback: ['Amiri'],
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.85,
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: _playClueAudio,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  icon: const Icon(Icons.volume_up_rounded),
                  label: const Text('Putar Ulang Suara Ayat'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth <= 0) {
                return const SizedBox.shrink();
              }
              final cols = constraints.maxWidth >= 560 ? 2 : 1;
              const spacing = 10.0;
              final itemW =
                  (constraints.maxWidth - (spacing * (cols - 1))) / cols;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: List.generate(q.optionsSurahNames.length, (i) {
                  final isAnswered = _selectedOption != null;
                  final isCorrectCard = i == q.correctIndex;
                  final isPicked = i == _selectedOption;

                  Color bg = AppColors.surfaceCard;
                  Color border = AppColors.cardBorder;
                  if (isAnswered) {
                    if (isCorrectCard) {
                      bg = const Color(0xFFD8F8E8);
                      border = AppColors.primary;
                    } else if (isPicked) {
                      bg = AppColors.coralSoft;
                      border = AppColors.coralReminder;
                    }
                  }

                  return SizedBox(
                    width: itemW > 0 ? itemW : constraints.maxWidth,
                    child: BouncyTapWrapper(
                      semanticLabel: 'Surah ${q.optionsSurahNames[i]}',
                      onTap: isAnswered ? null : () => _selectAnswer(i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: border,
                            width: isAnswered && (isCorrectCard || isPicked)
                                ? 2.4
                                : 1.6,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isAnswered && isCorrectCard
                                  ? Icons.check_circle_rounded
                                  : Icons.menu_book_rounded,
                              color: isAnswered && isCorrectCard
                                  ? AppColors.primaryDark
                                  : AppColors.accentDark,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Surah ${q.optionsSurahNames[i]}',
                                style: textTheme.titleLarge,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),

          if (_selectedOption != null) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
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
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
