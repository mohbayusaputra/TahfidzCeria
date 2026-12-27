import 'package:flutter/material.dart';
import '../../gamification/domain/reward_catalog.dart';

/// 7 kategori layer Mix & Match Avatar Studio (termasuk Bingkai Profil).
enum AvatarCategory {
  skin,
  base,
  headwear,
  outfit,
  accessory,
  background,
  border,
}

enum AvatarGender { boy, girl }

extension AvatarCategoryLabel on AvatarCategory {
  String get label => switch (this) {
    AvatarCategory.skin => 'Kulit',
    AvatarCategory.base => 'Gaya',
    AvatarCategory.headwear => 'Penutup Kepala',
    AvatarCategory.outfit => 'Baju',
    AvatarCategory.accessory => 'Aksesori',
    AvatarCategory.background => 'Latar',
    AvatarCategory.border => 'Bingkai Profil',
  };

  IconData get icon => switch (this) {
    AvatarCategory.skin => Icons.palette_rounded,
    AvatarCategory.base => Icons.face_rounded,
    AvatarCategory.headwear => Icons.checkroom_rounded,
    AvatarCategory.outfit => Icons.dry_cleaning_rounded,
    AvatarCategory.accessory => Icons.auto_awesome_rounded,
    AvatarCategory.background => Icons.wallpaper_rounded,
    AvatarCategory.border => Icons.workspace_premium_rounded,
  };
}

