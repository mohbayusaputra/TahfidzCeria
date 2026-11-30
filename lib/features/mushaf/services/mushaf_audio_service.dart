import 'dart:async';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import '../domain/mushaf_session_state.dart';

/// Layanan pemutar audio Murottal, Rekaman Suara Anak, dan SFX Balik Kertas
/// berbasis `just_audio` (PRD Bab 2, 3.1, 3.2, 3.4).
class MushafAudioService {
  AudioPlayer? _murottalPlayer;
  AudioPlayer? _sfxPlayer;
  AudioPlayer? _voicePlaybackPlayer;

  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<int?>? _currentIndexSub;
  StreamSubscription<PlayerState>? _voiceStateSub;

  void Function(bool isPlaying)? onPlayingChanged;
  void Function(int sequenceIndex)? onSequenceIndexChanged;
  void Function(bool isPlayingVoice)? onVoicePlaybackChanged;

  AudioPlayer? _ensureMurottalPlayer() {
    if (_murottalPlayer != null) return _murottalPlayer;
    try {
      final player = AudioPlayer();
      _murottalPlayer = player;
      _playerStateSub = player.playerStateStream.listen((playerState) {
        final active =
            playerState.playing &&
            playerState.processingState != ProcessingState.completed;
        if (playerState.processingState == ProcessingState.completed) {
          player.pause();
        }
        onPlayingChanged?.call(active);
      });
      _currentIndexSub = player.currentIndexStream.listen((idx) {
        if (idx != null) {
          onSequenceIndexChanged?.call(idx);
        }
      });
      return player;
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Memutar satu ayat sesuai pengaturan pengulangan (`1x`, `3x`, `5x`, `∞`).
  Future<void> playSingleAyah({
    required String assetPath,
    required AyahRepeatCount repeatCount,
    required double speed,
  }) async {
    await stopVoicePlayback();
    final player = _ensureMurottalPlayer();
    if (player == null) return;

    try {
      await player.stop();
      await player.setSpeed(speed);

      if (repeatCount == AyahRepeatCount.infinite) {
        await player.setAudioSources([AudioSource.asset(assetPath)]);
        await player.setLoopMode(LoopMode.one);
      } else {
        final sources = List<AudioSource>.generate(
          repeatCount.count,
          (_) => AudioSource.asset(assetPath),
        );
        await player.setAudioSources(sources);
        await player.setLoopMode(LoopMode.off);
      }
      await player.play();
    } on MissingPluginException {
      // Aman di lingkungan unit/widget test tanpa channel native.
    } catch (_) {
      onPlayingChanged?.call(false);
    }
  }

  /// Memutar rentang beberapa ayat secara berurutan dan berulang (loop rentang).
  Future<void> playAyahRange({
    required List<String> assetPaths,
    required double speed,
  }) async {
    if (assetPaths.isEmpty) return;
    await stopVoicePlayback();
    final player = _ensureMurottalPlayer();
    if (player == null) return;

    try {
      await player.stop();
      await player.setSpeed(speed);
      final sources = assetPaths.map(AudioSource.asset).toList();
      await player.setAudioSources(sources);
      await player.setLoopMode(LoopMode.all);
      await player.play();
    } on MissingPluginException {
      // Aman di lingkungan test.
    } catch (_) {
      onPlayingChanged?.call(false);
    }
  }

  Future<void> togglePlayPause() async {
    final player = _murottalPlayer;
    if (player == null) return;
    try {
      if (player.playing) {
        await player.pause();
      } else {
        if (player.processingState == ProcessingState.completed) {
          await player.seek(Duration.zero, index: 0);
        }
        await player.play();
      }
    } catch (_) {}
  }

  Future<void> stopMurottal() async {
    final player = _murottalPlayer;
    if (player == null) return;
    try {
      await player.stop();
      onPlayingChanged?.call(false);
    } catch (_) {}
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
          final active =
              st.playing && st.processingState != ProcessingState.completed;
          if (st.processingState == ProcessingState.completed) {
            vp.pause();
          }
          onVoicePlaybackChanged?.call(active);
        });
      }
      await _voicePlaybackPlayer!.stop();
      await _voicePlaybackPlayer!.setFilePath(filePath);
      await _voicePlaybackPlayer!.play();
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
    await _playerStateSub?.cancel();
    await _currentIndexSub?.cancel();
    await _voiceStateSub?.cancel();
    try {
      await _murottalPlayer?.dispose();
      await _sfxPlayer?.dispose();
      await _voicePlaybackPlayer?.dispose();
    } catch (_) {}
  }
}
