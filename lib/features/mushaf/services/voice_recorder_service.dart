import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Layanan perekam bacaan anak untuk fitur Self-Check (PRD Bab 2 & 3.4).
/// Menyimpan hasil rekaman sementara di direktori lokal aplikasi.
class VoiceRecorderService {
  AudioRecorder? _recorder;

  AudioRecorder? _ensureRecorder() {
    if (_recorder != null) return _recorder;
    try {
      _recorder = AudioRecorder();
      return _recorder;
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Meminta izin mikrofon dan memulai perekaman bacaan anak.
  /// Mengembalikan `true` bila rekaman berhasil dimulai.
  Future<bool> startRecording() async {
    final recorder = _ensureRecorder();
    if (recorder == null) return false;

    try {
      final allowed = await recorder.hasPermission();
      if (!allowed) return false;

      final tempDir = await getTemporaryDirectory();
      final targetFile = File(
        '${tempDir.path}${Platform.pathSeparator}self_check_hafidz_ceria.m4a',
      );
      if (await targetFile.exists()) {
        await targetFile.delete();
      }

      await recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: targetFile.path,
      );
      return true;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Menghentikan perekaman dan mengembalikan path file lokal yang tersimpan.
  Future<String?> stopRecording() async {
    final recorder = _recorder;
    if (recorder == null) return null;
    try {
      final path = await recorder.stop();
      return path;
    } catch (_) {
      return null;
    }
  }

  Future<void> dispose() async {
    try {
      await _recorder?.dispose();
    } catch (_) {}
  }
}
