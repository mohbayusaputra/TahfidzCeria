import 'dart:async';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import '../../mushaf/data/repositories/mushaf_repository.dart';
import '../../mushaf/services/ayah_audio_cache.dart';

/// Layanan pemutar audio soal & efek suara menang kuis (offline-safe & test-safe).
class GameSfxService {
  AudioPlayer? _cluePlayer;
  AudioPlayer? _sfxPlayer;
  final MushafRepository _repo = MushafRepository();

  Future<void> playAyahClue({
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final bundledAsset = _repo.resolveBundledAyahMp3(
      qari: QariProfile.childFriendly,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );

    try {
      _cluePlayer ??= AudioPlayer();
      await _cluePlayer!.stop();
      await _cluePlayer!.setVolume(1.0);

      if (bundledAsset != null) {
        await _cluePlayer!.setAsset(bundledAsset);
        unawaited(_cluePlayer!.play().catchError((Object _) {}));
        return;
      }

      final cached = await AyahAudioCache.cachedPath(surahNumber, ayahNumber);
      if (cached != null) {
        try {
          await _cluePlayer!.setFilePath(cached);
          unawaited(_cluePlayer!.play().catchError((Object _) {}));
          return;
        } catch (_) {}
      }

      // Coba streaming online bila soal berasal dari surah Juz 30 di luar 7 surah lokal
      final urls = _repo.resolveStreamingAyahUrls(
        qari: QariProfile.childFriendly,
        surahNumber: surahNumber,
        ayahNumber: ayahNumber,
      );
      for (final url in urls) {
        try {
          await _cluePlayer!
              .setUrl(url)
              .timeout(const Duration(milliseconds: 5000));
          AyahAudioCache.cacheInBackground(surahNumber, ayahNumber, url);
          unawaited(_cluePlayer!.play().catchError((Object _) {}));
          return;
        } on MissingPluginException {
          return;
        } catch (_) {
          // Coba URL berikutnya; bila offline penuh, soal tetap tampil lengkap di layar.
        }
      }
    } on MissingPluginException {
      // Aman di lingkungan widget test.
    } catch (_) {}
  }

  /// Menghentikan audio soal (dipanggil saat pindah soal / keluar layar).
  Future<void> stopClue() async {
    try {
      await _cluePlayer?.stop();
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
      unawaited(_sfxPlayer!.play().catchError((Object _) {}));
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
