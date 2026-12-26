import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import '../../../../core/utils/local_file_ops.dart';
import '../domain/recitation_evaluation.dart';
import '../domain/tajwid_lesson_models.dart';

/// Kontrak abstrak penilaian bacaan Mode Ngaji (Open Mic) agar dapat memakai
/// AI Speech-to-Text API ketika online maupun evaluator lokal saat offline.
abstract interface class RecitationEvaluator {
  Future<RecitationEvaluationResult> evaluate({
    required UstadzAyahLesson lesson,
    String? audioFilePath,
    String? onDeviceTranscript,
    required int recordedDurationMs,
    required double peakAmplitudeDb,
  });
}

/// Normalisasi huruf Arab (menghapus harakat & menyamakan varian Alif/Ta Marbutah)
/// untuk pencocokan kata hasil Speech-to-Text secara adil.
String normalizeArabicForComparison(String input) {
  final stripped = input.replaceAll(
    RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]'),
    '',
  );
  return stripped
      .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .trim();
}

/// Adapter Online AI Speech-to-Text (kompatibel dengan endpoint OpenAI Whisper
/// `/v1/audio/transcriptions` atau gateway STT serupa). Otomatis jatuh ke
/// `LocalRecitationEvaluator` jika offline atau API Key belum diisi.
class HybridAiAndLocalRecitationEvaluator implements RecitationEvaluator {
  HybridAiAndLocalRecitationEvaluator({
    required this.localFallback,
    this.apiKey,
    this.endpointUrl = 'https://api.openai.com/v1/audio/transcriptions',
  });

  final LocalRecitationEvaluator localFallback;
  final String? apiKey;
  final String endpointUrl;

  @override
  Future<RecitationEvaluationResult> evaluate({
    required UstadzAyahLesson lesson,
    String? audioFilePath,
    String? onDeviceTranscript,
    required int recordedDurationMs,
    required double peakAmplitudeDb,
  }) async {
    final cleanKey = apiKey?.trim() ?? '';
    if (cleanKey.isNotEmpty &&
        audioFilePath != null &&
        localFileExistsSync(audioFilePath)) {
      try {
        final request = http.MultipartRequest('POST', Uri.parse(endpointUrl))
          ..headers['Authorization'] = 'Bearer $cleanKey'
          ..fields['model'] = 'whisper-1'
          ..fields['language'] = 'ar'
          ..fields['prompt'] = lesson.fullArabic
          ..files.add(await http.MultipartFile.fromPath('file', audioFilePath));

        final streamed = await request.send().timeout(
          const Duration(seconds: 12),
        );
        if (streamed.statusCode == 200) {
          final body = await streamed.stream.bytesToString();
          final json = jsonDecode(body) as Map<String, dynamic>;
          final transcript = (json['text'] as String?)?.trim() ?? '';
          if (transcript.isNotEmpty) {
            return localFallback.evaluateFromTranscript(
              lesson: lesson,
              transcript: transcript,
              recordedDurationMs: recordedDurationMs,
              sourceLabel: 'AI Cloud Speech-to-Text',
            );
          }
        }
      } catch (_) {
        // Jika koneksi internet terputus / timeout, otomatis lanjut ke evaluator lokal.
      }
    }

    return localFallback.evaluate(
      lesson: lesson,
      audioFilePath: audioFilePath,
      onDeviceTranscript: onDeviceTranscript,
      recordedDurationMs: recordedDurationMs,
      peakAmplitudeDb: peakAmplitudeDb,
    );
  }
}

/// Evaluator Lokal Offline untuk pengujian awal maupun penggunaan tanpa internet:
/// Memanfaatkan transkrip perangkat (bila ada) serta analisis durasi bacaan,
/// keaktifan suara mikrofon, dan titik rawan Tajwid/Makhraj pada tiap kata.
class LocalRecitationEvaluator implements RecitationEvaluator {
  const LocalRecitationEvaluator();

