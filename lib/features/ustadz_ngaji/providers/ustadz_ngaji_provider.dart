import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/arabic_tajwid_analyzer.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../../mushaf/data/models/ayah_hotspot_model.dart';
import '../../mushaf/data/models/quran_page_model.dart';
import '../../mushaf/data/repositories/mushaf_repository.dart';
import '../../mushaf/domain/mushaf_session_state.dart';
import '../../mushaf/providers/mushaf_providers.dart';
import '../../mushaf/services/ayah_audio_cache.dart';
import '../../mushaf/services/mushaf_audio_service.dart';
import '../data/tajwid_lessons_catalog.dart';
import '../domain/recitation_evaluation.dart';
import '../domain/tajwid_lesson_models.dart';
import '../services/open_mic_session_service.dart';
import '../services/recitation_evaluator.dart';

@immutable
class UstadzNgajiState {
  static const String defaultQariName = 'Syaikh Abdurrahman As-Sudais';

  const UstadzNgajiState({
    required this.currentLesson,
    required this.availableHotspots,
    required this.allSurahs,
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
    this.qariName = defaultQariName,
    this.isCurrentAyahCached = false,
    this.scopePage,
    this.audioNoticeMessage,
    this.audioNoticeSerial = 0,
    this.latestAudioPath,
    this.evaluationResult,
  });

  final UstadzAyahLesson currentLesson;
  final List<AyahHotspot> availableHotspots;
  final List<SurahInfo> allSurahs;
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
  final String qariName;
  final bool isCurrentAyahCached;
  final int? scopePage;
  final String? audioNoticeMessage;
  final int audioNoticeSerial;
  final String? latestAudioPath;
  final RecitationEvaluationResult? evaluationResult;

  int get currentJuz => MushafRepository.juzForPage(sourceMushafPage ?? 1);

  bool get canGoPreviousAyah =>
      currentHotspotIndex > 0 ||
      (scopePage != null
          ? scopePage! > MushafRepository.minMushafPage
          : currentLesson.surahNumber > 1);

  bool get canGoNextAyah =>
      (availableHotspots.isNotEmpty &&
          currentHotspotIndex < availableHotspots.length - 1) ||
      (scopePage != null
          ? scopePage! < MushafRepository.maxMushafPage
          : currentLesson.surahNumber < 114);

