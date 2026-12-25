import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../gamification/providers/gamification_provider.dart';
import '../domain/avatar_catalog.dart';

@immutable
class AvatarState {
  const AvatarState({required this.config, required this.ownedIds});

  final AvatarConfig config;
  final Set<String> ownedIds;

  bool owns(AvatarItem item) => item.isFree || ownedIds.contains(item.id);
}

final avatarProvider = NotifierProvider<AvatarNotifier, AvatarState>(
  AvatarNotifier.new,
);

class AvatarNotifier extends Notifier<AvatarState> {
  static const String storageKey = 'tahfidz_ceria_avatar_v1';

  @override
  AvatarState build() {
    unawaited(_load());
    return AvatarState(
      config: AvatarConfig.initial(),
      ownedIds: AvatarCatalog.freeIds,
    );
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw == null || raw.isEmpty) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final owned = {
        ...AvatarCatalog.freeIds,
        ...((json['owned'] as List<dynamic>?)?.cast<String>() ??
            const <String>[]).where((id) => AvatarCatalog.byId(id) != null),
      };
      final cfg = AvatarConfig.fromJson(
        (json['config'] as Map<String, dynamic>?) ?? <String, dynamic>{},
      );
      if (!ref.mounted) return;
      state = AvatarState(config: cfg, ownedIds: owned);
    } catch (_) {}
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        storageKey,
        jsonEncode({
          'config': state.config.toJson(),
          'owned': state.ownedIds.toList(),
        }),
      );
    } catch (_) {}
  }

  void _setConfig(AvatarConfig c) {
    state = AvatarState(config: c, ownedIds: state.ownedIds);
    unawaited(_save());
  }

  /// Pakai item yang sudah dimiliki. `false` bila terkunci.
  bool equip(AvatarItem item) {
    if (!state.owns(item)) return false;
    final c = state.config;
    switch (item.category) {
      case AvatarCategory.skin:
        _setConfig(c.copyWith(skinId: item.id));
      case AvatarCategory.base:
        _setConfig(c.copyWith(expressionId: item.id));
      case AvatarCategory.headwear:
        if (item.gender != null && item.gender != c.gender) return false;
        _setConfig(c.copyWith(headwearId: item.id));
      case AvatarCategory.outfit:
        _setConfig(c.copyWith(outfitId: item.id));
      case AvatarCategory.accessory:
        _setConfig(c.copyWith(accessoryId: item.id));
      case AvatarCategory.background:
        _setConfig(c.copyWith(backgroundId: item.id));
    }
    return true;
  }

  /// Ganti dasar Anak Laki-laki / Perempuan (penutup kepala ikut menyesuaikan).
  void setGender(AvatarGender g) {
    final c = state.config;
    if (c.gender == g) return;
    final oldList = AvatarCatalog.itemsOf(
      AvatarCategory.headwear,
      gender: c.gender,
    );
    final newList = AvatarCatalog.itemsOf(AvatarCategory.headwear, gender: g);
    final idx = oldList.indexWhere((i) => i.id == c.headwearId);
    var next = idx >= 0 && idx < newList.length ? newList[idx] : newList.first;
    if (!state.owns(next)) next = newList.first;
    _setConfig(c.copyWith(gender: g, headwearId: next.id));
  }

  /// Beli item memakai Bintang dari saldo gamifikasi. Otomatis dipakai.
  bool buy(AvatarItem item) {
    if (state.owns(item)) return true;
    final ok = ref.read(gamificationProvider.notifier).spendStars(item.price);
    if (!ok) return false;
    state = AvatarState(
      config: state.config,
      ownedIds: {...state.ownedIds, item.id},
    );
    equip(item);
    unawaited(_save());
    return true;
  }
}