  @override
  Future<RecitationEvaluationResult> evaluate({
    required UstadzAyahLesson lesson,
    String? audioFilePath,
    String? onDeviceTranscript,
    required int recordedDurationMs,
    required double peakAmplitudeDb,
  }) async {
    final cleanTranscript = onDeviceTranscript?.trim() ?? '';
    if (cleanTranscript.isNotEmpty) {
      return evaluateFromTranscript(
        lesson: lesson,
        transcript: cleanTranscript,
        recordedDurationMs: recordedDurationMs,
        sourceLabel: 'Pengenalan Suara Perangkat (Offline)',
      );
    }

    // Evaluasi akustik & artikulasi berdasarkan durasi dan volume rekaman mikrofon
    final isTooShortOrSilent =
        recordedDurationMs < 950 || peakAmplitudeDb < -44.0;
    if (isTooShortOrSilent) {
      final feedbacks = <EvaluatedWordFeedback>[];
      for (int i = 0; i < lesson.words.length; i++) {
        final w = lesson.words[i];
        final isTajwidFocus = w.tajwidRule != TajwidRuleType.normal;
        feedbacks.add(
          EvaluatedWordFeedback(
            wordIndex: i,
            arabicWord: w.arabicWord,
            category: isTajwidFocus
                ? WordIssueCategory.tajwidIssue
                : WordIssueCategory.makhrajIssue,
            issueTitle: isTajwidFocus
                ? 'Perhatikan ${w.tajwidRule.label}'
                : 'Suara Kurang Terdengar pada Huruf ${w.makhrajLetter}',
            correctionGuide: isTajwidFocus ? w.tajwidTip : w.makhrajTip,
          ),
        );
      }

      return RecitationEvaluationResult(
        score: 52,
        predicateTitle: 'Ayo Dekatkan Suaramu!',
        evaluatorSource: 'Evaluasi Akustik Lokal (Offline)',
        summaryFeedback:
            'Suara rekaman masih terlalu pelan atau singkat. Dekatkan mulut ke mikrofon lalu baca setiap kata dengan tartil ya!',
        wordFeedbacks: feedbacks,
      );
    }

    final ratio = recordedDurationMs / lesson.expectedDurationMs;
    final feedbacks = <EvaluatedWordFeedback>[];
    int penalty = 0;

    for (int i = 0; i < lesson.words.length; i++) {
      final w = lesson.words[i];

      // Jika bacaan terlalu terburu-buru (ratio < 0.78), tandai kata ber-Mad / Ghunnah
      if (ratio < 0.78 &&
          (w.tajwidRule == TajwidRuleType.mad ||
              w.tajwidRule == TajwidRuleType.ghunnah ||
              w.tajwidRule == TajwidRuleType.lamJalalah)) {
        penalty += 14;
        feedbacks.add(
          EvaluatedWordFeedback(
            wordIndex: i,
            arabicWord: w.arabicWord,
            category: WordIssueCategory.tajwidIssue,
            issueTitle: 'Kurang Panjang / Dengung (${w.tajwidRule.label})',
            correctionGuide: w.tajwidTip,
          ),
        );
      } else if (ratio < 0.88 && i == lesson.words.length - 1) {
        // Kata terakhir sering terpotong pantulan Qalqalah / akhiran hurufnya
        penalty += 10;
        feedbacks.add(
          EvaluatedWordFeedback(
            wordIndex: i,
            arabicWord: w.arabicWord,
            category: w.tajwidRule == TajwidRuleType.qalqalah
                ? WordIssueCategory.tajwidIssue
                : WordIssueCategory.makhrajIssue,
            issueTitle: w.tajwidRule == TajwidRuleType.qalqalah
                ? 'Pantulan Akhir Ayat (${w.tajwidRule.label})'
                : 'Kejelasan Makhraj Akhir (${w.makhrajLetter})',
            correctionGuide: w.tajwidRule == TajwidRuleType.qalqalah
                ? w.tajwidTip
                : w.makhrajTip,
          ),
        );
      } else {
        feedbacks.add(
          EvaluatedWordFeedback(
            wordIndex: i,
            arabicWord: w.arabicWord,
            category: WordIssueCategory.correct,
          ),
        );
      }
    }

    final finalScore = (96 - penalty).clamp(60, 98);
    final hasMistakes = feedbacks.any((f) => f.hasIssue);

    return RecitationEvaluationResult(
      score: finalScore,
      predicateTitle: finalScore >= 90
          ? 'Mumtaz! Bacaanmu Bagus Sekali!'
          : 'Jayyid! Sedikit Lagi Sempurna!',
      evaluatorSource: 'Evaluasi Lokal Tartil (Offline)',
      summaryFeedback: hasMistakes
          ? 'Bacaanmu sudah berani dan jelas! Coba perhatikan kata yang ditandai warna di bawah agar panjang tajwid dan pantulan hurufnya makin tepat.'
          : 'MasyaAllah! Tempo tartil, panjang bacaan, dan penekanan ayatmu sudah sangat baik!',
      wordFeedbacks: feedbacks,
    );
  }

