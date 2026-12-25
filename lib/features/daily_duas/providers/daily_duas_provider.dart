import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../domain/dua_item.dart';

@immutable
class DailyDuasState {
  const DailyDuasState({
    required this.selectedCategory,
    required this.isBrowsingCategories,
    required this.memorizationFilter,
    required this.searchQuery,
    required this.memorizedDuaIds,
    required this.repeatThreeTimes,
    required this.isPlaying,
    this.playingDuaId,
  });

  final DuaCategory selectedCategory;

  /// Saat `true` (dan kolom pencarian kosong), menampilkan Grid Kartu Kategori 3D terlebih dahulu.
  final bool isBrowsingCategories;
  final DuaMemorizationFilter memorizationFilter;
  final String searchQuery;
  final Set<String> memorizedDuaIds;
  final bool repeatThreeTimes;
  final bool isPlaying;
  final String? playingDuaId;

  factory DailyDuasState.initial() {
    return const DailyDuasState(
      selectedCategory: DuaCategory.all,
      isBrowsingCategories: true,
      memorizationFilter: DuaMemorizationFilter.all,
      searchQuery: '',
      memorizedDuaIds: <String>{},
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
    bool? repeatThreeTimes,
    bool? isPlaying,
    String? playingDuaId,
    bool clearPlayingId = false,
  }) {
    return DailyDuasState(
      selectedCategory: selectedCategory ?? this.selectedCategory,
      isBrowsingCategories: isBrowsingCategories ?? this.isBrowsingCategories,
      memorizationFilter: memorizationFilter ?? this.memorizationFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      memorizedDuaIds: memorizedDuaIds ?? this.memorizedDuaIds,
      repeatThreeTimes: repeatThreeTimes ?? this.repeatThreeTimes,
      isPlaying: isPlaying ?? this.isPlaying,
      playingDuaId: clearPlayingId ? null : (playingDuaId ?? this.playingDuaId),
    );
  }
}

final dailyDuasProvider = NotifierProvider<DailyDuasNotifier, DailyDuasState>(
  DailyDuasNotifier.new,
);

class DailyDuasNotifier extends Notifier<DailyDuasState> {
  static const String _prefKeyMemorized = 'hafidz_ceria_memorized_duas_v4';

  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _playerSub;

  @override
  DailyDuasState build() {
    ref.onDispose(() {
      unawaited(_playerSub?.cancel());
      try {
        unawaited(_player?.dispose());
      } catch (_) {}
    });
    unawaited(_loadMemorizedDuas());
    return DailyDuasState.initial();
  }

  Future<void> _loadMemorizedDuas() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_prefKeyMemorized) ?? const <String>[];
      if (!ref.mounted) return;
      state = state.copyWith(memorizedDuaIds: list.toSet());
    } catch (_) {}
  }

  AudioPlayer? _ensurePlayer() {
    if (_player != null) return _player;
    try {
      final p = AudioPlayer();
      _player = p;
      _playerSub = p.playerStateStream.listen((st) {
        if (!ref.mounted) return;
        final completed = st.processingState == ProcessingState.completed;
        final active = st.playing && !completed;
        if (completed) {
          state = state.copyWith(isPlaying: false, clearPlayingId: true);
        } else if (state.isPlaying != active) {
          state = state.copyWith(isPlaying: active);
        }
      });
      return p;
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Membuka daftar judul doa di dalam kategori 3D yang dipilih anak.
  void openCategory(DuaCategory category) {
    state = state.copyWith(
      selectedCategory: category,
      isBrowsingCategories: false,
    );
  }

  /// Kembali ke tampilan Grid Kartu Kategori 3D.
  void backToCategoryExplorer() {
    state = state.copyWith(
      isBrowsingCategories: true,
      selectedCategory: DuaCategory.all,
      searchQuery: '',
    );
  }

  void setCategory(DuaCategory category) {
    state = state.copyWith(
      selectedCategory: category,
      isBrowsingCategories: false,
    );
  }

  void setMemorizationFilter(DuaMemorizationFilter filter) {
    state = state.copyWith(memorizationFilter: filter);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleRepeatThreeTimes() {
    state = state.copyWith(repeatThreeTimes: !state.repeatThreeTimes);
  }

  Future<bool> togglePlayDua(DuaItem dua) async {
    if (state.isPlaying && state.playingDuaId == dua.id) {
      await stopAudio();
      return true;
    }

    if (!dua.hasDedicatedAudio) {
      await stopAudio();
      return false;
    }

    state = state.copyWith(playingDuaId: dua.id, isPlaying: true);
    final player = _ensurePlayer();
    if (player == null) {
      return true;
    }

    try {
      await player.stop();
      await player.setVolume(1.0);
      if (state.repeatThreeTimes) {
        final sources = List<AudioSource>.generate(
          3,
          (_) => AudioSource.asset(dua.audioAsset),
        );
        await player.setAudioSources(sources);
      } else {
        await player.setAsset(dua.audioAsset);
      }
      await player.setLoopMode(LoopMode.off);
      unawaited(
        player.play().catchError((Object _) {
          if (ref.mounted) {
            state = state.copyWith(isPlaying: false, clearPlayingId: true);
          }
        }),
      );
      return true;
    } on MissingPluginException {
      return true;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(isPlaying: false, clearPlayingId: true);
      return false;
    }
  }

  Future<void> stopAudio() async {
    state = state.copyWith(isPlaying: false, clearPlayingId: true);
    try {
      await _player?.stop();
    } catch (_) {}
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
