import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';
import '../../../../core/utils/local_file_ops.dart';
import '../../mushaf/data/repositories/mushaf_repository.dart';
import '../../mushaf/services/ayah_audio_cache.dart';
import '../../mushaf/services/mushaf_audio_service.dart';

/// Layanan mikrofon Open Mic & pemutaran contoh Ustadz / hasil rekaman anak.
class OpenMicSessionService {
  final MushafRepository _repo = MushafRepository();
  AudioRecorder? _recorder;
  AudioPlayer? _ustadzPlayer;
  AudioPlayer? _recordedPlayer;

  StreamSubscription<Amplitude>? _ampSub;
  StreamSubscription<PlayerState>? _ustadzStateSub;
  StreamSubscription<PlayerState>? _recordedStateSub;

  DateTime? _recordStartTime;
  double _peakDb = -60.0;
  int _ustadzPlayToken = 0;

  void Function(double normalizedLevel)? onAmplitudeLevel;
  void Function(bool playing)? onUstadzPlayingChanged;
  void Function(bool playing)? onRecordedPlayingChanged;

  AudioPlayer? _ensureUstadzPlayer() {
    if (_ustadzPlayer != null) return _ustadzPlayer;
    try {
      final p = AudioPlayer();
      _ustadzPlayer = p;
      _ustadzStateSub = p.playerStateStream.listen((st) {
        final completed = st.processingState == ProcessingState.completed;
        final active = st.playing && !completed;
        onUstadzPlayingChanged?.call(active);
      });
      return p;
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<AyahAudioPlayResult> playUstadzExample({
    required int surahNumber,
    required int ayahNumber,
    required double speed,
    QariProfile qari = QariProfile.childFriendly,
  }) async {
    final token = ++_ustadzPlayToken;
    await stopRecordedPlayback();
    final player = _ensureUstadzPlayer();
    if (player == null) {
      return AyahAudioPlayResult.pluginUnavailable;
    }

    final bundledAsset = _repo.resolveBundledAyahMp3(
      qari: qari,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );

    if (bundledAsset != null) {
      try {
        await player.stop();
        if (token != _ustadzPlayToken) {
          return AyahAudioPlayResult.playedOfflineBundled;
        }
        await player.setVolume(1.0);
        await player.setSpeed(speed);
        await player.setAsset(bundledAsset);
        await player.setLoopMode(LoopMode.off);

        if (token != _ustadzPlayToken) {
          return AyahAudioPlayResult.playedOfflineBundled;
        }
        onUstadzPlayingChanged?.call(true);
        unawaited(
          player.play().catchError((Object _) {
            if (token == _ustadzPlayToken) {
              onUstadzPlayingChanged?.call(false);
            }
          }),
        );
        return AyahAudioPlayResult.playedOfflineBundled;
      } on MissingPluginException {
        return AyahAudioPlayResult.pluginUnavailable;
      } catch (_) {
        // Lanjut coba streaming online bila terjadi kendala aset
      }
    }

    final cachedPath = await AyahAudioCache.cachedPath(
      surahNumber,
      ayahNumber,
    );
    if (cachedPath != null && token == _ustadzPlayToken) {
      try {
        await player.stop();
        await player.setVolume(1.0);
        await player.setSpeed(speed);
        await player.setFilePath(cachedPath);
        await player.setLoopMode(LoopMode.off);
        if (token != _ustadzPlayToken) {
          return AyahAudioPlayResult.playedOfflineBundled;
        }
        onUstadzPlayingChanged?.call(true);
        unawaited(
          player.play().catchError((Object _) {
            if (token == _ustadzPlayToken) {
              onUstadzPlayingChanged?.call(false);
            }
          }),
        );
        return AyahAudioPlayResult.playedOfflineBundled;
      } on MissingPluginException {
        return AyahAudioPlayResult.pluginUnavailable;
      } catch (_) {
        // Cache rusak: lanjut streaming online
      }
    }

    final streamUrls = _repo.resolveStreamingAyahUrls(
      qari: qari,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );

    for (final url in streamUrls) {
      if (token != _ustadzPlayToken) {
        return AyahAudioPlayResult.playedOnlineStream;
      }
      try {
        await player.stop();
        await player.setVolume(1.0);
        await player.setSpeed(speed);
        await player
            .setUrl(url)
            .timeout(const Duration(milliseconds: 6000));
        AyahAudioCache.cacheInBackground(surahNumber, ayahNumber, url);
        await player.setLoopMode(LoopMode.off);

        if (token != _ustadzPlayToken) {
          return AyahAudioPlayResult.playedOnlineStream;
        }
        onUstadzPlayingChanged?.call(true);
        unawaited(
          player.play().catchError((Object _) {
            if (token == _ustadzPlayToken) {
              onUstadzPlayingChanged?.call(false);
            }
          }),
        );
        return AyahAudioPlayResult.playedOnlineStream;
      } on MissingPluginException {
        return AyahAudioPlayResult.pluginUnavailable;
      } catch (_) {
        // Coba URL cadangan berikutnya
      }
    }

    onUstadzPlayingChanged?.call(false);
    return AyahAudioPlayResult.unavailableOffline;
  }

  Future<void> stopUstadzExample() async {
    _ustadzPlayToken++;
    try {
      await _ustadzPlayer?.stop();
      onUstadzPlayingChanged?.call(false);
    } catch (_) {
      onUstadzPlayingChanged?.call(false);
    }
  }

  Future<bool> startOpenMicRecording() async {
    await stopUstadzExample();
    await stopRecordedPlayback();

    try {
      _recorder ??= AudioRecorder();
      final hasPerm = await _recorder!.hasPermission();
      if (!hasPerm) return false;

      final outPath = await prepareTempRecordingPath(
        'open_mic_ngaji_ceria.m4a',
      );

      _peakDb = -60.0;
      _recordStartTime = DateTime.now();

      await _recorder!.start(
        RecordConfig(
          encoder: kIsWeb ? AudioEncoder.opus : AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: outPath,
      );

      await _ampSub?.cancel();
      _ampSub = _recorder!
          .onAmplitudeChanged(const Duration(milliseconds: 120))
          .listen((amp) {
            final db = amp.current;
            if (db > _peakDb) _peakDb = db;
            final normalized = ((db + 50.0) / 50.0).clamp(0.08, 1.0);
            onAmplitudeLevel?.call(normalized);
          });

      return true;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<({String? filePath, int durationMs, double peakDb})>
  stopOpenMicRecording() async {
    await _ampSub?.cancel();
    _ampSub = null;
    onAmplitudeLevel?.call(0.0);

    final elapsedMs = _recordStartTime == null
        ? 0
        : math.max(
            0,
            DateTime.now().difference(_recordStartTime!).inMilliseconds,
          );
    _recordStartTime = null;

    try {
      final path = await _recorder?.stop();
      return (filePath: path, durationMs: elapsedMs, peakDb: _peakDb);
    } catch (_) {
      return (filePath: null, durationMs: elapsedMs, peakDb: _peakDb);
    }
  }

  Future<void> playRecordedAttempt(String filePath) async {
    await stopUstadzExample();
    try {
      if (_recordedPlayer == null) {
        final rp = AudioPlayer();
        _recordedPlayer = rp;
        _recordedStateSub = rp.playerStateStream.listen((st) {
          final completed = st.processingState == ProcessingState.completed;
          final active = st.playing && !completed;
          onRecordedPlayingChanged?.call(active);
        });
      }
      await _recordedPlayer!.stop();
      await _recordedPlayer!.setVolume(1.0);
      if (kIsWeb ||
          filePath.startsWith('blob:') ||
          filePath.startsWith('http')) {
        await _recordedPlayer!.setUrl(filePath);
      } else {
        await _recordedPlayer!.setFilePath(filePath);
      }
      onRecordedPlayingChanged?.call(true);
      unawaited(
        _recordedPlayer!.play().catchError((Object _) {
          onRecordedPlayingChanged?.call(false);
        }),
      );
    } on MissingPluginException {
      // Aman di widget test.
    } catch (_) {
      onRecordedPlayingChanged?.call(false);
    }
  }

  Future<void> stopRecordedPlayback() async {
    try {
      await _recordedPlayer?.stop();
      onRecordedPlayingChanged?.call(false);
    } catch (_) {}
  }

  Future<void> dispose() async {
    _ustadzPlayToken++;
    await _ampSub?.cancel();
    await _ustadzStateSub?.cancel();
    await _recordedStateSub?.cancel();
    try {
      await _recorder?.dispose();
      await _ustadzPlayer?.dispose();
      await _recordedPlayer?.dispose();
    } catch (_) {}
  }
}
