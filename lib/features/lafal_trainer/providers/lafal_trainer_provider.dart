import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../gamification/providers/gamification_provider.dart';
import '../../mushaf/data/repositories/mushaf_repository.dart';
import '../../mushaf/services/mushaf_audio_service.dart';
import '../../ustadz_ngaji/services/open_mic_session_service.dart';
import '../data/lafal_practice_catalog.dart';
import '../domain/lafal_models.dart';
import '../services/lafal_evaluator.dart';

@immutable
class LafalTrainerState {
  const LafalTrainerState({
    required this.selectedLevel,
    required this.cardIndexInLevel,
    required this.completedCardIds,
    required this.isPlayingExample,
    required this.isRecording,
    required this.isPlayingMyVoice,
    required this.micLevel,
    required this.celebrationCount,
    this.audioNoticeMessage,
    this.audioNoticeSerial = 0,
    this.latestAudioPath,
    this.feedbackResult,
  });

  final LafalStageLevel selectedLevel;
  final int cardIndexInLevel;
  final Set<String> completedCardIds;
  final bool isPlayingExample;
  final bool isRecording;
  final bool isPlayingMyVoice;
  final double micLevel;
  final int celebrationCount;
  final String? audioNoticeMessage;
  final int audioNoticeSerial;
  final String? latestAudioPath;
  final LafalFeedbackResult? feedbackResult;

  List<LafalPracticeCard> get levelCards =>
      LafalPracticeCatalog.byLevel(selectedLevel);

  LafalPracticeCard get currentCard {
    final list = levelCards;
    if (list.isEmpty) return LafalPracticeCatalog.cards.first;
    return list[cardIndexInLevel.clamp(0, list.length - 1)];
  }

  factory LafalTrainerState.initial() {
    return const LafalTrainerState(
      selectedLevel: LafalStageLevel.hurufMakhraj,
      cardIndexInLevel: 0,
      completedCardIds: <String>{},
      isPlayingExample: false,
      isRecording: false,
      isPlayingMyVoice: false,
      micLevel: 0.0,
      celebrationCount: 0,
    );
  }

  LafalTrainerState copyWith({
    LafalStageLevel? selectedLevel,
    int? cardIndexInLevel,
    Set<String>? completedCardIds,
    bool? isPlayingExample,
    bool? isRecording,
    bool? isPlayingMyVoice,
    double? micLevel,
    int? celebrationCount,
    String? audioNoticeMessage,
    int? audioNoticeSerial,
    String? latestAudioPath,
    LafalFeedbackResult? feedbackResult,
    bool clearFeedback = false,
  }) {
    return LafalTrainerState(
      selectedLevel: selectedLevel ?? this.selectedLevel,
      cardIndexInLevel: cardIndexInLevel ?? this.cardIndexInLevel,
      completedCardIds: completedCardIds ?? this.completedCardIds,
      isPlayingExample: isPlayingExample ?? this.isPlayingExample,
      isRecording: isRecording ?? this.isRecording,
      isPlayingMyVoice: isPlayingMyVoice ?? this.isPlayingMyVoice,
      micLevel: micLevel ?? this.micLevel,
      celebrationCount: celebrationCount ?? this.celebrationCount,
      audioNoticeMessage: audioNoticeMessage ?? this.audioNoticeMessage,
      audioNoticeSerial: audioNoticeSerial ?? this.audioNoticeSerial,
      latestAudioPath: latestAudioPath ?? this.latestAudioPath,
      feedbackResult: clearFeedback
          ? null
          : (feedbackResult ?? this.feedbackResult),
    );
  }
}

final lafalTrainerProvider =
    NotifierProvider<LafalTrainerNotifier, LafalTrainerState>(
      LafalTrainerNotifier.new,
    );

class LafalTrainerNotifier extends Notifier<LafalTrainerState> {
  static const String _prefCompletedKey = 'hafidz_ceria_lafal_completed_v6b';

  late final OpenMicSessionService _micService;
  final LafalPronunciationEvaluator _evaluator =
      const LafalPronunciationEvaluator();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _sttAvailable = false;
  String _liveRecognizedArabic = '';

  @override
  LafalTrainerState build() {
    _micService = OpenMicSessionService()
      ..onAmplitudeLevel = (lvl) {
        if (!ref.mounted) return;
        state = state.copyWith(micLevel: lvl);
      }
      ..onUstadzPlayingChanged = (playing) {
        if (!ref.mounted) return;
        if (state.isPlayingExample != playing) {
          state = state.copyWith(isPlayingExample: playing);
        }
      }
      ..onRecordedPlayingChanged = (playing) {
        if (!ref.mounted) return;
        if (state.isPlayingMyVoice != playing) {
          state = state.copyWith(isPlayingMyVoice: playing);
        }
      };

    ref.onDispose(() {
      unawaited(_micService.dispose());
      try {
        unawaited(_speech.stop());
      } catch (_) {}
    });

    Future.microtask(() {
      if (!ref.mounted) return;
      unawaited(_loadCompletedCards());
    });

    return LafalTrainerState.initial();
  }

