// Unduh data Al-Qur'an 604 halaman (Quran.com API v4) -> assets/quran/ (offline).
// Jalankan sekali: dart run tool/fetch_quran_data.dart
// Format halaman: {"p":1,"j":1,"l":[[word..]..],"ln":[nomor baris..],"tr":{"1:1":".."}}
// word = {"s":surah,"a":ayah,"i":posisi,"e":1 (penanda akhir ayat),"t":[[teks,kelasTajwid?]..]}
import 'dart:convert';
import 'dart:io';

const base = 'https://api.quran.com/api/v4';
final client = HttpClient();

Future<Map<String, dynamic>> get(String url) async {
  for (var n = 0; n < 6; n++) {
    try {
      final req = await client.getUrl(Uri.parse(url));
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode == 200) return jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {}
    await Future.delayed(Duration(milliseconds: 1500 * (n + 1)));
  }
  throw Exception('gagal: $url');
}

final tag = RegExp(
    r'<tajweed class=([a-z_]+)>(.*?)</tajweed>|<span class=end>.*?</span>|([^<]+)',
    dotAll: true);

List<List<List<String>>> tajweedWords(String html) {
  final words = <List<List<String>>>[];
  var cur = <List<String>>[];
  void feed(String text, String? cls) {
    for (final m in RegExp(r'(\s+)|(\S+)').allMatches(text)) {
      if (m.group(1) != null) {
        if (cur.isNotEmpty) {
          words.add(cur);
          cur = [];
        }
      } else {
        cur.add(cls == null ? [m.group(2)!] : [m.group(2)!, cls]);
      }
    }
  }

  for (final m in tag.allMatches(html)) {
    if (m.group(1) != null) {
      feed(m.group(2)!, m.group(1));
    } else if (m.group(3) != null) {
      feed(m.group(3)!, null);
    }
  }
  if (cur.isNotEmpty) words.add(cur);
  return words;
}

int mismatches = 0;
int remapped = 0;
int plainFallback = 0;

/// Pastikan teks segmen tajwid memakai kodepoint text_uthmani (agar didukung font).
List<List<String>> fit(List<List<String>> segs, String base) {
  final joined = segs.map((s) => s[0]).join();
  if (joined == base) return segs;
  if (joined.length == base.length) {
    remapped++;
    var pos = 0;
    final out = <List<String>>[];
    for (final s in segs) {
      final len = s[0].length;
      out.add([base.substring(pos, pos + len), if (s.length > 1) s[1]]);
      pos += len;
    }
    return out;
  }
  // Panjang berbeda: petakan batas segmen secara proporsional, lalu geser agar
  // tanda baca/harakat tetap menempel pada huruf sebelumnya.
  plainFallback++;
  bool isMark(int c) =>
      (c >= 0x064B && c <= 0x065F) ||
      c == 0x0670 ||
      c == 0x0640 ||
      c == 0x200C ||
      (c >= 0x06D6 && c <= 0x06ED) ||
      (c >= 0x08D3 && c <= 0x08FF);
  final out = <List<String>>[];
  var acc = 0;
  var prev = 0;
  for (var k = 0; k < segs.length; k++) {
    acc += segs[k][0].length;
    var b = k == segs.length - 1
        ? base.length
        : (acc / joined.length * base.length).round().clamp(prev, base.length);
    while (k != segs.length - 1 && b < base.length && isMark(base.codeUnitAt(b))) {
      b++;
    }
    if (b > prev) {
      out.add([base.substring(prev, b), if (segs[k].length > 1) segs[k][1]]);
    }
    prev = b;
  }
  return out;
}

Future<void> fetchPage(int n, Directory out) async {
  final verses = <dynamic>[];
  var pg = 1;
  while (true) {
    final d = await get('$base/verses/by_page/$n?words=true'
        '&word_fields=text_uthmani,line_number,page_number'
        '&fields=text_uthmani_tajweed,juz_number&translations=33&per_page=50&page=$pg');
    verses.addAll(d['verses'] as List);
    final next = (d['pagination'] as Map)['next_page'];
    if (next == null) break;
    pg = next as int;
  }
  final lines = <int, List<Map<String, dynamic>>>{};
  final tr = <String, String>{};
  var juz = 0;
  for (final v in verses) {
    final key = v['verse_key'] as String;
    final sa = key.split(':').map(int.parse).toList();
    if (juz == 0) juz = v['juz_number'] as int;
    var tw = tajweedWords(v['text_uthmani_tajweed'] as String);
    final words = v['words'] as List;
    final real = words.where((w) => w['char_type_name'] == 'word').length;
    final aligned = tw.length == real;
    if (!aligned) mismatches++;
    var k = 0;
    var onPage = false;
    final allWords = !words.any((w) => w['page_number'] == n);
    for (final w in words) {
      final end = w['char_type_name'] == 'end';
      final idx = k;
      if (!end) k++;
      if (!allWords && w['page_number'] != n) continue;
      onPage = true;
      final segs = end
          ? [
              [w['text_uthmani']]
            ]
          : (aligned
              ? fit(tw[idx], w['text_uthmani'] as String)
              : [
                  [w['text_uthmani']]
                ]);
      final item = <String, dynamic>{
        's': sa[0],
        'a': sa[1],
        'i': w['position'],
        't': segs,
        if (end) 'e': 1,
      };
      (lines[w['line_number'] as int] ??= []).add(item);
    }
    if (onPage) {
      final t = (v['translations'] as List)[0]['text'] as String;
      tr[key] = t.replaceAll(RegExp(r'<sup.*?</sup>'), '').trim();
    }
  }
  final keys = lines.keys.toList()..sort();
  final data = {
    'p': n,
    'j': juz,
    'l': [for (final k in keys) lines[k]],
    'ln': keys,
    'tr': tr,
  };
  File('${out.path}/pages/page_${n.toString().padLeft(3, '0')}.json')
      .writeAsStringSync(jsonEncode(data));
}

Future<void> main() async {
  final out = Directory('assets/quran')..createSync(recursive: true);
  Directory('assets/quran/pages').createSync(recursive: true);
  final ch = (await get('$base/chapters?language=id'))['chapters'] as List;
  File('assets/quran/surahs.json').writeAsStringSync(jsonEncode([
    for (final c in ch)
      {
        'n': c['id'],
        'lat': c['name_simple'],
        'ar': c['name_arabic'],
        'id': c['translated_name']['name'],
        'v': c['verses_count'],
        'p': c['pages'],
        'rev': c['revelation_place'],
      }
  ]));
  final todo = [
    for (var n = 1; n <= 604; n++)
      if (!File('assets/quran/pages/page_${n.toString().padLeft(3, '0')}.json')
          .existsSync())
        n
  ];
  var i = 0;
  Future<void> worker() async {
    while (i < todo.length) {
      final n = todo[i++];
      await fetchPage(n, out);
      if (n % 50 == 0) stdout.writeln('page $n');
    }
  }

  await Future.wait([for (var w = 0; w < 6; w++) worker()]);
  stdout.writeln(
    'selesai. verse tidak sejajar: $mismatches, remap: $remapped, plain: $plainFallback',
  );
  exit(0);
}