  factory UstadzNgajiState.initial() {
    return UstadzNgajiState(
      currentLesson: TajwidLessonsCatalog.lessons.first,
      availableHotspots: const [],
      allSurahs: const [],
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
    List<SurahInfo>? allSurahs,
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
    String? qariName,
    bool? isCurrentAyahCached,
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
      allSurahs: allSurahs ?? this.allSurahs,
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
      qariName: qariName ?? this.qariName,
      isCurrentAyahCached: isCurrentAyahCached ?? this.isCurrentAyahCached,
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

  late final MushafAudioService _sudaisAudioService;
  late final OpenMicSessionService _micService;
  final LocalRecitationEvaluator _localEvaluator =
      const LocalRecitationEvaluator();
  String _aiApiKey = '';
  String _aiEndpoint = 'https://api.openai.com/v1/audio/transcriptions';

  @override
  UstadzNgajiState build() {
    _sudaisAudioService = MushafAudioService()
      ..onPlayingChanged = (playing) {
        if (!ref.mounted) return;
        if (state.isPlayingUstadz != playing) {
          state = state.copyWith(isPlayingUstadz: playing);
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
      unawaited(_sudaisAudioService.dispose());
      unawaited(_micService.dispose());
    });

    // Sinkron dengan posisi halaman Mushaf 30 Juz (1–604).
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

  Future<void> _refreshCacheIndicator(int surah, int ayah) async {
    final cached = await AyahAudioCache.cachedPath(surah, ayah);
    if (!ref.mounted) return;
    if (state.currentLesson.surahNumber == surah &&
        state.currentLesson.ayahNumber == ayah) {
      state = state.copyWith(isCurrentAyahCached: cached != null);
    }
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
    state = state.copyWith(
      allSurahs: repo.surahs,
      hasConfiguredAiKey: _aiApiKey.trim().isNotEmpty,
    );

    // Buka penuh seluruh 30 Juz (halaman 1–604) mulai dari halaman aktif Mushaf.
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
    unawaited(_sudaisAudioService.stopMurottal());
    unawaited(_micService.stopUstadzExample());
    unawaited(_micService.stopRecordedPlayback());
    final safeIdx = index.clamp(0, hotspots.length - 1);
    final activeHotspot = hotspots[safeIdx];
    final lesson = _lessonFor(activeHotspot);
    state = state.copyWith(
      currentLesson: lesson,
      availableHotspots: hotspots,
      currentHotspotIndex: safeIdx,
      sourceMushafPage: sourcePage,
      scopePage: scopePage,
      clearScopePage: scopePage == null,
      selectedWordIndex: 0,
      isPlayingUstadz: false,
      clearEvaluation: true,
    );
    unawaited(_refreshCacheIndicator(lesson.surahNumber, lesson.ayahNumber));
  }

  /// Memuat seluruh ayat pada halaman Mushaf [page] (1–604, penuh 30 Juz).
  Future<void> loadPage(
    int page, {
    bool selectLast = false,
    bool syncMushaf = true,
    AyahHotspot? focus,
  }) async {
    final p = page.clamp(
      MushafRepository.minMushafPage,
      MushafRepository.maxMushafPage,
    );
    final repo = ref.read(mushafRepositoryProvider);
    await repo.ensureInitialized();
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
    if (state.allSurahs.isEmpty && repo.surahs.isNotEmpty) {
      state = state.copyWith(allSurahs: repo.surahs);
    }
    _applyScope(hs, index: idx, sourcePage: p, scopePage: p);
    if (syncMushaf) {
      ref.read(mushafSessionProvider.notifier).setPage(p, playSfx: false);
    }
  }

  /// Lompat langsung ke awal Juz mana saja (Juz 1–30 terbuka penuh).
  Future<void> loadJuz(int juzNumber) async {
    final clampedJuz = juzNumber.clamp(1, 30);
    final startPage = MushafRepository.juzStartPages[clampedJuz - 1];
    await loadPage(startPage);
  }

  /// Memuat seluruh ayat satu surah (1–114 terbuka penuh lintas 30 Juz).
  Future<void> loadSurah(
    int surahNumber, {
    int initialAyah = 1,
    bool selectLast = false,
  }) async {
    final repo = ref.read(mushafRepositoryProvider);
    await repo.ensureInitialized();
    final info = repo.surahByNumber(surahNumber.clamp(1, 114));
    if (info == null) return;
    final pages = await repo.getStitchedPages(info.startPage, info.endPage);
    if (!ref.mounted) return;
    final seen = <String>{};
    final hs = <AyahHotspot>[
      for (final pg in pages)
        for (final h in pg.hotspots)
          if (h.surahNumber == info.number && seen.add(h.ayahKey)) h,
    ];
    if (hs.isEmpty) return;

    int targetIndex = 0;
    if (selectLast) {
      targetIndex = hs.length - 1;
    } else if (initialAyah > 1) {
      final found = hs.indexWhere((h) => h.ayahNumber == initialAyah);
      if (found >= 0) targetIndex = found;
    }

    if (state.allSurahs.isEmpty && repo.surahs.isNotEmpty) {
      state = state.copyWith(allSurahs: repo.surahs);
    }
    _applyScope(hs, index: targetIndex, sourcePage: info.startPage);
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
    unawaited(loadPage(pageNumber, syncMushaf: false, focus: hotspot));
  }

  /// Memilih ayat mana saja dari daftar latihan aktif.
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
    } else if (state.scopePage != null &&
        state.scopePage! < MushafRepository.maxMushafPage) {
      unawaited(loadPage(state.scopePage! + 1));
    } else if (state.scopePage == null &&
        state.currentLesson.surahNumber < 114) {
      unawaited(loadSurah(state.currentLesson.surahNumber + 1));
    }
  }

  void previousAyah() {
    if (state.currentHotspotIndex > 0) {
      selectHotspotByIndex(state.currentHotspotIndex - 1);
    } else if (state.scopePage != null &&
        state.scopePage! > MushafRepository.minMushafPage) {
      unawaited(loadPage(state.scopePage! - 1, selectLast: true));
    } else if (state.scopePage == null && state.currentLesson.surahNumber > 1) {
      unawaited(
        loadSurah(state.currentLesson.surahNumber - 1, selectLast: true),
      );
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
    final nextSlow = !state.tartilSlowMode;
    state = state.copyWith(tartilSlowMode: nextSlow);
    if (state.isPlayingUstadz) {
      unawaited(_sudaisAudioService.setPlaybackSpeed(nextSlow ? 0.75 : 1.0));
    }
  }

  /// Memutar contoh bacaan default Syaikh Abdurrahman As-Sudais
  /// melalui `MushafAudioService` + `AyahAudioCache` (everyayah.com, 30 Juz penuh).
  Future<void> togglePlayUstadzExample() async {
    if (state.isPlayingUstadz) {
      await _sudaisAudioService.stopMurottal();
      if (ref.mounted) {
        state = state.copyWith(isPlayingUstadz: false);
      }
      return;
    }

    await _micService.stopRecordedPlayback();
    final lesson = state.currentLesson;
    final repo = ref.read(mushafRepositoryProvider);
    final streamingUrls = repo.resolveStreamingAyahUrls(
      qari: QariProfile.adultMurattal,
      surahNumber: lesson.surahNumber,
      ayahNumber: lesson.ayahNumber,
    );

    final result = await _sudaisAudioService.playAyahSmart(
      surahNumber: lesson.surahNumber,
      ayahNumber: lesson.ayahNumber,
      // Prioritaskan cache Syaikh As-Sudais (AyahAudioCache) & streaming everyayah.com
      bundledAssetPath: null,
      streamingUrls: streamingUrls,
      repeatCount: AyahRepeatCount.once,
      speed: state.tartilSlowMode ? 0.75 : 1.0,
    );

    if (!ref.mounted) return;
    unawaited(
      _refreshCacheIndicator(lesson.surahNumber, lesson.ayahNumber),
    );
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
    await _sudaisAudioService.stopMurottal();
    final ok = await _micService.startOpenMicRecording();
    if (ok) {
      state = state.copyWith(
        isPlayingUstadz: false,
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
        .completeDailySession(
          earnedStars: earnedStars,
          earnedCoins: 3,
          fromNgajiEvaluation: true,
        );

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
      await _sudaisAudioService.stopMurottal();
      await _micService.playRecordedAttempt(path);
    }
  }
}
