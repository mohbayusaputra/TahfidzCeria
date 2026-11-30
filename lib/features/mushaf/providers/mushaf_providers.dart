import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/utils/streak_date_helper.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../data/models/ayah_hotspot_model.dart';
import '../data/repositories/memorization_history_service.dart';
import '../data/repositories/mushaf_repository.dart';
import '../domain/mushaf_session_state.dart';
import '../services/mushaf_audio_service.dart';
import '../services/voice_recorder_service.dart';

final mushafRepositoryProvider = Provider<MushafRepository>((ref) {
  return MushafRepository();
});

final memorizationHistoryServiceProvider = Provider<MemorizationHistoryService>(
  (ref) => const MemorizationHistoryService(),
);

final mushafSessionProvider =
    NotifierProvider<MushafSessionNotifier, MushafSessionState>(
      MushafSessionNotifier.new,
    );

class MushafSessionNotifier extends Notifier<MushafSessionState> {
  static const _prefKeyLastPage = 'mushaf_last_page';
  static const _prefKeyPaperTheme = 'mushaf_paper_theme';
  static const _prefKeyQari = 'mushaf_qari_id';
  static const _prefKeyUse3dFlip = 'mushaf_use_3d_flip';
  static const _prefKeyPaperSfx = 'mushaf_paper_sfx';
  static const _prefKeyTajwidMode = 'mushaf_tajwid_color_mode';

  late final MushafAudioService _audioService;
  late final VoiceRecorderService _recorderService;
  List<AyahHotspot> _activeRangePlaylist = const [];

  @override
  MushafSessionState build() {
    _audioService = MushafAudioService()
      ..onPlayingChanged = _handlePlayingChanged
      ..onSequenceIndexChanged = _handleSequenceIndexChanged
      ..onVoicePlaybackChanged = _handleVoicePlaybackChanged;
    _recorderService = VoiceRecorderService();

    ref.onDispose(() {
      unawaited(_audioService.dispose());
      unawaited(_recorderService.dispose());
    });

    unawaited(_initializeAsync());
    return MushafSessionState.initial();
  }

