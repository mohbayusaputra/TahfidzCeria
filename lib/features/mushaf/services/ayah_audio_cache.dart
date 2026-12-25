import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Cache lokal audio ayat (auto-cache): pertama kali diputar online, lalu
/// disimpan di penyimpanan aplikasi agar pemutaran berikutnya 100% offline.
abstract final class AyahAudioCache {
  static Directory? _dir;
  static final Set<String> _downloading = <String>{};

  static String _name(int surah, int ayah) =>
      '${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  static Future<Directory?> _cacheDir() async {
    if (_dir != null) return _dir;
    try {
      final base = await getApplicationSupportDirectory();
      final dir = Directory('${base.path}/ayah_audio_sudais');
      if (!await dir.exists()) await dir.create(recursive: true);
      return _dir = dir;
    } catch (_) {
      return null;
    }
  }

  /// Path file cache bila ayat sudah pernah diunduh, selain itu `null`.
  static Future<String?> cachedPath(int surah, int ayah) async {
    final dir = await _cacheDir();
    if (dir == null) return null;
    final file = File('${dir.path}/${_name(surah, ayah)}');
    try {
      if (await file.exists() && await file.length() > 1024) return file.path;
    } catch (_) {}
    return null;
  }

  /// Mengunduh [url] ke cache di latar belakang (tanpa memblokir pemutaran).
  static void cacheInBackground(int surah, int ayah, String url) {
    final key = _name(surah, ayah);
    if (!_downloading.add(key)) return;
    unawaited(() async {
      try {
        final dir = await _cacheDir();
        if (dir == null) return;
        final target = File('${dir.path}/$key');
        if (await target.exists()) return;
        final res = await http
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 25));
        if (res.statusCode == 200 && res.bodyBytes.length > 1024) {
          final tmp = File('${target.path}.part');
          await tmp.writeAsBytes(res.bodyBytes, flush: true);
          await tmp.rename(target.path);
        }
      } catch (_) {
        // Gagal unduh tidak mengganggu pemutaran.
      } finally {
        _downloading.remove(key);
      }
    }());
  }
}
