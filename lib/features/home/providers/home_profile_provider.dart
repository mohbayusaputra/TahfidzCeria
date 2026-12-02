import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../gamification/domain/reward_catalog.dart';
import '../domain/child_profile.dart';

/// Pilihan avatar 3D ramah anak (tersinkron penuh dengan 8 avatar RewardCatalog).
class KidAvatarPreset {
  const KidAvatarPreset({
    required this.id,
    required this.label,
    required this.imageAsset,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });

  final String id;
  final String label;
  final String imageAsset;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
}

final List<KidAvatarPreset> kKidAvatarPresets = RewardCatalog.avatars
    .map(
      (a) => KidAvatarPreset(
        id: a.id,
        label: a.label,
        imageAsset: a.imageAsset,
        icon: a.icon,
        backgroundColor: a.backgroundColor,
        iconColor: a.iconColor,
      ),
    )
    .toList(growable: false);

final homeProfileProvider = NotifierProvider<HomeProfileNotifier, ChildProfile>(
  HomeProfileNotifier.new,
);

class HomeProfileNotifier extends Notifier<ChildProfile> {
  static const _keyNickname = 'child_profile_nickname';
  static const _keyAvatarIdx = 'child_profile_avatar_idx';

  @override
  ChildProfile build() {
    unawaited(_loadProfile());
    return ChildProfile.initial();
  }

  Future<void> _loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString(_keyNickname);
      final savedAvatar = prefs.getInt(_keyAvatarIdx);
      if (savedName != null || savedAvatar != null) {
        if (!ref.mounted) return;
        state = state.copyWith(
          nickname: savedName,
          avatarEmojiIndex: savedAvatar,
        );
      }
    } catch (_) {}
  }

  void updateProfile({String? nickname, int? avatarEmojiIndex}) {
    final trimmed = nickname?.trim();
    final updated = state.copyWith(
      nickname: (trimmed != null && trimmed.isNotEmpty)
          ? trimmed
          : state.nickname,
      avatarEmojiIndex: avatarEmojiIndex ?? state.avatarEmojiIndex,
    );
    state = updated;
    unawaited(_persistProfile(updated));
  }

  Future<void> _persistProfile(ChildProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyNickname, profile.nickname);
      await prefs.setInt(_keyAvatarIdx, profile.avatarEmojiIndex);
    } catch (_) {}
  }
}
