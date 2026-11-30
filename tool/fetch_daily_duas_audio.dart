import 'dart:convert';
import 'dart:io';

/// Mengunduh berkas audio MP3 asli untuk 12 Doa Harian Anak agar 100% tersimpan
/// secara offline di dalam `assets/audio/duas/`.
Future<void> main() async {
  final outDir = Directory('assets/audio/duas');
  await outDir.create(recursive: true);

  final client = HttpClient();

  Future<bool> download(String url, String fileName) async {
    final safeUrl = url.replaceFirst('http://', 'https://');
    final target = File('${outDir.path}/$fileName');
    if (await target.exists() && await target.length() > 1000) {
      return true;
    }
    try {
      final req = await client.getUrl(Uri.parse(safeUrl));
      final res = await req.close();
      if (res.statusCode == 200) {
        final bytes = await res.fold<List<int>>([], (a, b) => a..addAll(b));
        if (bytes.length > 1000) {
          await target.writeAsBytes(bytes);
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  // Ambil peta judul -> audio pertama dari Hisnul Muslim API
  final req = await client.getUrl(
    Uri.parse('https://www.hisnmuslim.com/api/en/husn_en.json'),
  );
  final res = await req.close();
  final rawBytes = await res.fold<List<int>>([], (a, b) => a..addAll(b));
  final cleanJson = utf8.decode(
    rawBytes.skipWhile((b) => b != 123).toList(),
    allowMalformed: true,
  );
  final parsed = jsonDecode(cleanJson) as Map<String, dynamic>;
  final chapters = (parsed['English'] as List<dynamic>)
      .cast<Map<String, dynamic>>();

  String? findHisnAudio(String keyword) {
    for (final ch in chapters) {
      final title = (ch['TITLE'] as String? ?? '').toLowerCase();
      if (title.contains(keyword.toLowerCase())) {
        final chAudio = ch['AUDIO_URL'] as String?;
        if (chAudio != null && chAudio.isNotEmpty) {
          stdout.writeln('Matched "$keyword" -> ${ch['TITLE']} ($chAudio)');
          return chAudio;
        }
      }
    }
    return null;
  }

  final targets = <String, String>{
    // 1. Doa Sebelum Belajar / Tambah Ilmu (QS. Thaha: 114 — potongan doa atau penuh)
    'dua_01_belajar.mp3':
        'https://everyayah.com/data/Alafasy_64kbps/020025.mp3', // Rabbi syrahli shadri
    // 2. Doa Kedua Orang Tua (QS. Al-Isra: 24)
    'dua_02_orangtua.mp3':
        'https://everyayah.com/data/Alafasy_64kbps/017024.mp3',
    // 3. Doa Sebelum Makan
    'dua_03_sebelum_makan.mp3':
        findHisnAudio('before eating') ??
        'https://everyayah.com/data/Alafasy_64kbps/001001.mp3',
    // 4. Doa Sesudah Makan
    'dua_04_sesudah_makan.mp3':
        findHisnAudio('completing a meal') ??
        findHisnAudio('after eating') ??
        'https://everyayah.com/data/Alafasy_64kbps/001002.mp3',
    // 5. Doa Sebelum Tidur
    'dua_05_sebelum_tidur.mp3':
        findHisnAudio('sleeping') ?? 'https://www.hisnmuslim.com/audio/ar/28.mp3',
    // 6. Doa Bangun Tidur
    'dua_06_bangun_tidur.mp3':
        findHisnAudio('waking up') ?? 'https://www.hisnmuslim.com/audio/ar/1.mp3',
    // 7. Doa Masuk Masjid
    'dua_07_masuk_masjid.mp3':
        findHisnAudio('entering the mosque') ??
        'https://www.hisnmuslim.com/audio/ar/20.mp3',
    // 8. Doa Keluar Masjid
    'dua_08_keluar_masjid.mp3':
        findHisnAudio('leaving the mosque') ??
        'https://www.hisnmuslim.com/audio/ar/21.mp3',
    // 9. Doa Keluar Rumah
    'dua_09_keluar_rumah.mp3':
        findHisnAudio('leaving the home') ??
        'https://www.hisnmuslim.com/audio/ar/16.mp3',
    // 10. Doa Masuk Kamar Mandi
    'dua_10_masuk_toilet.mp3':
        findHisnAudio('entering the toilet') ??
        'https://www.hisnmuslim.com/audio/ar/6.mp3',
    // 11. Doa Keluar Kamar Mandi
    'dua_11_keluar_toilet.mp3':
        findHisnAudio('leaving the toilet') ??
        'https://www.hisnmuslim.com/audio/ar/7.mp3',
    // 12. Doa Kebaikan Dunia & Akhirat / Sapu Jagat (QS. Al-Baqarah: 201)
    'dua_12_sapu_jagat.mp3':
        'https://everyayah.com/data/Alafasy_64kbps/002201.mp3',
  };

  int okCount = 0;
  for (final entry in targets.entries) {
    final ok = await download(entry.value, entry.key);
    stdout.writeln('${ok ? "OK" : "FALLBACK"} -> ${entry.key} (${entry.value})');
    if (ok) okCount++;
  }
  stdout.writeln('Downloaded $okCount / ${targets.length} dua audio files.');
  client.close();
}
