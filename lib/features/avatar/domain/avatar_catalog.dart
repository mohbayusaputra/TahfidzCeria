import 'package:flutter/material.dart';

/// 6 kategori layer Mix & Match Avatar Muslim.
enum AvatarCategory { skin, base, headwear, outfit, accessory, background }

enum AvatarGender { boy, girl }

extension AvatarCategoryLabel on AvatarCategory {
  String get label => switch (this) {
    AvatarCategory.skin => 'Kulit',
    AvatarCategory.base => 'Gaya',
    AvatarCategory.headwear => 'Penutup Kepala',
    AvatarCategory.outfit => 'Baju',
    AvatarCategory.accessory => 'Aksesori',
    AvatarCategory.background => 'Latar',
  };

  IconData get icon => switch (this) {
    AvatarCategory.skin => Icons.palette_rounded,
    AvatarCategory.base => Icons.face_rounded,
    AvatarCategory.headwear => Icons.checkroom_rounded,
    AvatarCategory.outfit => Icons.dry_cleaning_rounded,
    AvatarCategory.accessory => Icons.auto_awesome_rounded,
    AvatarCategory.background => Icons.wallpaper_rounded,
  };
}

/// Satu item katalog avatar. [colors] dipakai painter (urutan tergantung kategori).
@immutable
class AvatarItem {
  const AvatarItem({
    required this.id,
    required this.category,
    required this.name,
    required this.price,
    this.colors = const <Color>[],
    this.gender,
  });

  final String id;
  final AvatarCategory category;
  final String name;
  final int price;
  final List<Color> colors;

  /// `null` = berlaku untuk semua; selain itu khusus laki-laki / perempuan.
  final AvatarGender? gender;

  bool get isFree => price <= 0;
}

/// Konfigurasi avatar terpilih (disimpan lokal sebagai JSON).
@immutable
class AvatarConfig {
  const AvatarConfig({
    required this.skinId,
    required this.gender,
    required this.expressionId,
    required this.headwearId,
    required this.outfitId,
    required this.accessoryId,
    required this.backgroundId,
  });

  factory AvatarConfig.initial() => const AvatarConfig(
    skinId: 'skin_1',
    gender: AvatarGender.boy,
    expressionId: 'expr_cheerful',
    headwearId: 'peci_blue',
    outfitId: 'outfit_casual',
    accessoryId: 'acc_none',
    backgroundId: 'bg_morning',
  );

  final String skinId;
  final AvatarGender gender;
  final String expressionId;
  final String headwearId;
  final String outfitId;
  final String accessoryId;
  final String backgroundId;

  AvatarConfig copyWith({
    String? skinId,
    AvatarGender? gender,
    String? expressionId,
    String? headwearId,
    String? outfitId,
    String? accessoryId,
    String? backgroundId,
  }) {
    return AvatarConfig(
      skinId: skinId ?? this.skinId,
      gender: gender ?? this.gender,
      expressionId: expressionId ?? this.expressionId,
      headwearId: headwearId ?? this.headwearId,
      outfitId: outfitId ?? this.outfitId,
      accessoryId: accessoryId ?? this.accessoryId,
      backgroundId: backgroundId ?? this.backgroundId,
    );
  }

  String idFor(AvatarCategory c) => switch (c) {
    AvatarCategory.skin => skinId,
    AvatarCategory.base => expressionId,
    AvatarCategory.headwear => headwearId,
    AvatarCategory.outfit => outfitId,
    AvatarCategory.accessory => accessoryId,
    AvatarCategory.background => backgroundId,
  };

  Map<String, dynamic> toJson() => {
    'skinId': skinId,
    'gender': gender.name,
    'expressionId': expressionId,
    'headwearId': headwearId,
    'outfitId': outfitId,
    'accessoryId': accessoryId,
    'backgroundId': backgroundId,
  };

