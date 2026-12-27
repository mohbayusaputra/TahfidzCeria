import 'package:flutter/foundation.dart';
import '../../../../core/constants/app_strings.dart';

/// Data profil ringan anak tanpa login (PRD Bab 3.8).
@immutable
class ChildProfile {
  const ChildProfile({
    required this.nickname,
    required this.lastSurahName,
    required this.lastMushafPage,
  });

  final String nickname;
  final String lastSurahName;
  final int lastMushafPage;

  factory ChildProfile.initial() {
    return const ChildProfile(
      nickname: AppStrings.defaultChildName,
      lastSurahName: 'An-Naba\'',
      lastMushafPage: 582,
    );
  }

  ChildProfile copyWith({
    String? nickname,
    String? lastSurahName,
    int? lastMushafPage,
  }) {
    return ChildProfile(
      nickname: nickname ?? this.nickname,
      lastSurahName: lastSurahName ?? this.lastSurahName,
      lastMushafPage: lastMushafPage ?? this.lastMushafPage,
    );
  }
}
