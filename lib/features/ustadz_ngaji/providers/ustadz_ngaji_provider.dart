import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/arabic_tajwid_analyzer.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../../mushaf/data/models/ayah_hotspot_model.dart';
import '../../mushaf/data/repositories/mushaf_repository.dart';
import '../../mushaf/providers/mushaf_providers.dart';
import '../../mushaf/services/mushaf_audio_service.dart';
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
    this.scopePage,
    this.audioNoticeMessage,
    this.audioNoticeSerial = 0,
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
  final int? scopePage;
  final String? audioNoticeMessage;
  final int audioNoticeSerial;
  final String? latestAudioPath;
  final RecitationEvaluationResult? evaluationResult;

  bool get canGoPreviousAyah =>
      currentHotspotIndex > 0 || (scopePage != null && scopePage! > 1);
  bool get canGoNextAyah =>
      (availableHotspots.isNotEmpty &&
          currentHotspotIndex < availableHotspots.length - 1) ||
      (scopePage != null && scopePage! < 604);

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
    int? scopePage,
    bool clearScopePage = false,
    String? audioNoticeMessage,
    int? audioNoticeSerial,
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
      scopePage: clearScopePage ? null : (scopePage ?? this.scopePage),
      audioNoticeMessage: audioNoticeMessage ?? this.audioNoticeMessage,
      audioNoticeSerial: audioNoticeSerial ?? this.audioNoticeSerial,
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

    // Sinkron dengan posisi terakhir dibaca di Mushaf (1–604).
    ref.listen<int>(mushafSessionProvider.select((s) => s.currentPage), (
      prev,
      next,
    ) {
      if (next != state.sourceMushafPage) {
        unawaited(loadPage(next, syncMushaf: false));
      }
    });

    Future.microtask(() {
      if (!ref.mounted) return;
      unawaited(_initializeAllMushafAyahsAndConfig());
    });
    return UstadzNgajiState.initial();
  }

  UstadzAyahLesson _lessonFor(AyahHotspot h) {
    return ArabicTajwidAnalyzer.buildLessonForAyah(
      surahNumber: h.surahNumber,
      surahName: h.surahNameLatin,
      ayahNumber: h.ayahNumber,
      arabicText: h.arabicSnippet,
    );
  }

  Future<void> _initializeAllMushafAyahsAndConfig() async {
    final repo = ref.read(mushafRepositoryProvider);
    await repo.ensureInitialized();

    try {
      final prefs = await SharedPreferences.getInstance();
      _aiApiKey = prefs.getString(_prefKeyAiApiKey) ?? '';
      _aiEndpoint =
          prefs.getString(_prefKeyAiEndpoint) ??
          'https://api.openai.com/v1/audio/transcriptions';
    } catch (_) {}

    if (!ref.mounted) return;
    state = state.copyWith(hasConfiguredAiKey: _aiApiKey.trim().isNotEmpty);

    // Mulai dari posisi terakhir dibaca di Mushaf (bebas halaman 1\u2013604).
    if (state.sourceMushafPage == null) {
      await loadPage(
        ref.read(mushafSessionProvider).currentPage,
        syncMushaf: false,
      );
    }
  }

  void _applyScope(
    List<AyahHotspot> hotspots, {
    required int index,
    required int sourcePage,
    int? scopePage,
  }) {
    unawaited(_micService.stopUstadzExample());
    unawaited(_micService.stopRecordedPlayback());
    final safeIdx = index.clamp(0, hotspots.length - 1);
    state = state.copyWith(
      currentLesson: _lessonFor(hotspots[safeIdx]),
      availableHotspots: hotspots,
      currentHotspotIndex: safeIdx,
      sourceMushafPage: sourcePage,
      scopePage: scopePage,
      clearScopePage: scopePage == null,
      selectedWordIndex: 0,
      clearEvaluation: true,
    );
  }

  /// Memuat seluruh ayat pada halaman Mushaf [page] (1\u2013604).
  Future<void> loadPage(
    int page, {
    bool selectLast = false,
    bool syncMushaf = true,
    AyahHotspot? focus,
  }) async {
    final p = page.clamp(1, 604);
    final repo = ref.read(mushafRepositoryProvider);
    final pages = await repo.getStitchedPages(p, p);
    if (!ref.mounted || pages.isEmpty) return;
    final hs = pages.first.hotspots;
    if (hs.isEmpty) return;
    var idx = selectLast ? hs.length - 1 : 0;
    if (focus != null) {
      final f = hs.indexWhere(
        (h) =>
            h.surahNumber == focus.surahNumber &&
            h.ayahNumber == focus.ayahNumber,
      );
      if (f >= 0) idx = f;
    }
    _applyScope(hs, index: idx, sourcePage: p, scopePage: p);
    if (syncMushaf) {
      ref.read(mushafSessionProvider.notifier).setPage(p, playSfx: false);
    }
  }

  /// Memuat seluruh ayat satu surah (1\u2013114).
  Future<void> loadSurah(int surahNumber) async {
    final repo = ref.read(mushafRepositoryProvider);
    await repo.ensureInitialized();
    final info = repo.surahByNumber(surahNumber);
    if (info == null) return;
    final pages = await repo.getStitchedPages(info.startPage, info.endPage);
    if (!ref.mounted) return;
    final seen = <String>{};
    final hs = <AyahHotspot>[
      for (final pg in pages)
        for (final h in pg.hotspots)
          if (h.surahNumber == surahNumber && seen.add(h.ayahKey)) h,
    ];
    if (hs.isEmpty) return;
    _applyScope(hs, index: 0, sourcePage: info.startPage);
    ref
        .read(mushafSessionProvider.notifier)
        .setPage(info.startPage, playSfx: false);
  }

  /// Dipanggil langsung saat anak menekan tombol "Ngaji" dari ayat aktif di Mushaf.
  void openFromMushafHotspot({
    required int pageNumber,
    required AyahHotspot hotspot,
    List<AyahHotspot> pageHotspots = const [],
  }) {
    final hs = pageHotspots.isNotEmpty ? pageHotspots : [hotspot];
    var idx = hs.indexWhere(
      (h) =>
          h.surahNumber == hotspot.surahNumber &&
          h.ayahNumber == hotspot.ayahNumber,
    );
    if (idx < 0) idx = 0;
    _applyScope(hs, index: idx, sourcePage: pageNumber, scopePage: pageNumber);
    // Muat ulang dengan teks ayat lengkap (ayat lintas halaman tergabung).
    unawaited(loadPage(pageNumber, syncMushaf: false, focus: hotspot));
  }

  /// Memilih ayat mana saja dari daftar latihan.
  void selectHotspotByIndex(int index) {
    if (index < 0 || index >= state.availableHotspots.length) return;
    _applyScope(
      state.availableHotspots,
      index: index,
      sourcePage: state.sourceMushafPage ?? 1,
      scopePage: state.scopePage,
    );
  }

  void nextAyah() {
    if (state.currentHotspotIndex < state.availableHotspots.length - 1) {
      selectHotspotByIndex(state.currentHotspotIndex + 1);
    } else if (state.scopePage != null && state.scopePage! < 604) {
      unawaited(loadPage(state.scopePage! + 1));
    }
  }

  void previousAyah() {
    if (state.currentHotspotIndex > 0) {
      selectHotspotByIndex(state.currentHotspotIndex - 1);
    } else if (state.scopePage != null && state.scopePage! > 1) {
      unawaited(loadPage(state.scopePage! - 1, selectLast: true));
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
    final qari = ref.read(mushafSessionProvider).qariProfile;
    final result = await _micService.playUstadzExample(
      surahNumber: lesson.surahNumber,
      ayahNumber: lesson.ayahNumber,
      speed: state.tartilSlowMode ? 0.75 : 1.0,
      qari: qari,
    );

    if (!ref.mounted) return;
    if (result == AyahAudioPlayResult.unavailableOffline) {
      state = state.copyWith(
        isPlayingUstadz: false,
        audioNoticeMessage: MushafRepository.buildOfflineAudioNotice(
          surahLabel: lesson.surahName,
          ayahNumber: lesson.ayahNumber,
        ),
        audioNoticeSerial: state.audioNoticeSerial + 1,
      );
    }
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