  factory AvatarConfig.fromJson(Map<String, dynamic> json) {
    final d = AvatarConfig.initial();
    final gender = json['gender'] == 'girl'
        ? AvatarGender.girl
        : AvatarGender.boy;
    String pick(String key, String fallback) {
      final v = json[key];
      return v is String && AvatarCatalog.byId(v) != null ? v : fallback;
    }

    var headwear = pick('headwearId', AvatarCatalog.starterHeadwear(gender));
    final hw = AvatarCatalog.byId(headwear);
    if (hw?.gender != gender) {
      headwear = AvatarCatalog.starterHeadwear(gender);
    }
    return AvatarConfig(
      skinId: pick('skinId', d.skinId),
      gender: gender,
      expressionId: pick('expressionId', d.expressionId),
      headwearId: headwear,
      outfitId: pick('outfitId', d.outfitId),
      accessoryId: pick('accessoryId', d.accessoryId),
      backgroundId: pick('backgroundId', d.backgroundId),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AvatarConfig &&
      other.skinId == skinId &&
      other.gender == gender &&
      other.expressionId == expressionId &&
      other.headwearId == headwearId &&
      other.outfitId == outfitId &&
      other.accessoryId == accessoryId &&
      other.backgroundId == backgroundId;

  @override
  int get hashCode => Object.hash(
    skinId,
    gender,
    expressionId,
    headwearId,
    outfitId,
    accessoryId,
    backgroundId,
  );
}

/// Katalog statis seluruh item avatar.
abstract final class AvatarCatalog {
  static const _boy = AvatarGender.boy;
  static const _girl = AvatarGender.girl;

  // Skin: [dasar, bayangan, pipi merona]
  static const List<AvatarItem> skins = [
    AvatarItem(
      id: 'skin_0',
      category: AvatarCategory.skin,
      name: 'Cerah',
      price: 0,
      colors: [Color(0xFFFFE3D2), Color(0xFFF3C3A8), Color(0xFFFF9FAA)],
    ),
    AvatarItem(
      id: 'skin_1',
      category: AvatarCategory.skin,
      name: 'Kuning Langsat',
      price: 0,
      colors: [Color(0xFFF9D5A6), Color(0xFFE8B37D), Color(0xFFFF9A8F)],
    ),
    AvatarItem(
      id: 'skin_2',
      category: AvatarCategory.skin,
      name: 'Sawo Matang',
      price: 0,
      colors: [Color(0xFFDDA36B), Color(0xFFBE824D), Color(0xFFEE7B72)],
    ),
    AvatarItem(
      id: 'skin_3',
      category: AvatarCategory.skin,
      name: 'Cokelat Hangat',
      price: 0,
      colors: [Color(0xFFBC7D4E), Color(0xFF9A5E36), Color(0xFFDD655F)],
    ),
    AvatarItem(
      id: 'skin_4',
      category: AvatarCategory.skin,
      name: 'Gelap Hangat',
      price: 0,
      colors: [Color(0xFF8D5C3D), Color(0xFF70452C), Color(0xFFCB585B)],
    ),
  ];

  static const List<AvatarItem> expressions = [
    AvatarItem(
      id: 'expr_cheerful',
      category: AvatarCategory.base,
      name: 'Ceria',
      price: 0,
    ),
    AvatarItem(
      id: 'expr_sweet',
      category: AvatarCategory.base,
      name: 'Senyum Manis',
      price: 0,
    ),
    AvatarItem(
      id: 'expr_excited',
      category: AvatarCategory.base,
      name: 'Semangat',
      price: 0,
    ),
  ];

  // Headwear: [utama, bayangan, aksen]
  static const Color _gold = Color(0xFFFFC83D);
  static const List<AvatarItem> headwear = [
    AvatarItem(
      id: 'peci_blue',
      category: AvatarCategory.headwear,
      name: 'Peci Biru',
      price: 0,
      gender: _boy,
      colors: [Color(0xFF4B86E0), Color(0xFF3568B8), _gold],
    ),
    AvatarItem(
      id: 'peci_green',
      category: AvatarCategory.headwear,
      name: 'Peci Hijau',
      price: 20,
      gender: _boy,
      colors: [Color(0xFF3FB67C), Color(0xFF2B9162), _gold],
    ),
    AvatarItem(
      id: 'peci_maroon',
      category: AvatarCategory.headwear,
      name: 'Peci Marun',
      price: 25,
      gender: _boy,
      colors: [Color(0xFFA3344F), Color(0xFF7C233A), _gold],
    ),
    AvatarItem(
      id: 'peci_white_gold',
      category: AvatarCategory.headwear,
      name: 'Peci Putih Bordir Emas',
      price: 50,
      gender: _boy,
      colors: [Color(0xFFFFFBF1), Color(0xFFE9DFC6), _gold],
    ),
    AvatarItem(
      id: 'peci_hafidz_crown',
      category: AvatarCategory.headwear,
      name: 'Peci Mahkota Hafidz',
      price: 120,
      gender: _boy,
      colors: [Color(0xFF20805F), Color(0xFF155F46), _gold],
    ),
    AvatarItem(
      id: 'hijab_pink',
      category: AvatarCategory.headwear,
      name: 'Hijab Pink Pastel',
      price: 0,
      gender: _girl,
      colors: [Color(0xFFFFB8CF), Color(0xFFF58FB3), _gold],
    ),
    AvatarItem(
      id: 'hijab_mint',
      category: AvatarCategory.headwear,
      name: 'Hijab Mint Pin Bulan',
      price: 20,
      gender: _girl,
      colors: [Color(0xFF93E5CB), Color(0xFF63C9A8), _gold],
    ),
    AvatarItem(
      id: 'hijab_lavender',
      category: AvatarCategory.headwear,
      name: 'Hijab Ungu Lavender',
      price: 25,
      gender: _girl,
      colors: [Color(0xFFC6AAF3), Color(0xFFA384DC), _gold],
    ),
    AvatarItem(
      id: 'hijab_white_gold',
      category: AvatarCategory.headwear,
      name: 'Hijab Putih Pita Emas',
      price: 50,
      gender: _girl,
      colors: [Color(0xFFFFFFFF), Color(0xFFE5E2F0), _gold],
    ),
    AvatarItem(
      id: 'hijab_tiara',
      category: AvatarCategory.headwear,
      name: 'Hijab Tiara Hafidzah',
      price: 120,
      gender: _girl,
      colors: [Color(0xFFFFE6F1), Color(0xFFF7BFD8), _gold],
    ),
  ];

  // Outfit: [utama, bayangan, aksen]
  static const List<AvatarItem> outfits = [
    AvatarItem(
      id: 'outfit_casual',
      category: AvatarCategory.outfit,
      name: 'Koko/Gamis Kasual',
      price: 0,
      colors: [Color(0xFF6FCFC4), Color(0xFF4CAFA3), Color(0xFFFFFFFF)],
    ),
    AvatarItem(
      id: 'outfit_bright',
      category: AvatarCategory.outfit,
      name: 'Koko/Gamis Warna Cerah',
      price: 30,
      colors: [Color(0xFFFFA94D), Color(0xFFE8892A), Color(0xFFFFFFFF)],
    ),
    AvatarItem(
      id: 'outfit_ramadan',
      category: AvatarCategory.outfit,
      name: 'Edisi Malam Ramadan Berbintang',
      price: 80,
      colors: [Color(0xFF34407A), Color(0xFF232C5C), _gold],
    ),
    AvatarItem(
      id: 'outfit_champion',
      category: AvatarCategory.outfit,
      name: 'Edisi Juara Putih-Emas + Selempang',
      price: 150,
      colors: [Color(0xFFFFFFFF), Color(0xFFEBE5D3), _gold],
    ),
  ];

  static const List<AvatarItem> accessories = [
    AvatarItem(
      id: 'acc_none',
      category: AvatarCategory.accessory,
      name: 'Tanpa Aksesori',
      price: 0,
    ),
    AvatarItem(
      id: 'acc_round_glasses',
      category: AvatarCategory.accessory,
      name: 'Kacamata Bulat',
      price: 30,
      colors: [Color(0xFF7A4B2A)],
    ),
    AvatarItem(
      id: 'acc_star_glasses',
      category: AvatarCategory.accessory,
      name: 'Kacamata Bintang',
      price: 45,
      colors: [Color(0xFFFFB703)],
    ),
    AvatarItem(
      id: 'acc_mushaf',
      category: AvatarCategory.accessory,
      name: 'Peluk Mushaf Mini',
      price: 60,
      colors: [Color(0xFF1F8A6B)],
    ),
    AvatarItem(
      id: 'acc_lantern',
      category: AvatarCategory.accessory,
      name: 'Lentera Ramadan Bercahaya',
      price: 90,
      colors: [Color(0xFFFFB703)],
    ),
  ];

  // Background: [atas, bawah, aksen]
  static const List<AvatarItem> backgrounds = [
    AvatarItem(
      id: 'bg_morning',
      category: AvatarCategory.background,
      name: 'Langit Pagi',
      price: 0,
      colors: [Color(0xFF9AD8FF), Color(0xFFE6F6FF), Color(0xFFFFFFFF)],
    ),
    AvatarItem(
      id: 'bg_mint',
      category: AvatarCategory.background,
      name: 'Taman Mint',
      price: 15,
      colors: [Color(0xFF8FE8D0), Color(0xFFE5FBF2), Color(0xFF3FBF94)],
    ),
    AvatarItem(
      id: 'bg_sunset',
      category: AvatarCategory.background,
      name: 'Senja Pastel',
      price: 25,
      colors: [Color(0xFFFFA8B8), Color(0xFFFFE2B8), Color(0xFFFFFFFF)],
    ),
    AvatarItem(
      id: 'bg_ocean',
      category: AvatarCategory.background,
      name: 'Samudra Biru',
      price: 30,
      colors: [Color(0xFF4F9DE8), Color(0xFFB4E3F6), Color(0xFFFFFFFF)],
    ),
    AvatarItem(
      id: 'bg_ramadan',
      category: AvatarCategory.background,
      name: 'Malam Ramadan',
      price: 40,
      colors: [Color(0xFF1F2A66), Color(0xFF5A4BA0), _gold],
    ),
    AvatarItem(
      id: 'bg_golden',
      category: AvatarCategory.background,
      name: 'Cahaya Emas Juara',
      price: 75,
      colors: [Color(0xFFFFB703), Color(0xFFFFF0B8), Color(0xFFFFFFFF)],
    ),
  ];

  static final List<AvatarItem> all = [
    ...skins,
    ...expressions,
    ...headwear,
    ...outfits,
    ...accessories,
    ...backgrounds,
  ];

  static final Map<String, AvatarItem> _index = {
    for (final i in all) i.id: i,
  };

  static AvatarItem? byId(String id) => _index[id];

  static AvatarItem require(String id) => _index[id] ?? skins.first;

  static List<AvatarItem> itemsOf(
    AvatarCategory c, {
    AvatarGender? gender,
  }) {
    final list = switch (c) {
      AvatarCategory.skin => skins,
      AvatarCategory.base => expressions,
      AvatarCategory.headwear => headwear,
      AvatarCategory.outfit => outfits,
      AvatarCategory.accessory => accessories,
      AvatarCategory.background => backgrounds,
    };
    if (gender == null) return list;
    return list
        .where((i) => i.gender == null || i.gender == gender)
        .toList(growable: false);
  }

  static String starterHeadwear(AvatarGender g) =>
      g == AvatarGender.boy ? 'peci_blue' : 'hijab_pink';

  /// Item yang otomatis dimiliki sejak awal.
  static Set<String> get freeIds => {
    for (final i in all)
      if (i.isFree) i.id,
  };
}
