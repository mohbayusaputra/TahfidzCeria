import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/services/structured_arabic_audio_service.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../data/daily_duas_catalog.dart';
import '../domain/dua_item.dart';

@immutable
class DailyDuasState {
  const DailyDuasState({
    required this.selectedCategory,
    required this.isBrowsingCategories,
    required this.memorizationFilter,
    required this.searchQuery,
    required this.memorizedDuaIds,
    required this.availableMp3DuaIds,
    required this.repeatThreeTimes,
    required this.isPlaying,
    this.playingDuaId,
    this.activeAudioMode,
  });

  final DuaCategory selectedCategory;

  /// Saat `true` (dan kolom pencarian kosong), menampilkan Grid Kartu Kategori 3D terlebih dahulu.
  final bool isBrowsingCategories;
  final DuaMemorizationFilter memorizationFilter;
  final String searchQuery;
  final Set<String> memorizedDuaIds;
  final Set<String> availableMp3DuaIds;
  final bool repeatThreeTimes;
  final bool isPlaying;
  final String? playingDuaId;
  final StructuredAudioSourceMode? activeAudioMode;

  bool hasLocalMp3For(String duaId) => availableMp3DuaIds.contains(duaId);

  bool isPlayingDua(String duaId) => isPlaying && playingDuaId == duaId;

  factory DailyDuasState.initial() {
    return const DailyDuasState(
      selectedCategory: DuaCategory.all,
      isBrowsingCategories: true,
      memorizationFilter: DuaMemorizationFilter.all,
      searchQuery: '',
      memorizedDuaIds: <String>{},
      availableMp3DuaIds: <String>{},
      repeatThreeTimes: false,
      isPlaying: false,
    );
  }

  DailyDuasState copyWith({
    DuaCategory? selectedCategory,
    bool? isBrowsingCategories,
    DuaMemorizationFilter? memorizationFilter,
    String? searchQuery,
    Set<String>? memorizedDuaIds,
    Set<String>? availableMp3DuaIds,
    bool? repeatThreeTimes,
    bool? isPlaying,
    String? playingDuaId,
    bool clearPlayingId = false,
    StructuredAudioSourceMode? activeAudioMode,
    bool clearActiveAudioMode = false,
  }) {
    return DailyDuasState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isBrowsingCategories: isBrowsingCategories ?? this.isBrowsingCategories,
      memorizationFilter: memorizationFilter ?? this.memorizationFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      memorizedDuaIds: memorizedDuaIds ?? this.memorizedDuaIds,
      availableMp3DuaIds: availableMp3DuaIds ?? this.availableMp3DuaIds,
      repeatThreeTimes: repeatThreeTimes ?? this.repeatThreeTimes,
      isPlaying: isPlaying ?? this.isPlaying,
      playingDuaId: clearPlayingId ? null : (playingDuaId ?? this.playingDuaId),
      activeAudioMode: clearActiveAudioMode
          ? null
          : (activeAudioMode ?? this.activeAudioMode),
    );
  }
}

final dailyDuasProvider = NotifierProvider<DailyDuasNotifier, DailyDuasState>(
  DailyDuasNotifier.new,
);

class DailyDuasNotifier extends Notifier<DailyDuasState> {
  static const String _prefKeyMemorized = 'hafidz_ceria_memorized_duas_v4';

  late final StructuredArabicAudioService _structuredAudio;
  int _actionSerial = 0;

  @override
  DailyDuasState build() {
    _structuredAudio = StructuredArabicAudioService()
      ..onPlaybackStateChanged = (playingId, mode) {
        if (!ref.mounted) return;
        if (playingId == null) {
          state = state.copyWith(
            isPlaying: false,
            clearPlayingId: true,
            clearActiveAudioMode: true,
          );
        } else {
          state = state.copyWith(
            isPlaying: true,
            playingDuaId: playingId,
            activeAudioMode: mode,
          );
        }
      };

    ref.onDispose(() {
      unawaited(_structuredAudio.dispose());
    });
    unawaited(_loadMemorizedDuas());
    unawaited(_probeAvailableMp3Assets());
    return DailyDuasState.initial();
  }

