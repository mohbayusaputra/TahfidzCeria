import 'dart:js_interop';
import 'arabic_tts_bridge.dart';

@JS('window.speechSynthesis')
external _WebSpeechSynthesis? get _speechSynthesis;

extension type _WebSpeechSynthesis._(JSObject _) implements JSObject {
  external void cancel();
  external void speak(_WebSpeechUtterance utterance);
}

@JS('SpeechSynthesisUtterance')
extension type _WebSpeechUtterance._(JSObject _) implements JSObject {
  external factory _WebSpeechUtterance(String text);
  external set lang(String value);
  external set rate(double value);
  external set onend(JSFunction? callback);
  external set onerror(JSFunction? callback);
}

class _WebArabicTtsBridge implements ArabicTtsPlatformBridge {
  String? _activeSessionId;

  @override
  Future<bool> speak({
    required String arabicText,
    required double rate,
    required String sessionId,
    required void Function(String sessionId) onComplete,
  }) async {
    final synth = _speechSynthesis;
    if (synth == null || arabicText.trim().isEmpty) return false;
    try {
      synth.cancel();
      _activeSessionId = sessionId;
      final utterance = _WebSpeechUtterance(arabicText)
        ..lang = 'ar-SA'
        ..rate = rate.clamp(0.5, 1.3);
      void finish() {
        if (_activeSessionId == sessionId) {
          onComplete(sessionId);
        }
      }

      utterance.onend = (() => finish()).toJS;
      utterance.onerror = (() => finish()).toJS;
      synth.speak(utterance);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    _activeSessionId = null;
    try {
      _speechSynthesis?.cancel();
    } catch (_) {}
  }
}

ArabicTtsPlatformBridge createPlatformTtsBridge() => _WebArabicTtsBridge();