  Future<void> _initializeAsync() async {
    final repo = ref.read(mushafRepositoryProvider);
    await repo.ensureInitialized();

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPage =
          prefs.getInt(_prefKeyLastPage) ?? MushafRepository.juz30EndPage;
      final savedTheme = MushafPaperTheme.fromId(
        prefs.getString(_prefKeyPaperTheme),
      );
      final savedQariId = prefs.getString(_prefKeyQari);
      final savedQari = QariProfile.values.firstWhere(
        (q) => q.id == savedQariId,
        orElse: () => QariProfile.childFriendly,
      );
      final use3d = prefs.getBool(_prefKeyUse3dFlip) ?? true;
      final sfx = prefs.getBool(_prefKeyPaperSfx) ?? true;
      final tajwidMode = prefs.getBool(_prefKeyTajwidMode) ?? false;

      final historyMap = await ref
          .read(memorizationHistoryServiceProvider)
          .loadRecordsMap();

      final initialPage = savedPage.clamp(
        MushafRepository.juz30StartPage,
        MushafRepository.juz30EndPage,
      );
      final pageData = repo.getPageSync(initialPage);

      if (!ref.mounted) return;
      state = state.copyWith(
        isInitialized: true,
        currentPage: initialPage,
        paperTheme: savedTheme,
        qariProfile: savedQari,
        use3dPageFlip: use3d,
        enablePaperSfx: sfx,
        tajwidColorMode: tajwidMode,
        memorizedAyahKeys: historyMap.keys.toSet(),
        selectedHotspot: pageData.hotspots.isNotEmpty
            ? pageData.hotspots.first
            : null,
      );
    } catch (_) {
      if (!ref.mounted) return;
      final pageData = repo.getPageSync(state.currentPage);
      state = state.copyWith(
        isInitialized: true,
        selectedHotspot: pageData.hotspots.isNotEmpty
            ? pageData.hotspots.first
            : null,
      );
    }
  }

  void _handlePlayingChanged(bool isPlaying) {
    if (!ref.mounted) return;
    if (state.isPlayingAudio != isPlaying) {
      state = state.copyWith(isPlayingAudio: isPlaying);
    }
  }

  void _handleSequenceIndexChanged(int seqIndex) {
    if (!ref.mounted || !state.isRangeLoopActive) return;
    if (seqIndex >= 0 && seqIndex < _activeRangePlaylist.length) {
      final currentHotspot = _activeRangePlaylist[seqIndex];
      if (state.selectedHotspot?.id != currentHotspot.id) {
        state = state.copyWith(selectedHotspot: currentHotspot);
      }
    }
  }

  void _handleVoicePlaybackChanged(bool isPlayingVoice) {
    if (!ref.mounted) return;
    if (state.isPlayingRecordedVoice != isPlayingVoice) {
      state = state.copyWith(isPlayingRecordedVoice: isPlayingVoice);
    }
  }

  Future<void> _persistString(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {}
  }

  Future<void> _persistBool(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (_) {}
  }

  Future<void> _persistInt(String key, int value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(key, value);
    } catch (_) {}
  }

  void setPage(int pageNumber, {bool playSfx = true}) {
    final target = pageNumber.clamp(
      MushafRepository.juz30StartPage,
      MushafRepository.juz30EndPage,
    );
    if (target == state.currentPage) return;

    final repo = ref.read(mushafRepositoryProvider);
    final pageData = repo.getPageSync(target);

    state = state.copyWith(
      currentPage: target,
      peekedHotspotIds: <String>{},
      isRangeLoopActive: false,
      clearRange: true,
      selectedHotspot: pageData.hotspots.isNotEmpty
          ? pageData.hotspots.first
          : null,
      clearSelectedHotspot: pageData.hotspots.isEmpty,
    );

    unawaited(_audioService.stopMurottal());
    if (playSfx && state.enablePaperSfx) {
      unawaited(_audioService.playPaperFlipSfx());
    }
    unawaited(_persistInt(_prefKeyLastPage, target));
  }

  Future<void> onTapHotspot(AyahHotspot hotspot) async {
    Set<String> updatedPeeked = state.peekedHotspotIds;
    if (state.hideVersesMode) {
      updatedPeeked = {...state.peekedHotspotIds};
      if (updatedPeeked.contains(hotspot.id)) {
        updatedPeeked.remove(hotspot.id);
      } else {
        updatedPeeked.add(hotspot.id);
      }
    }

    _activeRangePlaylist = const [];
    state = state.copyWith(
      selectedHotspot: hotspot,
      peekedHotspotIds: updatedPeeked,
      isRangeLoopActive: false,
      clearRange: true,
    );

    final repo = ref.read(mushafRepositoryProvider);
    final assetPath = repo.resolveAyahAudioAsset(
      qari: state.qariProfile,
      surahNumber: hotspot.surahNumber,
      ayahNumber: hotspot.ayahNumber,
    );

    await _audioService.playSingleAyah(
      assetPath: assetPath,
      repeatCount: state.repeatCount,
      speed: state.playbackSpeed,
    );
  }

  Future<void> togglePlayPauseCurrent() async {
    if (state.isPlayingAudio) {
      await _audioService.togglePlayPause();
      return;
    }

    final current = state.selectedHotspot;
    if (current == null) return;

    final repo = ref.read(mushafRepositoryProvider);
    final assetPath = repo.resolveAyahAudioAsset(
      qari: state.qariProfile,
      surahNumber: current.surahNumber,
      ayahNumber: current.ayahNumber,
    );
    await _audioService.playSingleAyah(
      assetPath: assetPath,
      repeatCount: state.repeatCount,
      speed: state.playbackSpeed,
    );
  }

  Future<void> startRangeRepeat({
    required int surahNumber,
    required int startAyah,
    required int endAyah,
    required List<AyahHotspot> pageHotspots,
  }) async {
    final lo = startAyah <= endAyah ? startAyah : endAyah;
    final hi = startAyah <= endAyah ? endAyah : startAyah;

    final filtered = pageHotspots
        .where(
          (h) =>
              h.surahNumber == surahNumber &&
              h.ayahNumber >= lo &&
              h.ayahNumber <= hi,
        )
        .toList();
    if (filtered.isEmpty) return;

    _activeRangePlaylist = filtered;
    state = state.copyWith(
      isRangeLoopActive: true,
      rangeStartAyah: lo,
      rangeEndAyah: hi,
      selectedHotspot: filtered.first,
    );

    final repo = ref.read(mushafRepositoryProvider);
    final paths = filtered
        .map(
          (h) => repo.resolveAyahAudioAsset(
            qari: state.qariProfile,
            surahNumber: h.surahNumber,
            ayahNumber: h.ayahNumber,
          ),
        )
        .toList();

    await _audioService.playAyahRange(
      assetPaths: paths,
      speed: state.playbackSpeed,
    );
  }

  Future<void> stopAudio() async {
    _activeRangePlaylist = const [];
    state = state.copyWith(isRangeLoopActive: false, clearRange: true);
    await _audioService.stopMurottal();
  }

  void cycleRepeatCount() {
    state = state.copyWith(repeatCount: state.repeatCount.next);
  }

  Future<void> setPlaybackSpeed(double speed) async {
    state = state.copyWith(playbackSpeed: speed);
    await _audioService.setPlaybackSpeed(speed);
  }

  void setPaperTheme(MushafPaperTheme theme) {
    state = state.copyWith(paperTheme: theme);
    unawaited(_persistString(_prefKeyPaperTheme, theme.id));
  }

  void setQariProfile(QariProfile profile) {
    state = state.copyWith(qariProfile: profile);
    unawaited(_persistString(_prefKeyQari, profile.id));
  }

  void setUse3dPageFlip(bool enabled) {
    state = state.copyWith(use3dPageFlip: enabled);
    unawaited(_persistBool(_prefKeyUse3dFlip, enabled));
  }

  void setEnablePaperSfx(bool enabled) {
    state = state.copyWith(enablePaperSfx: enabled);
    unawaited(_persistBool(_prefKeyPaperSfx, enabled));
  }

  void toggleTajwidColorMode() {
    final next = !state.tajwidColorMode;
    state = state.copyWith(tajwidColorMode: next);
    unawaited(_persistBool(_prefKeyTajwidMode, next));
  }

  void toggleHideVersesMode() {
    final next = !state.hideVersesMode;
    state = state.copyWith(
      hideVersesMode: next,
      peekedHotspotIds: <String>{},
    );
  }

  void closeAllPeekedVerses() {
    state = state.copyWith(peekedHotspotIds: <String>{});
  }

  void setZoomedOrMultiTouch(bool active) {
    if (state.isZoomedOrMultiTouch != active) {
      state = state.copyWith(isZoomedOrMultiTouch: active);
    }
  }

  /// Menandai ayat aktif sebagai "Sudah Hafal" lengkap dengan stempel tanggal
  /// agar langsung diprioritaskan di Mini-Games murajaah!
  Future<bool> toggleMemorizedCurrentAyah() async {
    final current = state.selectedHotspot;
    if (current == null) return false;

    return markAyahMemorizedState(
      surahNumber: current.surahNumber,
      surahNameLatin: current.surahNameLatin,
      ayahNumber: current.ayahNumber,
      toggleIfAlreadyPresent: true,
    );
  }

  Future<bool> markAyahMemorizedState({
    required int surahNumber,
    required String surahNameLatin,
    required int ayahNumber,
    bool toggleIfAlreadyPresent = false,
  }) async {
    final key = '$surahNumber:$ayahNumber';
    final updated = {...state.memorizedAyahKeys};
    final historyService = ref.read(memorizationHistoryServiceProvider);

    if (updated.contains(key)) {
      if (!toggleIfAlreadyPresent) {
        // Perbarui tanggal menjadi hari ini agar naik ke prioritas utama murajaah
        await historyService.upsertRecord(
          MemorizationRecord(
            ayahKey: key,
            surahNumber: surahNumber,
            surahNameLatin: surahNameLatin,
            ayahNumber: ayahNumber,
            memorizedDateIso: StreakDateHelper.toIsoDate(DateTime.now()),
          ),
        );
        return true;
      }
      updated.remove(key);
      state = state.copyWith(memorizedAyahKeys: updated);
      await historyService.removeRecord(key);
      return false;
    }

    updated.add(key);
    state = state.copyWith(memorizedAyahKeys: updated);
    await historyService.upsertRecord(
      MemorizationRecord(
        ayahKey: key,
        surahNumber: surahNumber,
        surahNameLatin: surahNameLatin,
        ayahNumber: ayahNumber,
        memorizedDateIso: StreakDateHelper.toIsoDate(DateTime.now()),
      ),
    );
    ref
        .read(gamificationProvider.notifier)
        .completeDailySession(
          earnedStars: 5,
          earnedCoins: 2,
          fromMemorizedAyah: true,
        );
    return true;
  }

  Future<bool> startSelfCheckRecording() async {
    await _audioService.stopMurottal();
    await _audioService.stopVoicePlayback();
    final ok = await _recorderService.startRecording();
    if (ok) {
      state = state.copyWith(isRecordingVoice: true);
    }
    return ok;
  }

  Future<String?> stopSelfCheckRecording() async {
    final savedPath = await _recorderService.stopRecording();
    state = state.copyWith(
      isRecordingVoice: false,
      latestRecordingPath: savedPath,
    );
    return savedPath;
  }

  Future<void> playMyRecordedVoice() async {
    final path = state.latestRecordingPath;
    if (path == null) return;
    if (state.isPlayingRecordedVoice) {
      await _audioService.stopVoicePlayback();
    } else {
      await _audioService.playRecordedVoice(path);
    }
  }
}
