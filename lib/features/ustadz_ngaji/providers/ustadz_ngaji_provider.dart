import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/arabic_tajwid_analyzer.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../../mushaf/data/models/ayah_hotspot_model.dart';
import '../../mushaf/providers/mushaf_providers.dart';
import '../data/tajwid_lessons_catalog.dart';
import '../domain/recitation_evaluation.dart';
import '../domain/tajwid_lesson_models.dart';
import '../services/open_mic_session_service.dart';
import '../services/recitation_evaluator.dart';

@immutable
class UstadzNgajiState {
  const UstadzNgajiState({
    required this.currentLesson,
    required this.availableHotspots,
    required this.currentHotspotIndex,
    required this.sourceMushafPage,
    required this.selectedWordIndex,
    required this.tartilSlowMode,
    required this.isPlayingUstadz,
    required this.isRecordingMic,
    required this.isEvaluating,
    required this.isPlayingMyVoice,
    required this.micLevel,
    required this.hasConfiguredAiKey,
    this.latestAudioPath,
    this.evaluationResult,
  });

  final UstadzAyahLesson currentLesson;
  final List<AyahHotspot> availableHotspots;
  final int currentHotspotIndex;
  final int? sourceMushafPage;
  final int selectedWordIndex;
  final bool tartilSlowMode;
  final bool isPlayingUstadz;
  final bool isRecordingMic;
  final bool isEvaluating;
  final bool isPlayingMyVoice;
  final double micLevel;
  final bool hasConfiguredAiKey;
  final String? latestAudioPath;
  final RecitationEvaluationResult? evaluationResult;

  bool get canGoPreviousAyah => currentHotspotIndex > 0;
  bool get canGoNextAyah =>
      availableHotspots.isNotEmpty &&
      currentHotspotIndex < availableHotspots.length - 1;

  factory UstadzNgajiState.initial() {
    return UstadzNgajiState(
      currentLesson: TajwidLessonsCatalog.lessons.first,
      availableHotspots: const [],
      currentHotspotIndex: 0,
      sourceMushafPage: null,
      selectedWordIndex: 0,
      tartilSlowMode: false,
      isPlayingUstadz: false,
      isRecordingMic: false,
      isEvaluating: false,
      isPlayingMyVoice: false,
      micLevel: 0.0,
      hasConfiguredAiKey: false,
    );
  }

  UstadzNgajiState copyWith({
    UstadzAyahLesson? currentLesson,
    List<AyahHotspot>? availableHotspots,
    int? currentHotspotIndex,
    int? sourceMushafPage,
    int? selectedWordIndex,
    bool? tartilSlowMode,
    bool? isPlayingUstadz,
    bool? isRecordingMic,
    bool? isEvaluating,
    bool? isPlayingMyVoice,
    double? micLevel,
    bool? hasConfiguredAiKey,
    String? latestAudioPath,
    RecitationEvaluationResult? evaluationResult,
    bool clearEvaluation = false,
  }) {
    return UstadzNgajiState(
      currentLesson: currentLesson ?? this.currentLesson,
      availableHotspots: availableHotspots ?? this.availableHotspots,
      currentHotspotIndex: currentHotspotIndex ?? this.currentHotspotIndex,
      sourceMushafPage: sourceMushafPage ?? this.sourceMushafPage,
      selectedWordIndex: selectedWordIndex ?? this.selectedWordIndex,
      tartilSlowMode: tartilSlowMode ?? this.tartilSlowMode,
      isPlayingUstadz: isPlayingUstadz ?? this.isPlayingUstadz,
      isRecordingMic: isRecordingMic ?? this.isRecordingMic,
      isEvaluating: isEvaluating ?? this.isEvaluating,
      isPlayingMyVoice: isPlayingMyVoice ?? this.isPlayingMyVoice,
      micLevel: micLevel ?? this.micLevel,
      hasConfiguredAiKey: hasConfiguredAiKey ?? this.hasConfiguredAiKey,
      latestAudioPath: latestAudioPath ?? this.latestAudioPath,
      evaluationResult: clearEvaluation
          ? null
          : (evaluationResult ?? this.evaluationResult),
    );
  }
}

final ustadzNgajiProvider =
    NotifierProvider<UstadzNgajiNotifier, UstadzNgajiState>(
      UstadzNgajiNotifier.new,
    );

