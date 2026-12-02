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

/// Mini-Game 1: Sambung Ayat Juz 30 (Mendukung Tantangan Harian & Latihan Bebas).
class SambungAyatScreen extends ConsumerStatefulWidget {
  const SambungAyatScreen({
    super.key,
    this.customQuestions,
    this.isDailyChallenge = false,
  });

  final List<SambungAyatQuestion>? customQuestions;
  final bool isDailyChallenge;

  @override
  ConsumerState<SambungAyatScreen> createState() => _SambungAyatScreenState();
}

class _SambungAyatScreenState extends ConsumerState<SambungAyatScreen> {
  final GameSfxService _sfx = GameSfxService();
  late List<SambungAyatQuestion> _questions;
  int _currentIndex = 0;
  int? _selectedOption;
  int _correctCount = 0;
  bool _isFinished = false;
  bool _earnedDailyBonus = false;

  static const List<Color> _cardPalette = [
    AppColors.primarySoft,
    AppColors.secondarySoft,
    AppColors.accentSoft,
    AppColors.purpleSoft,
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
        Juz30QuizGenerator.buildSambungAyatRound(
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
    _playCurrentPromptAudio();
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
        ? '${_questions.first.surahNumber}:${_questions.first.promptAyahNumber}'
        : '';
    setState(() {
      _questions = Juz30QuizGenerator.buildSambungAyatRound(
        rng: rng,
        memorizationRecords: records,
        juz30Pages: pages,
      );
    });
    final nextFirst = _questions.isNotEmpty
        ? '${_questions.first.surahNumber}:${_questions.first.promptAyahNumber}'
        : '';
    if (prevFirst != nextFirst) {
      _playCurrentPromptAudio();
    }
  }

  void _playCurrentPromptAudio() {
    if (_questions.isEmpty || _isFinished) return;
    final q = _questions[_currentIndex];
    unawaited(
      _sfx.playAyahClue(
        surahNumber: q.surahNumber,
        ayahNumber: q.promptAyahNumber,
      ),
    );
  }

  void _selectAnswer(int optionIdx) {
    if (_selectedOption != null) return;
    final q = _questions[_currentIndex];
    final isCorrect = optionIdx == q.correctIndex;
    setState(() {
      _selectedOption = optionIdx;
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
      _playCurrentPromptAudio();
    } else {
      ref.read(gamificationProvider.notifier).recordMiniGameResult(
        gameId: 'sambung_ayat',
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
                      : 'Sambung Ayat',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Soal ${_currentIndex + 1}/${_questions.length}',
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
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
                        ? 'Tantangan Sambung Ayat'
                        : 'Sambung Ayat',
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
          // Kartu Ayat Soal + Tombol Putar Suara Qari Anak
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.mushafPaperSepia,
              borderRadius: BorderRadius.circular(
                CurvedSafePadding.cardRadiusLarge,
              ),
              border: Border.all(color: AppColors.secondary, width: 2),
            ),
            child: Column(
              children: [
                if (q.sourceBadge != null)
                  MemorizationSourceChip(badgeText: q.sourceBadge!),
                Text(
                  '${q.surahName} • Ayat ${q.promptAyahNumber}',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  q.promptArabic,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _playCurrentPromptAudio,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    color: AppColors.primary,
                  ),
                  label: const Text('Dengar Ayat Soal'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Pilih lanjutan ayat berikutnya yang benar:',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 10),

          // 4 Kartu Pilihan Warna-Warni
          ...List.generate(q.optionsArabic.length, (i) {
            final isAnswered = _selectedOption != null;
            final isCorrectCard = i == q.correctIndex;
            final isPicked = i == _selectedOption;

            Color bg = _cardPalette[i % _cardPalette.length];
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

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BouncyTapWrapper(
                semanticLabel: 'Pilihan ${i + 1}: ${q.optionsArabic[i]}',
                onTap: isAnswered ? null : () => _selectAnswer(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: border,
                      width: isAnswered && (isCorrectCard || isPicked)
                          ? 2.4
                          : 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      if (isAnswered && isCorrectCard)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primaryDark,
                        )
                      else if (isAnswered && isPicked)
                        const Icon(
                          Icons.info_rounded,
                          color: AppColors.coralReminder,
                        )
                      else
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: Colors.white,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          q.optionsArabic[i],
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          if (_selectedOption != null) ...[
            const SizedBox(height: 8),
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
