import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../mushaf/data/repositories/memorization_history_service.dart';
import '../../mushaf/providers/mushaf_providers.dart';
import '../data/quiz_history_service.dart';

/// Soal matematika singkat untuk memastikan yang membuka adalah Orang Tua / Wali.
@immutable
class MathGateChallenge {
  const MathGateChallenge({
    required this.prompt,
    required this.expectedAnswer,
  });

  final String prompt;
  final int expectedAnswer;

  factory MathGateChallenge.generate([math.Random? rng]) {
    final random = rng ?? math.Random();
    if (random.nextBool()) {
      final a = 6 + random.nextInt(7); // 6..12
      final b = 4 + random.nextInt(6); // 4..9
      return MathGateChallenge(
        prompt: '$a × $b = ?',
        expectedAnswer: a * b,
      );
    } else {
      final a = 18 + random.nextInt(25); // 18..42
      final b = 13 + random.nextInt(19); // 13..31
      return MathGateChallenge(
        prompt: '$a + $b = ?',
        expectedAnswer: a + b,
      );
    }
  }
}

@immutable
class ParentModeState {
  const ParentModeState({
    required this.savedPin,
    required this.mathChallenge,
    required this.memorizedRecords,
    required this.quizHistory,
    required this.isLoaded,
  });

  final String? savedPin;
  final MathGateChallenge mathChallenge;
  final List<MemorizationRecord> memorizedRecords;
  final List<QuizHistoryEntry> quizHistory;
  final bool isLoaded;

  bool get hasCustomPin => savedPin != null && savedPin!.length == 4;

  factory ParentModeState.initial() {
    return ParentModeState(
      savedPin: null,
      mathChallenge: MathGateChallenge.generate(),
      memorizedRecords: const [],
      quizHistory: const [],
      isLoaded: false,
    );
  }

  ParentModeState copyWith({
    String? savedPin,
    bool clearPin = false,
    MathGateChallenge? mathChallenge,
    List<MemorizationRecord>? memorizedRecords,
    List<QuizHistoryEntry>? quizHistory,
    bool? isLoaded,
  }) {
    return ParentModeState(
      savedPin: clearPin ? null : (savedPin ?? this.savedPin),
      mathChallenge: mathChallenge ?? this.mathChallenge,
      memorizedRecords: memorizedRecords ?? this.memorizedRecords,
      quizHistory: quizHistory ?? this.quizHistory,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }
}

final parentModeProvider =
    NotifierProvider<ParentModeNotifier, ParentModeState>(
      ParentModeNotifier.new,
    );

class ParentModeNotifier extends Notifier<ParentModeState> {
  static const String pinStorageKey = 'hafidz_ceria_parent_pin_v6a';

  @override
  ParentModeState build() {
    Future.microtask(() {
      if (!ref.mounted) return;
      unawaited(reloadParentData());
    });
    return ParentModeState.initial();
  }

  Future<void> reloadParentData() async {
    String? pin;
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawPin = prefs.getString(pinStorageKey);
      if (rawPin != null && rawPin.length == 4) {
        pin = rawPin;
      }
    } catch (_) {}

    final memMap = await ref
        .read(memorizationHistoryServiceProvider)
        .loadRecordsMap();
    final sortedMem = memMap.values.toList()
      ..sort((a, b) => b.memorizedDateIso.compareTo(a.memorizedDateIso));

    final quizzes = await ref.read(quizHistoryServiceProvider).loadEntries();

    if (!ref.mounted) return;
    state = state.copyWith(
      savedPin: pin,
      clearPin: pin == null,
      memorizedRecords: sortedMem,
      quizHistory: quizzes,
      isLoaded: true,
    );
  }

  void regenerateMathChallenge([math.Random? rng]) {
    state = state.copyWith(mathChallenge: MathGateChallenge.generate(rng));
  }

  bool verifyMathAnswer(String input) {
    final parsed = int.tryParse(input.trim());
    return parsed != null && parsed == state.mathChallenge.expectedAnswer;
  }

  bool verifyPin(String input) {
    return state.hasCustomPin && input.trim() == state.savedPin;
  }

  Future<bool> setCustomPin(String pin) async {
    final clean = pin.trim();
    if (clean.length != 4 || int.tryParse(clean) == null) {
      return false;
    }
    state = state.copyWith(savedPin: clean);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(pinStorageKey, clean);
    } catch (_) {}
    return true;
  }

  Future<void> removeCustomPin() async {
    state = state.copyWith(clearPin: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(pinStorageKey);
    } catch (_) {}
  }
}
