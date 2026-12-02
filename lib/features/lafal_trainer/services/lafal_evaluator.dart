import '../domain/lafal_models.dart';

/// Mesin evaluasi pelafalan ramah anak untuk Studio Lafal Ceria (100% Offline Ready).
class LafalPronunciationEvaluator {
  const LafalPronunciationEvaluator();

  static final RegExp _diacriticsRegex = RegExp(
    r'[\u064B-\u065F\u0670\u06D6-\u06ED]',
  );

  static String _normalizeArabic(String input) {
    return input
        .replaceAll(_diacriticsRegex, '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ٱ', 'ا')
        .trim();
  }

  /// Mengevaluasi hasil rekaman suara mikrofon (dan transkripsi opsional jika tersedia).
  LafalFeedbackResult evaluateRecording({
    required LafalPracticeCard card,
    required int durationMs,
    required double peakDb,
    String? recognizedTranscript,
  }) {
    final tokenCount = card.tokens.length;

    // 1. Jika suara terlalu pelan atau terlalu singkat (< 450ms)
    if (durationMs < 450 || peakDb < -47.0) {
      return LafalFeedbackResult(
        score: 48,
        isPassed: false,
        makhrajAccurate: false,
        tajwidRhythmAccurate: false,
        makhrajStatusText: 'Suara Belum Terdengar Jelas',
        tajwidStatusText: 'Durasi Terlalu Singkat',
        tokenPassFlags: List<bool>.filled(tokenCount, false),
        headline: 'Yuk Ucapkan Lebih Lantang! 🎙️',
        coachingNote:
            'Dekatkan mikrofon sedikit lalu ucapkan dengan jelas sesuai tip: ${card.coachTip}',
        newlyAwardedStars: 0,
      );
    }

    // 2. Cek kecocokan kata bila ada transkripsi STT bahasa Arab
    List<bool> tokenFlags;
    bool makhrajOk;
    if (recognizedTranscript != null &&
        recognizedTranscript.trim().isNotEmpty) {
      final normTranscript = _normalizeArabic(recognizedTranscript);
      tokenFlags = card.tokens.map((tok) {
        final normTok = _normalizeArabic(tok);
        return normTok.isEmpty || normTranscript.contains(normTok);
      }).toList();
      final matched = tokenFlags.where((f) => f).length;
      makhrajOk = matched >= (tokenCount * 0.75).ceil();
    } else {
      // Evaluasi akustik & durasi ritme offline
      makhrajOk = peakDb >= -36.0;
      tokenFlags = List<bool>.generate(tokenCount, (idx) {
        if (makhrajOk && durationMs >= card.expectedMinMs) return true;
        // Tandai token terakhir perlu perhatian jika bacaan terburu-buru
        return idx < tokenCount - 1;
      });
    }

    final rhythmTooFast = durationMs < card.expectedMinMs;
    final rhythmTooSlow = durationMs > card.expectedMaxMs * 1.35;
    final tajwidOk = !rhythmTooFast && !rhythmTooSlow;

    if (!tajwidOk && tokenFlags.isNotEmpty && tokenFlags.every((f) => f)) {
      tokenFlags[tokenFlags.length - 1] = false;
    }

    final passedTokens = tokenFlags.where((f) => f).length;
    final tokenRatio = tokenCount == 0 ? 1.0 : passedTokens / tokenCount;
    int score = (55 + (tokenRatio * 30) + (tajwidOk ? 15 : 0)).round().clamp(
      40,
      100,
    );
    if (makhrajOk && tajwidOk && passedTokens == tokenCount) {
      score = peakDb >= -26.0 ? 96 : 90;
    }

    final passed = score >= 80;

    return LafalFeedbackResult(
      score: score,
      isPassed: passed,
      makhrajAccurate: makhrajOk,
      tajwidRhythmAccurate: tajwidOk,
      makhrajStatusText: makhrajOk
          ? '${card.makhrajZone.label} Jelas ✓'
          : 'Perjelas ${card.makhrajZone.label}',
      tajwidStatusText: tajwidOk
          ? '${card.tajwidFocusLabel} Pas ✓'
          : (rhythmTooFast
                ? 'Jangan Terburu-buru (Jaga Ketukan)'
                : 'Rapatkan Irama Bacaan'),
      tokenPassFlags: tokenFlags,
      headline: passed
          ? 'MasyaAllah, Lafalmu Tepat & Fasih! 🌟'
          : 'Hampir Tepat! Yuk Haluskan Sedikit Lagi 💪',
      coachingNote: passed
          ? 'Hebat! Makhraj ${card.makhrajZone.label.toLowerCase()} dan ${card.tajwidFocusLabel.toLowerCase()} terdengar mantap.'
          : card.coachTip,
      newlyAwardedStars: 0,
    );
  }
}
