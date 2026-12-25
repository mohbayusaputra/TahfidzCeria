import 'dart:async';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import '../domain/mushaf_session_state.dart';
import 'ayah_audio_cache.dart';

/// Status hasil pemutaran audio Ustadz / Murottal.
enum AyahAudioPlayResult {
  /// Berhasil memutar file MP3 lokal dari `assets/` atau cache unduhan.
  playedOfflineBundled,

  /// Berhasil memutar murottal streaming online (sambil auto-cache).
  playedOnlineStream,

  /// Ayat belum ada di aset/cache dan koneksi internet tidak tersedia.
  unavailableOffline,

  /// Plugin native audio tidak tersedia (misal di lingkungan unit/widget test).
  pluginUnavailable,
}

/// Satu ayat dalam daftar putar murottal.
typedef AyahPlayItem = ({
  int surah,
  int ayah,
  String? bundledAsset,
  List<String> urls,
});

/// Layanan pemutar audio Murottal, Rekaman Suara Anak, dan SFX Balik Kertas
/// berbasis `just_audio` (PRD Bab 2, 3.1, 3.2, 3.4).
///
/// Urutan sumber tiap ayat: aset terbundel -> cache lokal -> streaming online
/// (Syaikh As-Sudais) yang otomatis disimpan ke cache untuk pemutaran offline.
class MushafAudioService {
  /// Hanya satu instance yang boleh memutar murottal pada satu waktu.
  static MushafAudioService? _active;

  AudioPlayer? _murottalPlayer;
  AudioPlayer? _sfxPlayer;
  AudioPlayer? _voicePlaybackPlayer;

  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<int?>? _currentIndexSub;
  StreamSubscription<PlaybackEvent>? _eventSub;
  StreamSubscription<PlayerState>? _voiceStateSub;

  int _playRequestToken = 0;
  int _repeatPerItem = 1;
  int _itemCount = 0;
  int _consecutiveErrors = 0;
  bool _playlistMode = false;

  void Function(bool isPlaying)? onPlayingChanged;
  void Function(int sequenceIndex)? onSequenceIndexChanged;
  void Function(bool isPlayingVoice)? onVoicePlaybackChanged;

  /// Dipanggil saat daftar putar gagal dimuat (offline & belum ter-cache).
  void Function()? onPlaybackFailed;

  void _claim() {
    if (_active != null && !identical(_active, this)) {
      unawaited(_active!.stopMurottal());
    }
    _active = this;
  }

