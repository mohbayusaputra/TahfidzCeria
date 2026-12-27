import 'arabic_tts_bridge.dart';

class _StubArabicTtsBridge implements ArabicTtsPlatformBridge {
  @override
  Future<bool> speak({
    required String arabicText,
    required double rate,
    required String sessionId,
    required void Function(String sessionId) onComplete,
  }) async {
    return false;
  }

  @override
  Future<void> stop() async {}
}

ArabicTtsPlatformBridge createPlatformTtsBridge() => _StubArabicTtsBridge();
