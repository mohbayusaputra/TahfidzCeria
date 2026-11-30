import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Generator SFX Mini-Game & Suara Notifikasi Ceria (Fase 3).
/// Jalankan dengan: dart run tool/generate_phase3_sfx.dart
Future<void> main() async {
  await Directory('assets/audio/sfx').create(recursive: true);
  await Directory('android/app/src/main/res/raw').create(recursive: true);

  // 1. Suara jawaban benar (C5 - E5 - G5 ceria)
  await File('assets/audio/sfx/correct_chime.wav').writeAsBytes(
    _buildMelodyWav(
      notesHz: [523.25, 659.25, 783.99],
      noteDurationSec: 0.12,
    ),
  );

  // 2. Suara petunjuk lembut saat jawaban belum tepat (tidak mengagetkan anak)
  await File('assets/audio/sfx/wrong_gentle.wav').writeAsBytes(
    _buildMelodyWav(
      notesHz: [349.23, 311.13],
      noteDurationSec: 0.15,
      amplitude: 0.25,
    ),
  );

  // 3. Suara selebrasi menang kuis / buka lencana (C5 - E5 - G5 - C6)
  await File('assets/audio/sfx/win_fanfare.wav').writeAsBytes(
    _buildMelodyWav(
      notesHz: [523.25, 659.25, 783.99, 1046.50],
      noteDurationSec: 0.16,
    ),
  );

  // 4. Suara lonceng ceria notifikasi pengingat murajaah Android (res/raw/ceria_notif.wav)
  await File('android/app/src/main/res/raw/ceria_notif.wav').writeAsBytes(
    _buildMelodyWav(
      notesHz: [587.33, 739.99, 880.00, 1174.66],
      noteDurationSec: 0.18,
      amplitude: 0.42,
    ),
  );
}

Uint8List _buildMelodyWav({
  required List<double> notesHz,
  required double noteDurationSec,
  double amplitude = 0.36,
}) {
  const int sampleRate = 22050;
  final int samplesPerNote = (sampleRate * noteDurationSec).round();
  final int tailSamples = (sampleRate * 0.18).round();
  final int totalSamples = (samplesPerNote * notesHz.length) + tailSamples;
  final pcm = Int16List(totalSamples);

  for (int n = 0; n < notesHz.length; n++) {
    final freq = notesHz[n];
    final start = n * samplesPerNote;
    final len = samplesPerNote + tailSamples;

    for (int i = 0; i < len && (start + i) < totalSamples; i++) {
      final t = i / sampleRate;
      final p = i / len;
      final attack = (i / (sampleRate * 0.015)).clamp(0.0, 1.0);
      final decay = math.exp(-3.4 * p);
      final env = attack * decay;
      final wave =
          0.70 * math.sin(2 * math.pi * freq * t) +
          0.22 * math.sin(2 * math.pi * (freq * 2.0) * t) +
          0.08 * math.sin(2 * math.pi * (freq * 3.0) * t);
      final existing = pcm[start + i];
      final mixed =
          existing + (wave * env * amplitude * 32767.0).round();
      pcm[start + i] = mixed.clamp(-32768, 32767);
    }
  }

  return _encodeWav(pcm, sampleRate);
}

Uint8List _encodeWav(Int16List samples, int sampleRate) {
  final int dataSize = samples.length * 2;
  final int fileSize = 36 + dataSize;
  final buf = ByteData(44 + dataSize);

  void ascii(int offset, String s) {
    for (int i = 0; i < s.length; i++) {
      buf.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  ascii(0, 'RIFF');
  buf.setUint32(4, fileSize, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  buf.setUint32(16, 16, Endian.little);
  buf.setUint16(20, 1, Endian.little);
  buf.setUint16(22, 1, Endian.little);
  buf.setUint32(24, sampleRate, Endian.little);
  buf.setUint32(28, sampleRate * 2, Endian.little);
  buf.setUint16(32, 2, Endian.little);
  buf.setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  buf.setUint32(40, dataSize, Endian.little);

  for (int i = 0; i < samples.length; i++) {
    buf.setInt16(44 + (i * 2), samples[i], Endian.little);
  }
  return buf.buffer.asUint8List();
}
