import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'arabic_tts_bridge.dart';

class _IoArabicTtsBridge implements ArabicTtsPlatformBridge {
  _IoArabicTtsBridge() {
    _channel.setMethodCallHandler(_handleChannelCallback);
  }

  static const MethodChannel _channel = MethodChannel(
    'tahfidz_ceria/arabic_tts',
  );

  void Function(String sessionId)? _onComplete;
  String? _activeSessionId;
  Process? _desktopProcess;

  Future<dynamic> _handleChannelCallback(MethodCall call) async {
    if (call.method == 'onComplete' || call.method == 'onError') {
      final map = call.arguments;
      final sid = map is Map ? map['sessionId'] as String? : null;
      if (sid != null && sid == _activeSessionId) {
        _onComplete?.call(sid);
      }
    }
  }

  @override
  Future<bool> speak({
    required String arabicText,
    required double rate,
    required String sessionId,
    required void Function(String sessionId) onComplete,
  }) async {
    await stop();
    _activeSessionId = sessionId;
    _onComplete = onComplete;

    if (Platform.isAndroid || Platform.isIOS) {
      try {
        final ok = await _channel.invokeMethod<bool>('speak', {
          'text': arabicText,
          'rate': rate,
          'sessionId': sessionId,
        });
        return ok ?? false;
      } on MissingPluginException {
        return false;
      } catch (_) {
        return false;
      }
    }

    if (Platform.isWindows) {
      return _speakWindowsArabic(
        arabicText: arabicText,
        rate: rate,
        sessionId: sessionId,
        onComplete: onComplete,
      );
    }

    if (Platform.isMacOS) {
      return _speakMacOsArabic(
        arabicText: arabicText,
        rate: rate,
        sessionId: sessionId,
        onComplete: onComplete,
      );
    }

    return false;
  }

  Future<bool> _speakWindowsArabic({
    required String arabicText,
    required double rate,
    required String sessionId,
    required void Function(String sessionId) onComplete,
  }) async {
    try {
      final encodedText = base64Encode(utf8.encode(arabicText));
      final sapiRate = ((rate - 1.0) * 6).round().clamp(-5, 4);
      final psScript =
          "Add-Type -AssemblyName System.Speech; "
          "\$s = New-Object System.Speech.Synthesis.SpeechSynthesizer; "
          "\$v = \$s.GetInstalledVoices() | Where-Object { \$_.Enabled -and \$_.VoiceInfo.Culture.Name -like 'ar*' } | Select-Object -First 1; "
          "if (\$null -eq \$v) { exit 2 }; "
          "\$s.SelectVoice(\$v.VoiceInfo.Name); "
          "\$s.Rate = $sapiRate; "
          "\$txt = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String('$encodedText')); "
          "\$s.Speak(\$txt);";

      final proc = await Process.start('powershell', [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        psScript,
      ]);
      _desktopProcess = proc;

      // Tunggu sebentar untuk mendeteksi bila voice pack Arab tidak terpasang (exit 2 cepat).
      final exitFuture = proc.exitCode;
      final quickExit = await Future.any<int?>([
        exitFuture,
        Future<int?>.delayed(const Duration(milliseconds: 220), () => null),
      ]);
      if (quickExit != null) {
        if ( identical(_desktopProcess, proc)) _desktopProcess = null;
        if (quickExit == 0) {
          if (_activeSessionId == sessionId) onComplete(sessionId);
          return true;
        }
        return false;
      }

      unawaited(
        exitFuture.then((_) {
          if (identical(_desktopProcess, proc)) {
            _desktopProcess = null;
          }
          if (_activeSessionId == sessionId) {
            onComplete(sessionId);
          }
        }),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _speakMacOsArabic({
    required String arabicText,
    required double rate,
    required String sessionId,
    required void Function(String sessionId) onComplete,
  }) async {
    try {
      final wpm = (165 * rate).round().clamp(90, 240);
      final proc = await Process.start('say', [
        '-v',
        'Maged',
        '-r',
        '$wpm',
        arabicText,
      ]);
      _desktopProcess = proc;
      unawaited(
        proc.exitCode.then((code) {
          if (identical(_desktopProcess, proc)) {
            _desktopProcess = null;
          }
          if (code == 0 && _activeSessionId == sessionId) {
            onComplete(sessionId);
          }
        }),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    _activeSessionId = null;
    final proc = _desktopProcess;
    _desktopProcess = null;
    if (proc != null) {
      try {
        proc.kill();
      } catch (_) {}
    }
    if (Platform.isAndroid || Platform.isIOS) {
      try {
        await _channel.invokeMethod<void>('stop');
      } on MissingPluginException {
        // Diabaikan saat widget test.
      } catch (_) {}
    }
  }
}

ArabicTtsPlatformBridge createPlatformTtsBridge() => _IoArabicTtsBridge();