  Future<void> _probeAvailableMp3Assets() async {
    final found = <String>{};
    for (final dua in DailyDuasCatalog.items) {
      if (await _structuredAudio.hasBundledMp3(dua.audioAsset)) {
        found.add(dua.id);
      }
    }
    if (!ref.mounted) return;
    state = state.copyWith(availableMp3DuaIds: found);
  }

  Future<void> _loadMemorizedDuas() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_prefKeyMemorized) ?? const <String>[];
      if (!ref.mounted) return;
      state = state.copyWith(memorizedDuaIds: list.toSet());
    } catch (_) {}
  }

  /// Membuka daftar judul doa di dalam kategori 3D yang dipilih anak.
  void openCategory(DuaCategory category) {
    unawaited(stopAudio());
    state = state.copyWith(
      selectedCategory: category,
      isBrowsingCategories: false,
    );
  }

  /// Kembali ke tampilan Grid Kartu Kategori 3D.
  void backToCategoryExplorer() {
    unawaited(stopAudio());
    state = state.copyWith(
      isBrowsingCategories: true,
      selectedCategory: DuaCategory.all,
      searchQuery: '',
    );
  }

  void setCategory(DuaCategory category) {
    unawaited(stopAudio());
    state = state.copyWith(
      selectedCategory: category,
      isBrowsingCategories: false,
    );
  }

  void setMemorizationFilter(DuaMemorizationFilter filter) {
    unawaited(stopAudio());
    state = state.copyWith(memorizationFilter: filter);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleRepeatThreeTimes() {
    state = state.copyWith(repeatThreeTimes: !state.repeatThreeTimes);
  }

  /// Memutar doa berdasarkan `duaId` (terikat ID, bukan indeks list yang bisa berubah):
  /// - Hentikan audio sebelumnya terlebih dahulu (`stop()`).
  /// - Bila `assets/audio/duas/<id>.mp3` tersedia, putar MP3 asli via `just_audio`.
  /// - Bila belum tersedia, fallback rapi ke TTS Arab berharakat akurat.
  Future<StructuredAudioPlayResult?> togglePlayDuaById(String duaId) async {
    final dua = DailyDuasCatalog.byId(duaId);
    if (dua == null) return null;
    return togglePlayDua(dua);
  }

  Future<StructuredAudioPlayResult?> togglePlayDua(DuaItem dua) async {
    if (state.isPlaying && state.playingDuaId == dua.id) {
      await stopAudio();
      return null;
    }

    final serial = ++_actionSerial;
    await _structuredAudio.stop();

    if (!ref.mounted || serial != _actionSerial) {
      return null;
    }

    final res = await _structuredAudio.playById(
      itemId: dua.id,
      assetPath: dua.audioAsset,
      ttsArabicText: dua.ttsArabicText,
      repeatCount: state.repeatThreeTimes ? 3 : 1,
      speed: 0.96,
    );

    if (!ref.mounted || serial != _actionSerial) return res;

    if (res.mode == StructuredAudioSourceMode.localMp3 &&
        !state.availableMp3DuaIds.contains(dua.id)) {
      state = state.copyWith(
        availableMp3DuaIds: {...state.availableMp3DuaIds, dua.id},
      );
    }
    return res;
  }

  Future<void> stopAudio() async {
    _actionSerial++;
    await _structuredAudio.stop();
    if (!ref.mounted) return;
    state = state.copyWith(
      isPlaying: false,
      clearPlayingId: true,
      clearActiveAudioMode: true,
    );
  }

  Future<bool> toggleMemorizedDua(String duaId) async {
    final updated = {...state.memorizedDuaIds};
    final bool newlyAdded;
    if (updated.contains(duaId)) {
      updated.remove(duaId);
      newlyAdded = false;
    } else {
      updated.add(duaId);
      newlyAdded = true;
      ref.read(gamificationProvider.notifier).rewardFirstTimeMemorizedDua(duaId);
    }
    state = state.copyWith(memorizedDuaIds: updated);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_prefKeyMemorized, updated.toList());
    } catch (_) {}
    return newlyAdded;
  }
}
