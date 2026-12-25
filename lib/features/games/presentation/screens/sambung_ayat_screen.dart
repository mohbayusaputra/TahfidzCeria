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
import '../../../mushaf/data/models/mushaf_page_model.dart';
import '../../../mushaf/providers/mushaf_providers.dart';
import '../../data/juz30_quiz_generator.dart';
import '../../domain/quiz_models.dart';
import '../../providers/daily_challenge_provider.dart';
import '../../services/game_sfx_service.dart';
import '../widgets/memorization_source_chip.dart';
import '../widgets/quiz_result_view.dart';

/// Mini-Game 1: Sambung Ayat Juz 30 (Mendukung Tantangan Harian & Latihan Bebas).
/// Dilengkapi tata letak adaptif anti-teks-terpotong untuk ayat pendek maupun panjang.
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
    if (widget.customQuestions == null) {
      unawaited(_loadMemorizationPrioritizedRound());
    }
  }

  Future<void> _loadMemorizationPrioritizedRound() async {
    final historyService = ref.read(memorizationHistoryServiceProvider);
    final repo = ref.read(mushafRepositoryProvider);
    final records = await historyService.loadRecordsMap();
    await repo.ensureInitialized();
    final pages = <MushafPageData>[...repo.getBundledJuz30PagesSync()];

    // Ayat dari riwayat hafalan terakhir anak (di luar Juz 30) diprioritaskan.
    final recent = records.values.toList()
      ..sort((a, b) => b.memorizedDateIso.compareTo(a.memorizedDateIso));
    final doneSurahs = <int>{};
    var pageBudget = 30;
    for (final r in recent) {
      if (r.surahNumber >= 78 || !doneSurahs.add(r.surahNumber)) continue;
      final info = repo.surahByNumber(r.surahNumber);
      if (info == null) continue;
      final len = info.endPage - info.startPage + 1;
      if (len > pageBudget) continue;
      pageBudget -= len;
      try {
        pages.addAll(await repo.getStitchedPages(info.startPage, info.endPage));
      } catch (_) {}
    }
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
    unawaited(_sfx.stopClue());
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
    unawaited(_sfx.stopClue());
    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedOption = null;
      });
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

  double _responsivePromptFontSize(String arabic, double maxWidth) {
    final len = arabic.runes.length;
    final base = maxWidth < 340 ? 23.0 : 26.0;
    if (len > 150) return base - 5.0;
    if (len > 95) return base - 3.0;
    return base;
  }

  double _responsiveOptionFontSize(String arabic, double maxWidth) {
    final len = arabic.runes.length;
    final base = maxWidth < 340 ? 20.5 : 23.0;
    if (len > 150) return base - 4.5;
    if (len > 95) return base - 2.5;
    return base;
  }

  @override
  void dispose() {
    unawaited(_sfx.stopClue());
    unawaited(_sfx.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return CurvedSafeScaffold(
      verticalPadding: 12,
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
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.isDailyChallenge
                      ? 'Tantangan Harian'
                      : 'Sambung Ayat',
                  softWrap: true,
                  style: textTheme.headlineMedium?.copyWith(fontSize: 20),
                ),
              ),
              if (!_isFinished) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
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
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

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

    return LayoutBuilder(
      builder: (context, constraints) {
        final availW = constraints.maxWidth > 0 ? constraints.maxWidth : 360.0;
        final promptFontSize = _responsivePromptFontSize(
          q.promptArabic,
          availW,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kartu Ayat Soal + Tombol Putar Suara Qari Anak (Tinggi Dinamis)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: AppColors.mushafPaperSepia,
                  borderRadius: BorderRadius.circular(
                    CurvedSafePadding.cardRadiusLarge,
                  ),
                  border: Border.all(color: AppColors.secondary, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (q.sourceBadge != null)
                      MemorizationSourceChip(badgeText: q.sourceBadge!),
                    Text(
                      '${q.surahName} • Ayat ${q.promptAyahNumber}',
                      textAlign: TextAlign.center,
                      softWrap: true,
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        q.promptArabic,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        softWrap: true,
                        style: TextStyle(
                          fontFamily: 'UthmanicHafs',
                          fontFamilyFallback: const ['Amiri'],
                          fontSize: promptFontSize,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          height: 1.85,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: _playCurrentPromptAudio,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(
                        Icons.volume_up_rounded,
                        color: AppColors.primary,
                      ),
                      label: const Text(
                        'Dengar Ayat Soal',
                        softWrap: true,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Pilih lanjutan ayat berikutnya yang benar:',
                softWrap: true,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 10),

              // 4 Kartu Pilihan Warna-Warni dengan Tinggi Adaptif & Pembungkus Teks Utuh
              ...List.generate(q.optionsArabic.length, (i) {
                final optionText = q.optionsArabic[i];
                final optFontSize = _responsiveOptionFontSize(
                  optionText,
                  availW,
                );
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
                    semanticLabel: 'Pilihan ${i + 1}: $optionText',
                    onTap: isAnswered ? null : () => _selectAnswer(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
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
                        crossAxisAlignment: CrossAxisAlignment.center,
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
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                optionText,
                                textAlign: TextAlign.right,
                                textDirection: TextDirection.rtl,
                                softWrap: true,
                                style: TextStyle(
                                  fontFamily: 'UthmanicHafs',
                                  fontFamilyFallback: const ['Amiri'],
                                  fontSize: optFontSize,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                  height: 1.80,
                                ),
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(
                    _currentIndex + 1 < _questions.length
                        ? 'Lanjut Soal Berikutnya'
                        : 'Lihat Hadiah Bintang!',
                    softWrap: true,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