class UstadzNgajiNotifier extends Notifier<UstadzNgajiState> {
  static const String _prefKeyAiApiKey = 'ustadz_ai_stt_api_key_v4';
  static const String _prefKeyAiEndpoint = 'ustadz_ai_stt_endpoint_v4';

  late final OpenMicSessionService _micService;
  final LocalRecitationEvaluator _localEvaluator =
      const LocalRecitationEvaluator();
  String _aiApiKey = '';
  String _aiEndpoint = 'https://api.openai.com/v1/audio/transcriptions';

  @override
  UstadzNgajiState build() {
    _micService = OpenMicSessionService()
      ..onAmplitudeLevel = (lvl) {
        if (!ref.mounted) return;
        state = state.copyWith(micLevel: lvl);
      }
      ..onUstadzPlayingChanged = (playing) {
        if (!ref.mounted) return;
        if (state.isPlayingUstadz != playing) {
          state = state.copyWith(isPlayingUstadz: playing);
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
    });

    Future.microtask(() {
      if (!ref.mounted) return;
      unawaited(_initializeAllMushafAyahsAndConfig());
    });
    return UstadzNgajiState.initial();
  }

  Future<void> _initializeAllMushafAyahsAndConfig() async {
    final repo = ref.read(mushafRepositoryProvider);
    await repo.ensureInitialized();
    final pages = repo.getBundledJuz30PagesSync();
    final allHotspots = <AyahHotspot>[
      for (final p in pages) ...p.hotspots,
    ];

    try {
      final prefs = await SharedPreferences.getInstance();
      _aiApiKey = prefs.getString(_prefKeyAiApiKey) ?? '';
      _aiEndpoint =
          prefs.getString(_prefKeyAiEndpoint) ??
          'https://api.openai.com/v1/audio/transcriptions';
    } catch (_) {}

    if (!ref.mounted) return;
    final current = state.currentLesson;
    int matchedIdx = allHotspots.indexWhere(
      (h) =>
          h.surahNumber == current.surahNumber &&
          h.ayahNumber == current.ayahNumber,
    );
    if (matchedIdx < 0) matchedIdx = 0;

    state = state.copyWith(
      availableHotspots: allHotspots,
      currentHotspotIndex: matchedIdx,
      hasConfiguredAiKey: _aiApiKey.trim().isNotEmpty,
    );
  }

  /// Dipanggil langsung saat anak menekan tombol "Ngaji" dari ayat aktif di Mushaf!
  void openFromMushafHotspot({
    required int pageNumber,
    required AyahHotspot hotspot,
  }) {
    unawaited(_micService.stopUstadzExample());
    unawaited(_micService.stopRecordedPlayback());

    final lesson = ArabicTajwidAnalyzer.buildLessonForAyah(
      surahNumber: hotspot.surahNumber,
      surahName: hotspot.surahNameLatin,
      ayahNumber: hotspot.ayahNumber,
      arabicText: hotspot.arabicSnippet,
    );

    final idx = state.availableHotspots.indexWhere((h) => h.id == hotspot.id);

    state = state.copyWith(
      currentLesson: lesson,
      currentHotspotIndex: idx >= 0 ? idx : state.currentHotspotIndex,
      sourceMushafPage: pageNumber,
      selectedWordIndex: 0,
      clearEvaluation: true,
    );
  }

  /// Memilih ayat mana saja dari daftar seluruh Juz 30.
  void selectHotspotByIndex(int index) {
    if (index < 0 || index >= state.availableHotspots.length) return;
    unawaited(_micService.stopUstadzExample());
    unawaited(_micService.stopRecordedPlayback());

    final h = state.availableHotspots[index];
    final lesson = ArabicTajwidAnalyzer.buildLessonForAyah(
      surahNumber: h.surahNumber,
      surahName: h.surahNameLatin,
      ayahNumber: h.ayahNumber,
      arabicText: h.arabicSnippet,
    );

    state = state.copyWith(
      currentLesson: lesson,
      currentHotspotIndex: index,
      selectedWordIndex: 0,
      clearEvaluation: true,
    );
  }

  void nextAyah() {
    if (state.canGoNextAyah) {
      selectHotspotByIndex(state.currentHotspotIndex + 1);
    }
  }

  void previousAyah() {
    if (state.canGoPreviousAyah) {
      selectHotspotByIndex(state.currentHotspotIndex - 1);
    }
  }

  String get currentAiEndpoint => _aiEndpoint;

