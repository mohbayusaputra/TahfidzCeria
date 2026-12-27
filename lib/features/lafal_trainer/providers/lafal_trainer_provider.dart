import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../../../core/services/structured_arabic_audio_service.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../../ustadz_ngaji/services/open_mic_session_service.dart';
import '../data/lafal_practice_catalog.dart';
import '../domain/lafal_models.dart';
import '../services/lafal_evaluator.dart';

@immutable
class LafalTrainerState {
  const LafalTrainerState({
    required this.selectedLevel,
    required this.activeCardId,
    required this.completedCardIds,
    required this.availableMp3CardIds,
    required this.isPlayingExample,
    required this.isRecording,
    required this.isPlayingMyVoice,
    required this.micLevel,
    required this.celebrationCount,
    this.playingCardId,
    this.activeAudioMode,
    this.audioNoticeMessage,
    this.audioNoticeSerial = 0,
    this.latestAudioPath,
    this.feedbackResult,
  });

  final LafalStageLevel selectedLevel;
  final String activeCardId;
  final Set<String> completedCardIds;
  final Set<String> availableMp3CardIds;
  final bool isPlayingExample;
  final String? playingCardId;
  final StructuredAudioSourceMode? activeAudioMode;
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
    final byId = LafalPracticeCatalog.byId(activeCardId);
    if (byId != null && byId.level == selectedLevel) return byId;
    final list = levelCards;
    return list.isNotEmpty ? list.first : LafalPracticeCatalog.cards.first;
  }

  int get cardIndexInLevel {
    final list = levelCards;
    final idx = list.indexWhere((c) => c.id == currentCard.id);
    return idx >= 0 ? idx : 0;
  }

  /// Apakah kartu yang sedang tampil memiliki file MP3 asli di `assets/audio/lafal/<id>.mp3`.
  bool get currentCardHasLocalMp3 =>
      availableMp3CardIds.contains(currentCard.id);

  /// Apakah audio contoh sedang memutar kartu yang sedang aktif saat ini.
  bool get isPlayingCurrentCard =>
      isPlayingExample && playingCardId == currentCard.id;

  factory LafalTrainerState.initial() {
    final first = LafalPracticeCatalog.byLevel(
      LafalStageLevel.hurufMakhraj,
    ).first;
    return LafalTrainerState(
      selectedLevel: LafalStageLevel.hurufMakhraj,
      activeCardId: first.id,
      completedCardIds: const <String>{},
      availableMp3CardIds: const <String>{},
      isPlayingExample: false,
      isRecording: false,
      isPlayingMyVoice: false,
      micLevel: 0.0,
      celebrationCount: 0,
    );
  }

  LafalTrainerState copyWith({
    LafalStageLevel? selectedLevel,
    String? activeCardId,
    Set<String>? completedCardIds,
    Set<String>? availableMp3CardIds,
    bool? isPlayingExample,
    String? playingCardId,
    bool clearPlayingCardId = false,
    StructuredAudioSourceMode? activeAudioMode,
    bool clearActiveAudioMode = false,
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
      activeCardId: activeCardId ?? this.activeCardId,
      completedCardIds: completedCardIds ?? this.completedCardIds,
      availableMp3CardIds: availableMp3CardIds ?? this.availableMp3CardIds,
      isPlayingExample: isPlayingExample ?? this.isPlayingExample,
      playingCardId: clearPlayingCardId
          ? null
          : (playingCardId ?? this.playingCardId),
      activeAudioMode: clearActiveAudioMode
          ? null
          : (activeAudioMode ?? this.activeAudioMode),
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

  late final StructuredArabicAudioService _structuredAudio;
  late final OpenMicSessionService _micService;
  final LafalPronunciationEvaluator _evaluator =
      const LafalPronunciationEvaluator();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _sttAvailable = false;
  String _liveRecognizedArabic = '';
  int _actionSerial = 0;

  @override
  LafalTrainerState build() {
    _structuredAudio = StructuredArabicAudioService()
      ..onPlaybackStateChanged = (playingId, mode) {
        if (!ref.mounted) return;
        if (playingId == null) {
          state = state.copyWith(
            isPlayingExample: false,
            clearPlayingCardId: true,
            clearActiveAudioMode: true,
          );
        } else {
          state = state.copyWith(
            isPlayingExample: true,
            playingCardId: playingId,
            activeAudioMode: mode,
          );
        }
      };

    _micService = OpenMicSessionService()
      ..onAmplitudeLevel = (lvl) {
        if (!ref.mounted) return;
        state = state.copyWith(micLevel: lvl);
      }
      ..onRecordedPlayingChanged = (playing) {
        if (!ref.mounted) return;
        if (state.isPlayingMyVoice != playing) {
          state = state.copyWith(isPlayingMyVoice: playing);
        }
      };

    ref.onDispose(() {
      unawaited(_structuredAudio.dispose());
      unawaited(_micService.dispose());
      try {
        unawaited(_speech.stop());
      } catch (_) {}
    });

    Future.microtask(() {
      if (!ref.mounted) return;
      unawaited(_loadCompletedCards());
      unawaited(_probeAvailableMp3Assets());
    });

    return LafalTrainerState.initial();
  }

  Future<void> _probeAvailableMp3Assets() async {
    final found = <String>{};
    for (final card in LafalPracticeCatalog.cards) {
      if (await _structuredAudio.hasBundledMp3(card.audioAsset)) {
        found.add(card.id);
      }
    }
    if (!ref.mounted) return;
    state = state.copyWith(availableMp3CardIds: found);
  }

  Future<void> _loadCompletedCards() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_prefCompletedKey) ?? const <String>[];
      if (!ref.mounted) return;
      final savedSet = saved.toSet();
      state = state.copyWith(completedCardIds: savedSet);
      ref.read(gamificationProvider.notifier).syncCompletedLafalCards(savedSet);
    } catch (_) {}
  }

  Future<void> _persistCompletedCards(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_prefCompletedKey, ids.toList());
    } catch (_) {}
  }

  Future<void> stopExampleAudio() async {
    _actionSerial++;
    await _structuredAudio.stop();
    if (!ref.mounted) return;
    state = state.copyWith(
      isPlayingExample: false,
      clearPlayingCardId: true,
      clearActiveAudioMode: true,
    );
  }

  void selectLevel(LafalStageLevel level) {
    if (state.selectedLevel == level) return;
    _actionSerial++;
    unawaited(_structuredAudio.stop());
    unawaited(_micService.stopRecordedPlayback());
    final firstInLevel = LafalPracticeCatalog.byLevel(level).first;
    state = state.copyWith(
      selectedLevel: level,
      activeCardId: firstInLevel.id,
      isPlayingExample: false,
      clearPlayingCardId: true,
      clearActiveAudioMode: true,
      clearFeedback: true,
    );
  }

  /// Memilih materi langsung berdasarkan `cardId` (kebal pergeseran indeks).
  void selectCardById(String cardId) {
    final card = LafalPracticeCatalog.byId(cardId);
    if (card == null) return;
    if (state.activeCardId == card.id && state.selectedLevel == card.level) {
      return;
    }
    _actionSerial++;
    unawaited(_structuredAudio.stop());
    unawaited(_micService.stopRecordedPlayback());
    state = state.copyWith(
      selectedLevel: card.level,
      activeCardId: card.id,
      isPlayingExample: false,
      clearPlayingCardId: true,
      clearActiveAudioMode: true,
      clearFeedback: true,
    );
  }

  void selectCardIndex(int index) {
    final list = state.levelCards;
    if (list.isEmpty) return;
    final clamped = index.clamp(0, list.length - 1);
    selectCardById(list[clamped].id);
  }

  void nextCard() {
    final list = state.levelCards;
    if (list.isEmpty) return;
    final next = (state.cardIndexInLevel + 1) % list.length;
    selectCardById(list[next].id);
  }

  void resetCurrentAttempt() {
    state = state.copyWith(clearFeedback: true, micLevel: 0.0);
  }

  /// Memutar contoh pelafalan yang terikat langsung pada `cardId` aktif:
  /// - Hentikan audio sebelumnya terlebih dahulu (`stop()`).
  /// - Putar `assets/audio/lafal/<id>.mp3` via `just_audio` bila file tersedia.
  /// - Bila belum tersedia, fallback ke TTS Arab berharakat akurat + indikator visual.
  Future<void> togglePlayExample({
    String? cardId,
    bool slowMode = false,
  }) async {
    final targetCard =
        (cardId != null ? LafalPracticeCatalog.byId(cardId) : null) ??
        state.currentCard;

    // Jika tombol ditekan saat kartu yang sama sedang berbunyi -> langsung hentikan.
    if (state.isPlayingExample && state.playingCardId == targetCard.id) {
      await stopExampleAudio();
      return;
    }

    final serial = ++_actionSerial;
    await _micService.stopRecordedPlayback();
    await _structuredAudio.stop();

    // Cegah race condition bila pengguna sudah pindah kartu / menekan tombol lagi.
    if (!ref.mounted ||
        serial != _actionSerial ||
        state.currentCard.id != targetCard.id) {
      return;
    }

    final res = await _structuredAudio.playById(
      itemId: targetCard.id,
      assetPath: targetCard.audioAsset,
      ttsArabicText: targetCard.ttsArabicText,
      repeatCount: 1,
      speed: slowMode ? 0.78 : 0.96,
    );

    if (!ref.mounted || serial != _actionSerial) return;

    if (res.mode == StructuredAudioSourceMode.localMp3 &&
        !state.availableMp3CardIds.contains(targetCard.id)) {
      state = state.copyWith(
        availableMp3CardIds: {...state.availableMp3CardIds, targetCard.id},
      );
    }
  }

  Future<bool> startListeningPractice() async {
    _actionSerial++;
    await _structuredAudio.stop();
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
      isPlayingExample: false,
      clearPlayingCardId: true,
      clearActiveAudioMode: true,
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
        completedLafalCardId: card.id,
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
      await stopExampleAudio();
      await _micService.playRecordedAttempt(path);
    }
  }
}
