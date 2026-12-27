import 'arabic_tts_bridge_stub.dart'
    if (dart.library.io) 'arabic_tts_bridge_io.dart'
    if (dart.library.js_interop) 'arabic_tts_bridge_web.dart';

/// Bridge lintas-platform untuk membacakan teks Arab berharakat via TTS sistem
/// saat berkas MP3 lokal (`assets/audio/lafal/<id>.mp3` atau `assets/audio/duas/<id>.mp3`)
/// belum tersedia di dalam bundel aset.
abstract interface class ArabicTtsPlatformBridge {
  Future<bool> speak({
    required String arabicText,
    required double rate,
    required String sessionId,
    required void Function(String sessionId) onComplete,
  });

  Future<void> stop();
}

ArabicTtsPlatformBridge createArabicTtsBridge() => createPlatformTtsBridge();