/// Satu item katalog avatar vector. [colors] dipakai painter (urutan tergantung kategori).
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
    this.borderId,
  });

  factory AvatarConfig.initial() => const AvatarConfig(
    skinId: 'skin_2',
    gender: AvatarGender.boy,
    expressionId: 'expr_cheerful',
    headwearId: 'peci_blue',
    outfitId: 'outfit_casual',
    accessoryId: 'acc_none',
    backgroundId: 'bg_morning',
    borderId: null,
  );

  final String skinId;
  final AvatarGender gender;
  final String expressionId;
  final String headwearId;
  final String outfitId;
  final String accessoryId;
  final String backgroundId;

  /// ID Bingkai Profil aktif (`border_<badgeId>`), atau `null` bila cincin standar.
  final String? borderId;

  AvatarConfig copyWith({
    String? skinId,
    AvatarGender? gender,
    String? expressionId,
    String? headwearId,
    String? outfitId,
    String? accessoryId,
    String? backgroundId,
    String? borderId,
    bool clearBorderId = false,
  }) {
    return AvatarConfig(
      skinId: skinId ?? this.skinId,
      gender: gender ?? this.gender,
      expressionId: expressionId ?? this.expressionId,
      headwearId: headwearId ?? this.headwearId,
      outfitId: outfitId ?? this.outfitId,
      accessoryId: accessoryId ?? this.accessoryId,
      backgroundId: backgroundId ?? this.backgroundId,
      borderId: clearBorderId ? null : (borderId ?? this.borderId),
    );
  }

  String idFor(AvatarCategory c) => switch (c) {
    AvatarCategory.skin => skinId,
    AvatarCategory.base => expressionId,
    AvatarCategory.headwear => headwearId,
    AvatarCategory.outfit => outfitId,
    AvatarCategory.accessory => accessoryId,
    AvatarCategory.background => backgroundId,
    AvatarCategory.border => borderId ?? '',
  };

  Map<String, dynamic> toJson() => {
    'skinId': skinId,
    'gender': gender.name,
    'expressionId': expressionId,
    'headwearId': headwearId,
    'outfitId': outfitId,
    'accessoryId': accessoryId,
    'backgroundId': backgroundId,
    if (borderId != null) 'borderId': borderId,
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
    if (hw?.gender != null && hw?.gender != gender) {
      headwear = AvatarCatalog.starterHeadwear(gender);
    }
    final rawBorder = json['borderId'];
    final validBorder =
        rawBorder is String && RewardCatalog.borderById(rawBorder) != null
        ? rawBorder
        : null;

    return AvatarConfig(
      skinId: pick('skinId', d.skinId),
      gender: gender,
      expressionId: pick('expressionId', d.expressionId),
      headwearId: headwear,
      outfitId: pick('outfitId', d.outfitId),
      accessoryId: pick('accessoryId', d.accessoryId),
      backgroundId: pick('backgroundId', d.backgroundId),
      borderId: validBorder,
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
      other.backgroundId == backgroundId &&
      other.borderId == borderId;

  @override
  int get hashCode => Object.hash(
    skinId,
    gender,
    expressionId,
    headwearId,
    outfitId,
    accessoryId,
    backgroundId,
    borderId,
  );
}

/// Katalog vector lengkap Avatar Studio (67 Item Kustomisasi Tanpa PNG Berat).
abstract final class AvatarCatalog {
  static const _boy = AvatarGender.boy;
  static const _girl = AvatarGender.girl;
  static const Color _gold = Color(0xFFFFC83D);

  // ==================== 1. WARNA KULIT (8 Pilihan Natural) ====================
  // Urutan warna: [dasar, bayangan, pipi merona]
  static const List<AvatarItem> skins = [
    AvatarItem(
      id: 'skin_0',
      category: AvatarCategory.skin,
      name: 'Putih Gading',
      price: 0,
      colors: [Color(0xFFFFEDE1), Color(0xFFF3CEBA), Color(0xFFFFA5B0)],
    ),
    AvatarItem(
      id: 'skin_1',
      category: AvatarCategory.skin,
      name: 'Cerah Merona',
      price: 0,
      colors: [Color(0xFFFFDFCA), Color(0xFFF0BC9E), Color(0xFFFF9CA6)],
    ),
    AvatarItem(
      id: 'skin_2',
      category: AvatarCategory.skin,
      name: 'Kuning Langsat',
      price: 0,
      colors: [Color(0xFFF9D5A6), Color(0xFFE5B17A), Color(0xFFFF968C)],
    ),
    AvatarItem(
      id: 'skin_3',
      category: AvatarCategory.skin,
      name: 'Krem Madu',
      price: 0,
      colors: [Color(0xFFEDC28E), Color(0xFFD69E63), Color(0xFFF48980)],
    ),
    AvatarItem(
      id: 'skin_4',
      category: AvatarCategory.skin,
      name: 'Sawo Matang',
      price: 0,
      colors: [Color(0xFFDDA36B), Color(0xFFBE824D), Color(0xFFEE7B72)],
    ),
    AvatarItem(
      id: 'skin_5',
      category: AvatarCategory.skin,
      name: 'Cokelat Karamel',
      price: 0,
      colors: [Color(0xFFC68853), Color(0xFFA56938), Color(0xFFE26F68)],
    ),
    AvatarItem(
      id: 'skin_6',
      category: AvatarCategory.skin,
      name: 'Cokelat Hangat',
      price: 0,
      colors: [Color(0xFFA86D40), Color(0xFF88522B), Color(0xFFD6605B)],
    ),
    AvatarItem(
      id: 'skin_7',
      category: AvatarCategory.skin,
      name: 'Eboni Hangat',
      price: 0,
      colors: [Color(0xFF825233), Color(0xFF653C22), Color(0xFFC45558)],
    ),
  ];

  // ==================== 2. EKSPRESI / GAYA WAJAH (5 Pilihan) ====================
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
    AvatarItem(
      id: 'expr_calm',
      category: AvatarCategory.base,
      name: 'Tartil Tenang',
      price: 15,
    ),
    AvatarItem(
      id: 'expr_starry',
      category: AvatarCategory.base,
      name: 'Mata Berbinar',
      price: 25,
    ),
  ];

  // ==================== 3. PENUTUP KEPALA (18 Gaya: 10 Putra + 8 Putri) ====================
  // Urutan warna: [utama, bayangan, aksen]
  static const List<AvatarItem> headwear = [
    // --- Putra ---
    AvatarItem(
      id: 'peci_blue',
      category: AvatarCategory.headwear,
      name: 'Peci Biru Ceria',
      price: 0,
      gender: _boy,
      colors: [Color(0xFF4B86E0), Color(0xFF3568B8), _gold],
    ),
    AvatarItem(
      id: 'peci_white',
      category: AvatarCategory.headwear,
      name: 'Peci Putih Bersih',
      price: 0,
      gender: _boy,
      colors: [Color(0xFFFFFCF5), Color(0xFFE5DEC9), Color(0xFFCBD5E1)],
    ),
    AvatarItem(
      id: 'peci_black',
      category: AvatarCategory.headwear,
      name: 'Songkok Hitam Nasional',
      price: 15,
      gender: _boy,
      colors: [Color(0xFF2B2D42), Color(0xFF1A1B28), _gold],
    ),
    AvatarItem(
      id: 'peci_green',
      category: AvatarCategory.headwear,
      name: 'Peci Hijau Zamrud',
      price: 20,
      gender: _boy,
      colors: [Color(0xFF2A9D8F), Color(0xFF1E776C), _gold],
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
      id: 'peci_kufi_knit',
      category: AvatarCategory.headwear,
      name: 'Kufi Rajut Santri',
      price: 30,
      gender: _boy,
      colors: [Color(0xFFF5F0E1), Color(0xFFD6CCB2), Color(0xFF8D7B68)],
    ),
    AvatarItem(
      id: 'peci_batik',
      category: AvatarCategory.headwear,
      name: 'Songkok Batik Emas',
      price: 40,
      gender: _boy,
      colors: [Color(0xFF3D2C2E), Color(0xFF261A1C), Color(0xFFE6AF2E)],
    ),
    AvatarItem(
      id: 'peci_blangkon',
      category: AvatarCategory.headwear,
      name: 'Kopiah Batik Daerah',
      price: 45,
      gender: _boy,
      colors: [Color(0xFF6B4226), Color(0xFF4A2C18), Color(0xFFF4C95D)],
    ),
    AvatarItem(
      id: 'peci_white_gold',
      category: AvatarCategory.headwear,
      name: 'Peci Putih Bordir Emas',
      price: 55,
      gender: _boy,
      colors: [Color(0xFFFFFBF1), Color(0xFFE9DFC6), _gold],
    ),
    AvatarItem(
      id: 'peci_sorban',
      category: AvatarCategory.headwear,
      name: 'Sorban Cilik Imamah',
      price: 70,
      gender: _boy,
      colors: [Color(0xFFFFFDF8), Color(0xFFE3DEC8), Color(0xFF1F8A6B)],
    ),
    AvatarItem(
      id: 'peci_hafidz_crown',
      category: AvatarCategory.headwear,
      name: 'Mahkota Hafidz',
      price: 120,
      gender: _boy,
      colors: [Color(0xFF20805F), Color(0xFF155F46), _gold],
    ),

    // --- Putri ---
    AvatarItem(
      id: 'hijab_pink',
      category: AvatarCategory.headwear,
      name: 'Hijab Segi Empat Pink',
      price: 0,
      gender: _girl,
      colors: [Color(0xFFFFB8CF), Color(0xFFF58FB3), _gold],
    ),
    AvatarItem(
      id: 'hijab_sky',
      category: AvatarCategory.headwear,
      name: 'Bergo Ceria Biru Langit',
      price: 0,
      gender: _girl,
      colors: [Color(0xFF90DBF4), Color(0xFF56B9DF), Color(0xFFFFFFFF)],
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
      id: 'hijab_peach',
      category: AvatarCategory.headwear,
      name: 'Bergo Ceria Peach',
      price: 25,
      gender: _girl,
      colors: [Color(0xFFFFC8A2), Color(0xFFF79F70), Color(0xFFFFF3E6)],
    ),
    AvatarItem(
      id: 'hijab_lavender',
      category: AvatarCategory.headwear,
      name: 'Pashmina Pastel Lavender',
      price: 35,
      gender: _girl,
      colors: [Color(0xFFC6AAF3), Color(0xFFA384DC), _gold],
    ),
    AvatarItem(
      id: 'hijab_sage',
      category: AvatarCategory.headwear,
      name: 'Pashmina Pastel Sage',
      price: 40,
      gender: _girl,
      colors: [Color(0xFFA7C9A7), Color(0xFF7FA882), Color(0xFFFFF8E7)],
    ),
    AvatarItem(
      id: 'hijab_white_gold',
      category: AvatarCategory.headwear,
      name: 'Hijab Putih Pita Emas',
      price: 55,
      gender: _girl,
      colors: [Color(0xFFFFFFFF), Color(0xFFE5E2F0), _gold],
    ),
    AvatarItem(
      id: 'hijab_maroon_velvet',
      category: AvatarCategory.headwear,
      name: 'Hijab Syar\'i Marun Emas',
      price: 70,
      gender: _girl,
      colors: [Color(0xFF9E2A47), Color(0xFF751B32), _gold],
    ),
    AvatarItem(
      id: 'hijab_tiara',
      category: AvatarCategory.headwear,
      name: 'Mahkota Tiara Hafidzah',
      price: 120,
      gender: _girl,
      colors: [Color(0xFFFFE6F1), Color(0xFFF7BFD8), _gold],
    ),
  ];

  // ==================== 4. BAJU / BUSANA (13 Gaya) ====================
  // Urutan warna: [utama, bayangan, aksen]
  static const List<AvatarItem> outfits = [
    AvatarItem(
      id: 'outfit_casual',
      category: AvatarCategory.outfit,
      name: 'Koko / Gamis Toska',
      price: 0,
      colors: [Color(0xFF6FCFC4), Color(0xFF4CAFA3), Color(0xFFFFFFFF)],
    ),
    AvatarItem(
      id: 'outfit_jubah_white',
      category: AvatarCategory.outfit,
      name: 'Jubah Putih Bersih',
      price: 0,
      colors: [Color(0xFFFFFDF9), Color(0xFFE5E0D5), Color(0xFFD4AF37)],
    ),
    AvatarItem(
      id: 'outfit_bright',
      category: AvatarCategory.outfit,
      name: 'Koko / Gamis Jeruk Ceria',
      price: 20,
      colors: [Color(0xFFFFA94D), Color(0xFFE8892A), Color(0xFFFFFFFF)],
    ),
    AvatarItem(
      id: 'outfit_pastel_rose',
      category: AvatarCategory.outfit,
      name: 'Gamis / Koko Pastel Rose',
      price: 25,
      colors: [Color(0xFFF9A8D4), Color(0xFFEC75B5), Color(0xFFFFF5F9)],
    ),
    AvatarItem(
      id: 'outfit_koko_modern',
      category: AvatarCategory.outfit,
      name: 'Koko Modern Dua Warna',
      price: 35,
      colors: [Color(0xFF2B6CB0), Color(0xFF1E4E8C), Color(0xFFBEE3F8)],
    ),
    AvatarItem(
      id: 'outfit_kurta',
      category: AvatarCategory.outfit,
      name: 'Kurta Anak Biru Langit',
      price: 40,
      colors: [Color(0xFF63B3ED), Color(0xFF3182CE), Color(0xFFFFFAF0)],
    ),
    AvatarItem(
      id: 'outfit_kurung_melayu',
      category: AvatarCategory.outfit,
      name: 'Baju Kurung Melayu Songket',
      price: 45,
      colors: [Color(0xFF1F9D8B), Color(0xFF147567), _gold],
    ),
    AvatarItem(
      id: 'outfit_sarung_set',
      category: AvatarCategory.outfit,
      name: 'Setelan Koko & Sarung Tenun',
      price: 50,
      colors: [Color(0xFFF8FAFC), Color(0xFFCBD5E1), Color(0xFFB91C1C)],
    ),
    AvatarItem(
      id: 'outfit_rompi_santri',
      category: AvatarCategory.outfit,
      name: 'Rompi Santri Klasik',
      price: 60,
      colors: [Color(0xFF6D4C3D), Color(0xFF4E3529), Color(0xFFFFFBEB)],
    ),
    AvatarItem(
      id: 'outfit_batik_ceria',
      category: AvatarCategory.outfit,
      name: 'Busana Batik Nusantara',
      price: 70,
      colors: [Color(0xFF5A3E28), Color(0xFF3E2918), Color(0xFFF6C453)],
    ),
    AvatarItem(
      id: 'outfit_ramadan',
      category: AvatarCategory.outfit,
      name: 'Jubah Malam Ramadan',
      price: 85,
      colors: [Color(0xFF34407A), Color(0xFF232C5C), _gold],
    ),
    AvatarItem(
      id: 'outfit_nabawi_emerald',
      category: AvatarCategory.outfit,
      name: 'Jubah Zamrud Nabawi',
      price: 105,
      colors: [Color(0xFF136F52), Color(0xFF0C4F3A), _gold],
    ),
    AvatarItem(
      id: 'outfit_champion',
      category: AvatarCategory.outfit,
      name: 'Jubah Juara + Selempang',
      price: 150,
      colors: [Color(0xFFFFFFFF), Color(0xFFEBE5D3), _gold],
    ),
  ];

  // ==================== 5. AKSESORI (11 Gaya) ====================
  static const List<AvatarItem> accessories = [
    AvatarItem(
      id: 'acc_none',
      category: AvatarCategory.accessory,
      name: 'Tanpa Aksesori',
      price: 0,
    ),
    AvatarItem(
      id: 'acc_star_pin',
      category: AvatarCategory.accessory,
      name: 'Pin Bintang Hafidz',
      price: 15,
      colors: [Color(0xFFFFC83D)],
    ),
    AvatarItem(
      id: 'acc_round_glasses',
      category: AvatarCategory.accessory,
      name: 'Kacamata Bulat',
      price: 25,
      colors: [Color(0xFF7A4B2A)],
    ),
    AvatarItem(
      id: 'acc_scarf',
      category: AvatarCategory.accessory,
      name: 'Syal Kecil Hangat',
      price: 30,
      colors: [Color(0xFFEF476F), Color(0xFFFFD166)],
    ),
    AvatarItem(
      id: 'acc_hijab_butterfly',
      category: AvatarCategory.accessory,
      name: 'Kupu-Kupu & Bunga Hias',
      price: 35,
      colors: [Color(0xFFFF85A1), Color(0xFFFFE066)],
    ),
    AvatarItem(
      id: 'acc_star_glasses',
      category: AvatarCategory.accessory,
      name: 'Kacamata Bintang',
      price: 45,
      colors: [Color(0xFFFFB703)],
    ),
    AvatarItem(
      id: 'acc_tasbih_glow',
      category: AvatarCategory.accessory,
      name: 'Tasbih Bercahaya',
      price: 55,
      colors: [Color(0xFF10B981), Color(0xFFFFE066)],
    ),
    AvatarItem(
      id: 'acc_mushaf',
      category: AvatarCategory.accessory,
      name: 'Peluk Mushaf Mini',
      price: 60,
      colors: [Color(0xFF1F8A6B)],
    ),
    AvatarItem(
      id: 'acc_crescent_medal',
      category: AvatarCategory.accessory,
      name: 'Medali Bulan Sabit',
      price: 75,
      colors: [Color(0xFFFFB703), Color(0xFF2563EB)],
    ),
    AvatarItem(
      id: 'acc_lantern',
      category: AvatarCategory.accessory,
      name: 'Lentera Ramadan',
      price: 90,
      colors: [Color(0xFFFFB703)],
    ),
    AvatarItem(
      id: 'acc_shoulder_dove',
      category: AvatarCategory.accessory,
      name: 'Merpati Kecil Damai',
      price: 110,
      colors: [Color(0xFFFFFFFF), Color(0xFF93C5FD)],
    ),
  ];

  // ==================== 6. LATAR BELAKANG (12 Gaya) ====================
  // Urutan warna: [atas, bawah, aksen]
  static const List<AvatarItem> backgrounds = [
    AvatarItem(
      id: 'bg_morning',
      category: AvatarCategory.background,
      name: 'Langit Pagi Cerah',
      price: 0,
      colors: [Color(0xFF9AD8FF), Color(0xFFE6F6FF), Color(0xFFFFFFFF)],
    ),
    AvatarItem(
      id: 'bg_mint',
      category: AvatarCategory.background,
      name: 'Taman Mint Segar',
      price: 0,
      colors: [Color(0xFF8FE8D0), Color(0xFFE5FBF2), Color(0xFF3FBF94)],
    ),
    AvatarItem(
      id: 'bg_rainbow',
      category: AvatarCategory.background,
      name: 'Pelangi Pagi Ceria',
      price: 20,
      colors: [Color(0xFFA8E6FF), Color(0xFFFFF6E5), Color(0xFFFF8FA3)],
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
      id: 'bg_library',
      category: AvatarCategory.background,
      name: 'Perpustakaan Islami',
      price: 40,
      colors: [Color(0xFFF6E7CB), Color(0xFFE2C799), Color(0xFF8D5B4C)],
    ),
    AvatarItem(
      id: 'bg_calligraphy',
      category: AvatarCategory.background,
      name: 'Kaligrafi & Arabesque',
      price: 45,
      colors: [Color(0xFFFFF8E7), Color(0xFFF3E2B8), Color(0xFFD4A338)],
    ),
    AvatarItem(
      id: 'bg_ramadan',
      category: AvatarCategory.background,
      name: 'Langit Bintang Ramadan',
      price: 50,
      colors: [Color(0xFF1F2A66), Color(0xFF5A4BA0), _gold],
    ),
    AvatarItem(
      id: 'bg_paradise_garden',
      category: AvatarCategory.background,
      name: 'Taman Surga Berbunga',
      price: 65,
      colors: [Color(0xFF56CFE1), Color(0xFFD8F3DC), Color(0xFFFF85A1)],
    ),
    AvatarItem(
      id: 'bg_nabawi',
      category: AvatarCategory.background,
      name: 'Masjid Nabawi Madinah',
      price: 85,
      colors: [Color(0xFF74C69D), Color(0xFFE9F5DB), Color(0xFF1B7F5C)],
    ),
    AvatarItem(
      id: 'bg_makkah',
      category: AvatarCategory.background,
      name: 'Ka\'bah & Mekkah',
      price: 100,
      colors: [Color(0xFF2B3A67), Color(0xFF667799), _gold],
    ),
    AvatarItem(
      id: 'bg_golden',
      category: AvatarCategory.background,
      name: 'Bulan Sabit Emas Juara',
      price: 120,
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
      AvatarCategory.border => const <AvatarItem>[],
    };
    if (gender == null) return list;
    return list
        .where((i) => i.gender == null || i.gender == gender)
        .toList(growable: false);
  }

  static String starterHeadwear(AvatarGender g) =>
      g == AvatarGender.boy ? 'peci_blue' : 'hijab_pink';

  /// Item yang otomatis dimiliki sejak awal (harga 0 bintang).
  static Set<String> get freeIds => {
    for (final i in all)
      if (i.isFree) i.id,
  };

  /// Mengambil spesifikasi Bingkai Profil yang sedang dipasang pada [config].
  static ProfileBorderSpec? activeBorderSpecFor(AvatarConfig config) =>
      RewardCatalog.borderById(config.borderId);

  /// Warna gradien bingkai profil aktif (mengutamakan Bingkai Pencapaian bila dipasang).
  static List<Color> activeBorderColorsFor(AvatarConfig config) {
    final spec = activeBorderSpecFor(config);
    if (spec != null) return spec.colors;

    final isRoyalGold =
        config.backgroundId == 'bg_golden' ||
        config.outfitId == 'outfit_champion' ||
        config.headwearId == 'peci_hafidz_crown' ||
        config.headwearId == 'hijab_tiara';
    if (isRoyalGold) {
      return const [Color(0xFFFFB703), Color(0xFFFFE066), Color(0xFFF59E0B)];
    }
    if (config.backgroundId == 'bg_ramadan' ||
        config.outfitId == 'outfit_ramadan') {
      return const [Color(0xFF34407A), Color(0xFFFFC83D)];
    }
    final bg = byId(config.backgroundId);
    if (bg != null && bg.colors.length >= 2 && !bg.isFree) {
      return [bg.colors[0], bg.colors[1]];
    }
    return const [Color(0xFF2EC4B6), Color(0xFFFFBF69)];
  }

  /// Label bingkai profil aktif.
  static String? activeBorderLabelFor(AvatarConfig config) {
    final spec = activeBorderSpecFor(config);
    if (spec != null) {
      return '${spec.name} (${spec.rarity.label})';
    }
    return null;
  }
}
