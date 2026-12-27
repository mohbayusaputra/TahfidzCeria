import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/child_profile.dart';

final homeProfileProvider = NotifierProvider<HomeProfileNotifier, ChildProfile>(
  HomeProfileNotifier.new,
);

class HomeProfileNotifier extends Notifier<ChildProfile> {
  static const _keyNickname = 'child_profile_nickname';

  @override
  ChildProfile build() {
    unawaited(_loadProfile());
    return ChildProfile.initial();
  }

  Future<void> _loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString(_keyNickname);
      if (savedName != null && savedName.trim().isNotEmpty) {
        if (!ref.mounted) return;
        state = state.copyWith(nickname: savedName.trim());
      }
    } catch (_) {}
  }

  void updateProfile({String? nickname}) {
    final trimmed = nickname?.trim();
    final updated = state.copyWith(
      nickname: (trimmed != null && trimmed.isNotEmpty)
          ? trimmed
          : state.nickname,
    );
    state = updated;
    unawaited(_persistProfile(updated));
  }

  Future<void> _persistProfile(ChildProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyNickname, profile.nickname);
    } catch (_) {}
  }
}