  AudioPlayer? _ensureMurottalPlayer() {
    if (_murottalPlayer != null) return _murottalPlayer;
    try {
      final player = AudioPlayer();
      _murottalPlayer = player;
      _playerStateSub = player.playerStateStream.listen((playerState) {
        final completed =
            playerState.processingState == ProcessingState.completed;
        final active = playerState.playing && !completed;
        if (playerState.processingState == ProcessingState.ready) {
          _consecutiveErrors = 0;
        }
        onPlayingChanged?.call(active);
      });
      _currentIndexSub = player.currentIndexStream.listen((idx) {
        if (idx != null) {
          onSequenceIndexChanged?.call(idx ~/ _repeatPerItem);
        }
      });
      _eventSub = player.playbackEventStream.listen(
        (_) {},
        onError: (Object _, StackTrace __) => _handleItemError(),
      );
      return player;
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Lewati item yang gagal dimuat; hentikan bila semuanya gagal.
  void _handleItemError() {
    final p = _murottalPlayer;
    if (p == null || !_playlistMode) return;
    _consecutiveErrors++;
    if (_consecutiveErrors > _itemCount + 1) {
      _playRequestToken++;
      unawaited(p.stop());
      onPlayingChanged?.call(false);
      onPlaybackFailed?.call();
      return;
    }
    if (p.hasNext) {
      unawaited(
        p.seekToNext().then((_) => p.play()).catchError((Object _) {}),
      );
    } else {
      onPlayingChanged?.call(false);
    }
  }

  AudioSource _remoteSource(int surah, int ayah, String url) {
    AyahAudioCache.cacheInBackground(surah, ayah, url);
    return AudioSource.uri(Uri.parse(url));
  }

  /// Memutar satu ayat: aset lokal -> cache -> streaming (+auto-cache) ->
  /// pesan ramah anak bila offline.
  Future<AyahAudioPlayResult> playAyahSmart({
    required int surahNumber,
    required int ayahNumber,
    required String? bundledAssetPath,
    required List<String> streamingUrls,
    required AyahRepeatCount repeatCount,
    required double speed,
  }) async {
    final token = ++_playRequestToken;
    _claim();
    _playlistMode = false;
    _repeatPerItem = 1;
    await stopVoicePlayback();
    final player = _ensureMurottalPlayer();
    if (player == null) {
      return AyahAudioPlayResult.pluginUnavailable;
    }

    Future<void> load(AudioSource Function() make, {Duration? timeout}) async {
      Future<void> task;
      if (repeatCount == AyahRepeatCount.once ||
          repeatCount == AyahRepeatCount.infinite) {
        task = player.setAudioSource(make());
      } else {
        task = player.setAudioSources(
          List<AudioSource>.generate(repeatCount.count, (_) => make()),
        );
      }
      if (timeout != null) task = task.timeout(timeout);
      await task;
      await player.setLoopMode(
        repeatCount == AyahRepeatCount.infinite ? LoopMode.one : LoopMode.off,
      );
    }

    Future<AyahAudioPlayResult?> tryOffline() async {
      AudioSource Function()? maker;
      if (bundledAssetPath != null) {
        maker = () => AudioSource.asset(bundledAssetPath);
      } else {
        final cached = await AyahAudioCache.cachedPath(
          surahNumber,
          ayahNumber,
        );
        if (cached != null) {
          maker = () => AudioSource.file(cached);
        }
      }
      if (maker == null) return null;
      try {
        await player.stop();
        if (token != _playRequestToken) {
          return AyahAudioPlayResult.playedOfflineBundled;
        }
        await player.setVolume(1.0);
        await player.setSpeed(speed);
        await load(maker);
        return _startPlay(player, token, AyahAudioPlayResult.playedOfflineBundled);
      } on MissingPluginException {
        return AyahAudioPlayResult.pluginUnavailable;
      } catch (_) {
        return null;
      }
    }

    final offlineResult = await tryOffline();
    if (offlineResult != null) return offlineResult;

    for (final url in streamingUrls) {
      if (token != _playRequestToken) {
        return AyahAudioPlayResult.playedOnlineStream;
      }
      try {
        await player.stop();
        await player.setVolume(1.0);
        await player.setSpeed(speed);
        await load(
          () => AudioSource.uri(Uri.parse(url)),
          timeout: const Duration(milliseconds: 6000),
        );
        AyahAudioCache.cacheInBackground(surahNumber, ayahNumber, url);
        return _startPlay(player, token, AyahAudioPlayResult.playedOnlineStream);
      } on MissingPluginException {
        return AyahAudioPlayResult.pluginUnavailable;
      } catch (_) {
        // Coba URL cadangan berikutnya
      }
    }

    onPlayingChanged?.call(false);
    return AyahAudioPlayResult.unavailableOffline;
  }

  AyahAudioPlayResult _startPlay(
    AudioPlayer player,
    int token,
    AyahAudioPlayResult result,
  ) {
    if (token != _playRequestToken) return result;
    onPlayingChanged?.call(true);
    unawaited(
      player.play().catchError((Object _) {
        if (token == _playRequestToken) {
          onPlayingChanged?.call(false);
        }
      }),
    );
    return result;
  }

  /// Memutar daftar ayat berurutan. Tiap ayat diulang [repeatPerAyah] kali,
  /// seluruh daftar diulang bila [loopAll].
  Future<AyahAudioPlayResult> playAyahRangeSmart({
    required List<AyahPlayItem> items,
    required double speed,
    int repeatPerAyah = 1,
    bool loopAll = true,
    int startIndex = 0,
  }) async {
    if (items.isEmpty) return AyahAudioPlayResult.unavailableOffline;
    final token = ++_playRequestToken;
    _claim();
    await stopVoicePlayback();
    final player = _ensureMurottalPlayer();
    if (player == null) return AyahAudioPlayResult.pluginUnavailable;

    final repeat = repeatPerAyah < 1 ? 1 : repeatPerAyah;
    var allLocal = true;

    try {
      await player.stop();
      await player.setVolume(1.0);
      await player.setSpeed(speed);

      final perItem = <AudioSource Function()>[];
      for (final item in items) {
        if (item.bundledAsset != null) {
          final asset = item.bundledAsset!;
          perItem.add(() => AudioSource.asset(asset));
          continue;
        }
        final cached = await AyahAudioCache.cachedPath(item.surah, item.ayah);
        if (cached != null) {
          perItem.add(() => AudioSource.file(cached));
        } else {
          allLocal = false;
          final url = item.urls.first;
          perItem.add(() => _remoteSource(item.surah, item.ayah, url));
        }
      }
      if (token != _playRequestToken) {
        return AyahAudioPlayResult.playedOnlineStream;
      }

      _repeatPerItem = repeat;
      _itemCount = items.length * repeat;
      _consecutiveErrors = 0;
      _playlistMode = true;

      final sources = <AudioSource>[
        for (final make in perItem)
          for (var r = 0; r < repeat; r++) make(),
      ];
      final start = (startIndex.clamp(0, items.length - 1)) * repeat;
      final load = player.setAudioSources(sources, initialIndex: start);
      if (allLocal) {
        await load;
      } else {
        await load.timeout(const Duration(milliseconds: 8000));
      }
      await player.setLoopMode(loopAll ? LoopMode.all : LoopMode.off);

      return _startPlay(
        player,
        token,
        allLocal
            ? AyahAudioPlayResult.playedOfflineBundled
            : AyahAudioPlayResult.playedOnlineStream,
      );
    } on MissingPluginException {
      return AyahAudioPlayResult.pluginUnavailable;
    } catch (_) {
      onPlayingChanged?.call(false);
      return AyahAudioPlayResult.unavailableOffline;
    }
  }

  /// Lompat ke ayat ke-[ayahIndex] pada daftar putar yang sedang aktif.
  Future<void> seekToAyah(int ayahIndex) async {
    final p = _murottalPlayer;
    if (p == null) return;
    try {
      await p.seek(Duration.zero, index: ayahIndex * _repeatPerItem);
      if (!p.playing) unawaited(p.play());
    } catch (_) {}
  }

  /// Lanjutkan pemutaran (mengulang dari awal bila daftar sudah selesai).
  Future<void> resumeMurottal() async {
    final p = _murottalPlayer;
    if (p == null) return;
    try {
      _claim();
      if (p.processingState == ProcessingState.completed) {
        await p.seek(Duration.zero, index: 0);
      }
      unawaited(p.play());
      onPlayingChanged?.call(true);
    } catch (_) {}
  }

  Future<void> pauseOrStopMurottal() async {
    _playRequestToken++;
    final player = _murottalPlayer;
    if (player == null) {
      onPlayingChanged?.call(false);
      return;
    }
    try {
      await player.pause();
      onPlayingChanged?.call(false);
    } catch (_) {
      onPlayingChanged?.call(false);
    }
  }

  Future<void> stopMurottal() async {
    _playRequestToken++;
    _playlistMode = false;
    final player = _murottalPlayer;
    if (player == null) {
      onPlayingChanged?.call(false);
      return;
    }
    try {
      await player.stop();
      onPlayingChanged?.call(false);
    } catch (_) {
      onPlayingChanged?.call(false);
    }
  }

  Future<void> setPlaybackSpeed(double speed) async {
    final player = _murottalPlayer;
    if (player == null) return;
    try {
      await player.setSpeed(speed);
    } catch (_) {}
  }

  /// Memutar efek suara lembaran kertas dibalik (Paper Flip SFX).
  Future<void> playPaperFlipSfx() async {
    try {
      _sfxPlayer ??= AudioPlayer();
      await _sfxPlayer!.setAsset('assets/audio/sfx/paper_flip.wav');
      await _sfxPlayer!.setVolume(0.55);
      await _sfxPlayer!.seek(Duration.zero);
      unawaited(_sfxPlayer!.play());
    } on MissingPluginException {
      // Diabaikan saat widget test.
    } catch (_) {}
  }

  /// Memutar hasil rekaman suara anak sendiri (Self-Check).
  Future<void> playRecordedVoice(String filePath) async {
    await stopMurottal();
    try {
      if (_voicePlaybackPlayer == null) {
        final vp = AudioPlayer();
        _voicePlaybackPlayer = vp;
        _voiceStateSub = vp.playerStateStream.listen((st) {
          final completed = st.processingState == ProcessingState.completed;
          final active = st.playing && !completed;
          onVoicePlaybackChanged?.call(active);
        });
      }
      await _voicePlaybackPlayer!.stop();
      await _voicePlaybackPlayer!.setVolume(1.0);
      await _voicePlaybackPlayer!.setFilePath(filePath);
      onVoicePlaybackChanged?.call(true);
      unawaited(
        _voicePlaybackPlayer!.play().catchError((Object _) {
          onVoicePlaybackChanged?.call(false);
        }),
      );
    } on MissingPluginException {
      // Aman saat widget test.
    } catch (_) {
      onVoicePlaybackChanged?.call(false);
    }
  }

  Future<void> stopVoicePlayback() async {
    final vp = _voicePlaybackPlayer;
    if (vp == null) return;
    try {
      await vp.stop();
      onVoicePlaybackChanged?.call(false);
    } catch (_) {}
  }

  Future<void> dispose() async {
    _playRequestToken++;
    if (identical(_active, this)) _active = null;
    await _playerStateSub?.cancel();
    await _currentIndexSub?.cancel();
    await _eventSub?.cancel();
    await _voiceStateSub?.cancel();
    try {
      await _murottalPlayer?.dispose();
      await _sfxPlayer?.dispose();
      await _voicePlaybackPlayer?.dispose();
    } catch (_) {}
  }
}
