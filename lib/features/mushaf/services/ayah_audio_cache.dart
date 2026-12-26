import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../../core/utils/local_file_ops.dart';

/// Cache lokal audio ayat (auto-cache): pertama kali diputar online, lalu
/// disimpan di penyimpanan aplikasi agar pemutaran berikutnya 100% offline.
abstract final class AyahAudioCache {
  static const String _folderName = 'ayah_audio_sudais';
  static final Set<String> _downloading = <String>{};

  static String _name(int surah, int ayah) =>
      '${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  /// Path file cache bila ayat sudah pernah diunduh, selain itu `null`.
  static Future<String?> cachedPath(int surah, int ayah) async {
    if (kIsWeb) return null;
    return readCachedAudioFilePath(
      folderName: _folderName,
      fileName: _name(surah, ayah),
    );
  }

  /// Mengunduh [url] ke cache di latar belakang (tanpa memblokir pemutaran).
  static void cacheInBackground(int surah, int ayah, String url) {
    if (kIsWeb) return;
    final key = _name(surah, ayah);
    if (!_downloading.add(key)) return;
    unawaited(() async {
      try {
        final existing = await readCachedAudioFilePath(
          folderName: _folderName,
          fileName: key,
        );
        if (existing != null) return;
        final res = await http
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 25));
        if (res.statusCode == 200 && res.bodyBytes.length > 1024) {
          await writeCachedAudioBytes(
            folderName: _folderName,
            fileName: key,
            bytes: res.bodyBytes,
          );
        }
      } catch (_) {
        // Gagal unduh tidak mengganggu pemutaran.
      } finally {
        _downloading.remove(key);
      }
    }());
  }
}