  /// Mengevaluasi kecocokan kata demi kata dari hasil transkripsi teks Arab.
  RecitationEvaluationResult evaluateFromTranscript({
    required UstadzAyahLesson lesson,
    required String transcript,
    required int recordedDurationMs,
    required String sourceLabel,
  }) {
    final spokenTokens = transcript
        .split(RegExp(r'\s+'))
        .map(normalizeArabicForComparison)
        .where((s) => s.isNotEmpty)
        .toList();

    final feedbacks = <EvaluatedWordFeedback>[];
    int matchedCount = 0;

    for (int i = 0; i < lesson.words.length; i++) {
      final w = lesson.words[i];
      final targetNorm = normalizeArabicForComparison(w.arabicWord);
      final found = spokenTokens.any(
        (tok) => tok.contains(targetNorm) || targetNorm.contains(tok),
      );

      if (found) {
        // Cek juga apakah durasi terlalu cepat untuk kata berhukum Mad / Ghunnah
        final rushedTajwid =
            recordedDurationMs < (lesson.expectedDurationMs * 0.72) &&
            (w.tajwidRule == TajwidRuleType.mad ||
                w.tajwidRule == TajwidRuleType.ghunnah);

        if (rushedTajwid) {
          feedbacks.add(
            EvaluatedWordFeedback(
              wordIndex: i,
              arabicWord: w.arabicWord,
              category: WordIssueCategory.tajwidIssue,
              issueTitle: 'Tajwid Perlu Dipanjangkan (${w.tajwidRule.label})',
              correctionGuide: w.tajwidTip,
            ),
          );
        } else {
          matchedCount++;
          feedbacks.add(
            EvaluatedWordFeedback(
              wordIndex: i,
              arabicWord: w.arabicWord,
              category: WordIssueCategory.correct,
            ),
          );
        }
      } else {
        feedbacks.add(
          EvaluatedWordFeedback(
            wordIndex: i,
            arabicWord: w.arabicWord,
            category: WordIssueCategory.makhrajIssue,
            issueTitle: 'Koreksi Makhraj Huruf (${w.makhrajLetter})',
            correctionGuide: '${w.makhrajTip}\n(${w.tajwidTip})',
          ),
        );
      }
    }

    final ratioScore = lesson.words.isEmpty
        ? 100
        : ((matchedCount / lesson.words.length) * 100).round();
    final score = math.max(45, ratioScore);

    return RecitationEvaluationResult(
      score: score,
      predicateTitle: score >= 90
          ? 'Mumtaz! Bacaan Tepat!'
          : score >= 70
          ? 'Bagus! Yuk Perbaiki Kata Bertanda!'
          : 'Semangat Berlatih Makhraj & Tajwid!',
      evaluatorSource: sourceLabel,
      recognizedArabicText: transcript,
      summaryFeedback: score >= 90
          ? 'Alhamdulillah, pengucapan huruf dan tajwidmu terdengar jelas dan tepat!'
          : 'Ketuk atau baca kartu koreksi di bawah untuk memperbaiki kata yang berwarna kuning/merah muda ya!',
      wordFeedbacks: feedbacks,
    );
  }
}