  Future<void> _loadCompletedCards() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_prefCompletedKey) ?? const <String>[];
      if (!ref.mounted) return;
      state = state.copyWith(completedCardIds: saved.toSet());
    } catch (_) {}
  }

  Future<void> _persistCompletedCards(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_prefCompletedKey, ids.toList());
    } catch (_) {}
  }

  void selectLevel(LafalStageLevel level) {
    if (state.selectedLevel == level) return;
    unawaited(_micService.stopUstadzExample());
    unawaited(_micService.stopRecordedPlayback());
    state = state.copyWith(
      selectedLevel: level,
      cardIndexInLevel: 0,
      clearFeedback: true,
    );
  }

  void selectCardIndex(int index) {
    final clamped = index.clamp(0, state.levelCards.length - 1);
    unawaited(_micService.stopUstadzExample());
    unawaited(_micService.stopRecordedPlayback());
    state = state.copyWith(cardIndexInLevel: clamped, clearFeedback: true);
  }

  void nextCard() {
    final list = state.levelCards;
    if (list.isEmpty) return;
    final next = (state.cardIndexInLevel + 1) % list.length;
    selectCardIndex(next);
  }

  void resetCurrentAttempt() {
    state = state.copyWith(clearFeedback: true, micLevel: 0.0);
  }

  Future<void> togglePlayExample({bool slowMode = false}) async {
    if (state.isPlayingExample) {
      await _micService.stopUstadzExample();
      state = state.copyWith(isPlayingExample: false);
      return;
    }
    final card = state.currentCard;
    final result = await _micService.playUstadzExample(
      surahNumber: card.sampleSurahNumber,
      ayahNumber: card.sampleAyahNumber,
      speed: slowMode ? 0.75 : 0.95,
    );
    if (!ref.mounted) return;
    if (result == AyahAudioPlayResult.unavailableOffline) {
      state = state.copyWith(
        isPlayingExample: false,
        audioNoticeMessage: MushafRepository.buildOfflineAudioNotice(
          surahLabel: 'Surah ${card.sampleSurahNumber}',
          ayahNumber: card.sampleAyahNumber,
        ),
        audioNoticeSerial: state.audioNoticeSerial + 1,
      );
    }
  }

  Future<bool> startListeningPractice() async {
    _liveRecognizedArabic = '';
    final ok = await _micService.startOpenMicRecording();
    if (!ok) return false;

    try {
      _sttAvailable = await _speech.initialize(
        onError: (_) {},
        onStatus: (_) {},
      );
      if (_sttAvailable) {
        await _speech.listen(
          listenOptions: stt.SpeechListenOptions(localeId: 'ar_SA'),
          onResult: (res) {
            _liveRecognizedArabic = res.recognizedWords;
          },
        );
      }
    } catch (_) {
      _sttAvailable = false;
    }

    if (!ref.mounted) return false;
    state = state.copyWith(
      isRecording: true,
      clearFeedback: true,
      micLevel: 0.25,
    );
    return true;
  }

  Future<void> stopListeningAndEvaluate() async {
    if (_sttAvailable) {
      try {
        await _speech.stop();
      } catch (_) {}
    }

    final rec = await _micService.stopOpenMicRecording();
    if (!ref.mounted) return;

    final card = state.currentCard;
    final rawEval = _evaluator.evaluateRecording(
      card: card,
      durationMs: rec.durationMs,
      peakDb: rec.peakDb,
      recognizedTranscript: _liveRecognizedArabic,
    );

    _applyEvaluationAndRewards(
      card: card,
      rawEval: rawEval,
      recordedPath: rec.filePath,
    );
  }

  /// Simulasi evaluasi instan (untuk pratinjau contoh bacaan tepat vs perlu perbaikan).
  void runInteractivePreview({required bool simulateAccurate}) {
    final card = state.currentCard;
    final rawEval = _evaluator.evaluateRecording(
      card: card,
      durationMs: simulateAccurate
          ? card.expectedMinMs + 400
          : (card.expectedMinMs * 0.65).round(),
      peakDb: simulateAccurate ? -18.0 : -34.0,
      recognizedTranscript: simulateAccurate ? card.fullArabic : null,
    );
    _applyEvaluationAndRewards(card: card, rawEval: rawEval);
  }

  void _applyEvaluationAndRewards({
    required LafalPracticeCard card,
    required LafalFeedbackResult rawEval,
    String? recordedPath,
  }) {
    int starsAwarded = 0;
    Set<String> updatedCompleted = state.completedCardIds;

    if (rawEval.isPassed && !state.completedCardIds.contains(card.id)) {
      starsAwarded = card.rewardStars;
      updatedCompleted = {...state.completedCardIds, card.id};
      unawaited(_persistCompletedCards(updatedCompleted));
      ref.read(gamificationProvider.notifier).completeDailySession(
        earnedStars: starsAwarded,
        earnedCoins: 2,
      );
    }

    final finalResult = LafalFeedbackResult(
      score: rawEval.score,
      isPassed: rawEval.isPassed,
      makhrajAccurate: rawEval.makhrajAccurate,
      tajwidRhythmAccurate: rawEval.tajwidRhythmAccurate,
      makhrajStatusText: rawEval.makhrajStatusText,
      tajwidStatusText: rawEval.tajwidStatusText,
      tokenPassFlags: rawEval.tokenPassFlags,
      headline: rawEval.headline,
      coachingNote: rawEval.coachingNote,
      newlyAwardedStars: starsAwarded,
    );

    state = state.copyWith(
      isRecording: false,
      micLevel: 0.0,
      latestAudioPath: recordedPath ?? state.latestAudioPath,
      completedCardIds: updatedCompleted,
      celebrationCount: rawEval.isPassed
          ? state.celebrationCount + 1
          : state.celebrationCount,
      feedbackResult: finalResult,
    );
  }

  Future<void> togglePlayMyVoice() async {
    final path = state.latestAudioPath;
    if (path == null) return;
    if (state.isPlayingMyVoice) {
      await _micService.stopRecordedPlayback();
    } else {
      await _micService.playRecordedAttempt(path);
    }
  }
}
