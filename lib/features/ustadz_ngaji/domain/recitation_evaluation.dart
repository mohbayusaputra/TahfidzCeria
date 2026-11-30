import 'package:flutter/foundation.dart';

enum WordIssueCategory {
  /// Bacaan kata sudah tepat.
  correct,

  /// Panjang-pendek Mad atau dengung Ghunnah perlu diperbaiki.
  tajwidIssue,

  /// Tempat keluar huruf (Makhraj) atau pantulan huruf perlu diperjelas.
  makhrajIssue,
}

@immutable
class EvaluatedWordFeedback {
  const EvaluatedWordFeedback({
    required this.wordIndex,
    required this.arabicWord,
    required this.category,
    this.issueTitle,
    this.correctionGuide,
  });

  final int wordIndex;
  final String arabicWord;
  final WordIssueCategory category;
  final String? issueTitle;
  final String? correctionGuide;

  bool get hasIssue => category != WordIssueCategory.correct;
}

/// Hasil evaluasi bacaan anak pada Mode Ngaji (Open Mic).
@immutable
class RecitationEvaluationResult {
  const RecitationEvaluationResult({
    required this.score,
    required this.predicateTitle,
    required this.evaluatorSource,
    required this.summaryFeedback,
    required this.wordFeedbacks,
    this.recognizedArabicText,
  });

  final int score;
  final String predicateTitle;
  final String evaluatorSource;
  final String summaryFeedback;
  final List<EvaluatedWordFeedback> wordFeedbacks;
  final String? recognizedArabicText;

  List<EvaluatedWordFeedback> get mistakes =>
      wordFeedbacks.where((w) => w.hasIssue).toList();
}
