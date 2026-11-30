import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../../mushaf/data/repositories/mushaf_repository.dart';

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

  void Function(double normalizedLevel)? onAmplitudeLevel;
  void Function(bool playing)? onUstadzPlayingChanged;
  void Function(bool playing)? onRecordedPlayingChanged;

  Future<void> playUstadzExample({
    required int surahNumber,
    required int ayahNumber,
    required double speed,
  }) async {
    await stopRecordedPlayback();
    final asset = _repo.resolveAyahAudioAsset(
      qari: QariProfile.childFriendly,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );

    try {
      if (_ustadzPlayer == null) {
        final p = AudioPlayer();
        _ustadzPlayer = p;
        _ustadzStateSub = p.playerStateStream.listen((st) {
          final active =
              st.playing && st.processingState != ProcessingState.completed;
          if (st.processingState == ProcessingState.completed) {
            p.pause();
          }
          onUstadzPlayingChanged?.call(active);
        });
      }
      await _ustadzPlayer!.stop();
      await _ustadzPlayer!.setSpeed(speed);
      await _ustadzPlayer!.setAsset(asset);
      await _ustadzPlayer!.play();
    } on MissingPluginException {
      // Aman di dalam widget test.
    } catch (_) {
      onUstadzPlayingChanged?.call(false);
    }
  }

  Future<void> stopUstadzExample() async {
    try {
      await _ustadzPlayer?.stop();
      onUstadzPlayingChanged?.call(false);
    } catch (_) {}
  }

  Future<bool> startOpenMicRecording() async {
    await stopUstadzExample();
    await stopRecordedPlayback();

    try {
      _recorder ??= AudioRecorder();
      final hasPerm = await _recorder!.hasPermission();
      if (!hasPerm) return false;

      final dir = await getTemporaryDirectory();
      final outPath =
          '${dir.path}${Platform.pathSeparator}open_mic_ngaji_ceria.m4a';
      final f = File(outPath);
      if (await f.exists()) {
        await f.delete();
      }

      _peakDb = -60.0;
      _recordStartTime = DateTime.now();

      await _recorder!.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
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
            // Konversi -50..0 dB ke skala 0.08..1.0 untuk visualisasi batang suara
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
          final active =
              st.playing && st.processingState != ProcessingState.completed;
          if (st.processingState == ProcessingState.completed) {
            rp.pause();
          }
          onRecordedPlayingChanged?.call(active);
        });
      }
      await _recordedPlayer!.stop();
      await _recordedPlayer!.setFilePath(filePath);
      await _recordedPlayer!.play();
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