  Future<void> saveAiSttConfig({
    required String apiKey,
    required String endpointUrl,
  }) async {
    _aiApiKey = apiKey.trim();
    final trimmedUrl = endpointUrl.trim();
    if (trimmedUrl.isNotEmpty) {
      _aiEndpoint = trimmedUrl;
    }
    state = state.copyWith(hasConfiguredAiKey: _aiApiKey.isNotEmpty);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKeyAiApiKey, _aiApiKey);
      await prefs.setString(_prefKeyAiEndpoint, _aiEndpoint);
    } catch (_) {}
  }

  void selectWordForTip(int wordIdx) {
    state = state.copyWith(selectedWordIndex: wordIdx);
  }

  void toggleTartilSlowMode() {
    state = state.copyWith(tartilSlowMode: !state.tartilSlowMode);
  }

  Future<void> togglePlayUstadzExample() async {
    if (state.isPlayingUstadz) {
      await _micService.stopUstadzExample();
      return;
    }
    final lesson = state.currentLesson;
    await _micService.playUstadzExample(
      surahNumber: lesson.surahNumber,
      ayahNumber: lesson.ayahNumber,
      speed: state.tartilSlowMode ? 0.75 : 1.0,
    );
  }

  Future<bool> startOpenMic() async {
    final ok = await _micService.startOpenMicRecording();
    if (ok) {
      state = state.copyWith(
        isRecordingMic: true,
        micLevel: 0.15,
        clearEvaluation: true,
      );
    }
    return ok;
  }

  Future<void> stopAndEvaluateOpenMic() async {
    state = state.copyWith(isRecordingMic: false, isEvaluating: true);
    final rec = await _micService.stopOpenMicRecording();

    final evaluator = HybridAiAndLocalRecitationEvaluator(
      localFallback: _localEvaluator,
      apiKey: _aiApiKey,
      endpointUrl: _aiEndpoint,
    );

    final result = await evaluator.evaluate(
      lesson: state.currentLesson,
      audioFilePath: rec.filePath,
      recordedDurationMs: rec.durationMs,
      peakAmplitudeDb: rec.peakDb,
    );

    await _applyEvaluationAndReward(result, audioPath: rec.filePath);
  }

  Future<void> runSampleEvaluation({required bool simulateMistakes}) async {
    final lesson = state.currentLesson;
    String simulatedTranscript;
    int simulatedDuration;

    if (!simulateMistakes) {
      simulatedTranscript = lesson.fullArabic;
      simulatedDuration = lesson.expectedDurationMs;
    } else {
      final keepCount = lesson.words.length > 1 ? lesson.words.length - 1 : 0;
      final partialWords = lesson.words
          .take(keepCount)
          .map((w) => w.arabicWord)
          .join(' ');
      simulatedTranscript = partialWords;
      simulatedDuration = (lesson.expectedDurationMs * 0.62).round();
    }

    final result = _localEvaluator.evaluateFromTranscript(
      lesson: lesson,
      transcript: simulatedTranscript,
      recordedDurationMs: simulatedDuration,
      sourceLabel: 'Evaluasi Lokal (Uji Cepat)',
    );
    await _applyEvaluationAndReward(result);
  }

  Future<void> _applyEvaluationAndReward(
    RecitationEvaluationResult result, {
    String? audioPath,
  }) async {
    final earnedStars = result.score >= 85 ? 10 : 5;
    ref
        .read(gamificationProvider.notifier)
        .completeDailySession(earnedStars: earnedStars, earnedCoins: 3);

    // Jika bacaan anak sangat baik (>=85), catat pula ke riwayat hafalan hari ini!
    if (result.score >= 85) {
      final lesson = state.currentLesson;
      await ref
          .read(mushafSessionProvider.notifier)
          .markAyahMemorizedState(
            surahNumber: lesson.surahNumber,
            surahNameLatin: lesson.surahName,
            ayahNumber: lesson.ayahNumber,
          );
    }

    if (!ref.mounted) return;
    state = state.copyWith(
      isEvaluating: false,
      latestAudioPath: audioPath ?? state.latestAudioPath,
      evaluationResult: result,
    );
  }

  Future<void> togglePlayMyRecordedVoice() async {
    final path = state.latestAudioPath;
    if (path == null) return;
    if (state.isPlayingMyVoice) {
      await _micService.stopRecordedPlayback();
    } else {
      await _micService.playRecordedAttempt(path);
    }
  }
}
