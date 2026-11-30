import 'dart:async';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import '../../mushaf/data/repositories/mushaf_repository.dart';

/// Layanan pemutar audio soal & efek suara menang kuis (offline-safe & test-safe).
class GameSfxService {
  AudioPlayer? _cluePlayer;
  AudioPlayer? _sfxPlayer;
  final MushafRepository _repo = MushafRepository();

  Future<void> playAyahClue({
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final asset = _repo.resolveAyahAudioAsset(
      qari: QariProfile.childFriendly,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
    try {
      _cluePlayer ??= AudioPlayer();
      await _cluePlayer!.stop();
      await _cluePlayer!.setAsset(asset);
      unawaited(_cluePlayer!.play());
    } on MissingPluginException {
      // Aman di lingkungan widget test.
    } catch (_) {}
  }

  Future<void> playCorrect() => _playSfx('assets/audio/sfx/correct_chime.wav');
  Future<void> playWrongGentle() =>
      _playSfx('assets/audio/sfx/wrong_gentle.wav');
  Future<void> playWinFanfare() => _playSfx('assets/audio/sfx/win_fanfare.wav');

  Future<void> _playSfx(String assetPath) async {
    try {
      _sfxPlayer ??= AudioPlayer();
      await _sfxPlayer!.setAsset(assetPath);
      await _sfxPlayer!.seek(Duration.zero);
      unawaited(_sfxPlayer!.play());
    } on MissingPluginException {
      // Aman di lingkungan widget test.
    } catch (_) {}
  }

  Future<void> dispose() async {
    try {
      await _cluePlayer?.dispose();
      await _sfxPlayer?.dispose();
    } catch (_) {}
  }
}
