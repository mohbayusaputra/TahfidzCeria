import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// 6 Kategori resmi untuk sistem 50 Pencapaian TahfidzCeria.
enum AchievementCategory {
  hafalanMushaf(
    'Hafalan & Mushaf',
    Icons.menu_book_rounded,
    AppColors.primaryDark,
  ),
  streakKonsisten(
    'Streak Konsisten',
    Icons.local_fire_department_rounded,
    AppColors.streakFlame,
  ),
  miniGameCeria(
    'Mini-Game Ceria',
    Icons.sports_esports_rounded,
    AppColors.accentDark,
  ),
  doaHarian(
    'Doa Harian',
    Icons.volunteer_activism_rounded,
    Color(0xFF0D9488),
  ),
  studioLafal(
    'Studio Lafal',
    Icons.graphic_eq_rounded,
    AppColors.purplePlayful,
  ),
  kolektorMurottal(
    'Kolektor & Murottal',
    Icons.stars_rounded,
    Color(0xFFD97706),
  );

  const AchievementCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// 4 Tingkat kelangkaan Avatar Border (Bingkai Profil) hadiah pencapaian.
enum BorderRarity {
  common('Common', Color(0xFF0D9488), Color(0xFFE6FFFA)),
  rare('Rare', Color(0xFF2563EB), Color(0xFFEFF6FF)),
  epic('Epic', Color(0xFF9333EA), Color(0xFFF5F3FF)),
  legendary('Legendary', Color(0xFFD97706), Color(0xFFFFFBEB));

  const BorderRarity(this.label, this.badgeColor, this.softBg);

  final String label;
  final Color badgeColor;
  final Color softBg;

  /// Epic & Legendary memiliki efek shimmer dan pendar cahaya lembut.
  bool get hasShimmerGlow =>
      this == BorderRarity.epic || this == BorderRarity.legendary;
}

/// Gaya ornamen vector Islami / bintang yang digambar pada cincin bingkai.
enum BorderOrnamentStyle {
  islamicOctagram,
  crescentCrown,
  pearlBeads,
  floralGarden,
  diamondCrest,
  lanternStars,
  mihrabDoubleRing,
  sunburstRays,
  royalTiara,
  rosetteMedallion,
}

/// Spesifikasi visual satu Bingkai Profil (1-ke-1 untuk tiap pencapaian).
@immutable
class ProfileBorderSpec {
  const ProfileBorderSpec({
    required this.id,
    required this.name,
    required this.rarity,
    required this.ornament,
    required this.colors,
    required this.accentColor,
  });

  final String id;
  final String name;
  final BorderRarity rarity;
  final BorderOrnamentStyle ornament;
  final List<Color> colors;
  final Color accentColor;
}

/// Item katalog Pencapaian (Achievement) sekaligus pembuka 1 Bingkai Profil unik.
@immutable
class BadgeCatalogItem {
  const BadgeCatalogItem({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.border,
  });

  final String id;
  final AchievementCategory category;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final ProfileBorderSpec border;
}

abstract final class RewardCatalog {
  static const int maxStreakFreezeStock = 3;
  static const int streakFreezeCostStars = 30;

  /// Tepat 50 Pencapaian & 50 Bingkai Profil Unik:
  /// - Hafalan & Mushaf: 12
  /// - Streak Konsisten: 8
  /// - Mini-Game Ceria: 10
  /// - Doa Harian: 7
  /// - Studio Lafal: 7
  /// - Kolektor & Murottal: 6
  static const List<BadgeCatalogItem> badges = [
    // ==================== 1. HAFALAN & MUSHAF (12) ====================
    BadgeCatalogItem(
      id: 'hafal_ayat',
      category: AchievementCategory.hafalanMushaf,
      title: 'Sahabat Hafalan',
      subtitle: 'Tandai minimal 1 ayat Sudah Hafal di Mushaf',
      icon: Icons.menu_book_rounded,
      color: Color(0xFF0D9488),
      border: ProfileBorderSpec(
        id: 'border_hafal_ayat',
        name: 'Bingkai Embun Mushaf',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.mihrabDoubleRing,
        colors: [Color(0xFF2EC4B6), Color(0xFF80ED99)],
        accentColor: Color(0xFFE6FCF5),
      ),
    ),
    BadgeCatalogItem(
      id: 'hafal_5_ayat',
      category: AchievementCategory.hafalanMushaf,
      title: 'Tunas Tahfidz',
      subtitle: 'Hafalkan 5 ayat Al-Qur\'an di Mushaf',
      icon: Icons.spa_rounded,
      color: Color(0xFF10B981),
      border: ProfileBorderSpec(
        id: 'border_hafal_5_ayat',
        name: 'Bingkai Tunas Zamrud',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.floralGarden,
        colors: [Color(0xFF10B981), Color(0xFF6EE7B7)],
        accentColor: Color(0xFFD1FAE5),
      ),
    ),
    BadgeCatalogItem(
      id: 'hafal_10_ayat',
      category: AchievementCategory.hafalanMushaf,
      title: 'Pelita Sepuluh Ayat',
      subtitle: 'Hafalkan 10 ayat Al-Qur\'an',
      icon: Icons.light_mode_rounded,
      color: Color(0xFF14B8A6),
      border: ProfileBorderSpec(
        id: 'border_hafal_10_ayat',
        name: 'Bingkai Pelita Mint',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.pearlBeads,
        colors: [Color(0xFF0D9488), Color(0xFF5EEAD4)],
        accentColor: Color(0xFFFEF08A),
      ),
    ),
    BadgeCatalogItem(
      id: 'hafal_20_ayat',
      category: AchievementCategory.hafalanMushaf,
      title: 'Penjaga Kalam',
      subtitle: 'Hafalkan 20 ayat Al-Qur\'an',
      icon: Icons.auto_stories_rounded,
      color: Color(0xFF0284C7),
      border: ProfileBorderSpec(
        id: 'border_hafal_20_ayat',
        name: 'Bingkai Kalam Samudra',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.islamicOctagram,
        colors: [Color(0xFF0284C7), Color(0xFF38BDF8)],
        accentColor: Color(0xFFBAE6FD),
      ),
    ),
    BadgeCatalogItem(
      id: 'hafal_35_ayat',
      category: AchievementCategory.hafalanMushaf,
      title: 'Bintang Tilawah',
      subtitle: 'Hafalkan 35 ayat Al-Qur\'an',
      icon: Icons.auto_awesome_rounded,
      color: Color(0xFF2563EB),
      border: ProfileBorderSpec(
        id: 'border_hafal_35_ayat',
        name: 'Bingkai Tilawah Safir',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.diamondCrest,
        colors: [Color(0xFF1D4ED8), Color(0xFF60A5FA)],
        accentColor: Color(0xFFFDE68A),
      ),
    ),
    BadgeCatalogItem(
      id: 'hafal_50_ayat',
      category: AchievementCategory.hafalanMushaf,
      title: 'Permata Mushaf',
      subtitle: 'Hafalkan 50 ayat Al-Qur\'an',
      icon: Icons.diamond_rounded,
      color: Color(0xFF0891B2),
      border: ProfileBorderSpec(
        id: 'border_hafal_50_ayat',
        name: 'Bingkai Permata Pirus',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.rosetteMedallion,
        colors: [Color(0xFF0E7490), Color(0xFF22D3EE)],
        accentColor: Color(0xFFFFE066),
      ),
    ),
    BadgeCatalogItem(
      id: 'hafal_75_ayat',
      category: AchievementCategory.hafalanMushaf,
      title: 'Cahaya Juz Amma',
      subtitle: 'Hafalkan 75 ayat Al-Qur\'an',
      icon: Icons.wb_twilight_rounded,
      color: Color(0xFF7C3AED),
      border: ProfileBorderSpec(
        id: 'border_hafal_75_ayat',
        name: 'Bingkai Cahaya Amethyst',
        rarity: BorderRarity.epic,
        ornament: BorderOrnamentStyle.crescentCrown,
        colors: [Color(0xFF6D28D9), Color(0xFFA78BFA), Color(0xFF38BDF8)],
        accentColor: Color(0xFFFFD166),
      ),
    ),
    BadgeCatalogItem(
      id: 'hafal_100_ayat',
      category: AchievementCategory.hafalanMushaf,
      title: 'Penghafal 100 Ayat',
      subtitle: 'Hafalkan 100 ayat Al-Qur\'an',
      icon: Icons.military_tech_rounded,
      color: Color(0xFF9333EA),
      border: ProfileBorderSpec(
        id: 'border_hafal_100_ayat',
        name: 'Bingkai Seratus Bintang',
        rarity: BorderRarity.epic,
        ornament: BorderOrnamentStyle.islamicOctagram,
        colors: [Color(0xFF7E22CE), Color(0xFFD946EF), Color(0xFFFBBF24)],
        accentColor: Color(0xFFFFF3BF),
      ),
    ),
    BadgeCatalogItem(
      id: 'hafal_200_ayat',
      category: AchievementCategory.hafalanMushaf,
      title: 'Ksatria Tahfidz',
      subtitle: 'Hafalkan 200 ayat Al-Qur\'an',
      icon: Icons.shield_moon_rounded,
      color: Color(0xFFBE185D),
      border: ProfileBorderSpec(
        id: 'border_hafal_200_ayat',
        name: 'Bingkai Ksatria Rubi',
        rarity: BorderRarity.epic,
        ornament: BorderOrnamentStyle.sunburstRays,
        colors: [Color(0xFFBE123C), Color(0xFFFB7185), Color(0xFFFBBF24)],
        accentColor: Color(0xFFFFE066),
      ),
    ),
    BadgeCatalogItem(
      id: 'hafal_300_ayat',
      category: AchievementCategory.hafalanMushaf,
      title: 'Lentera Al-Qur\'an',
      subtitle: 'Hafalkan 300 ayat Al-Qur\'an',
      icon: Icons.flare_rounded,
      color: Color(0xFFD97706),
      border: ProfileBorderSpec(
        id: 'border_hafal_300_ayat',
        name: 'Bingkai Lentera Haramain',
        rarity: BorderRarity.legendary,
        ornament: BorderOrnamentStyle.lanternStars,
        colors: [Color(0xFFB45309), Color(0xFFF59E0B), Color(0xFFFEF08A)],
        accentColor: Color(0xFFFFFFFF),
      ),
    ),
    BadgeCatalogItem(
      id: 'hafal_564_ayat',
      category: AchievementCategory.hafalanMushaf,
      title: 'Mahkota Juz 30',
      subtitle: 'Hafalkan 564 ayat setara Juz 30 lengkap',
      icon: Icons.workspace_premium_rounded,
      color: Color(0xFFF59E0B),
      border: ProfileBorderSpec(
        id: 'border_hafal_564_ayat',
        name: 'Bingkai Mahkota Juz Amma',
        rarity: BorderRarity.legendary,
        ornament: BorderOrnamentStyle.royalTiara,
        colors: [Color(0xFF047857), Color(0xFFF59E0B), Color(0xFFFFF3BF)],
        accentColor: Color(0xFFFFD700),
      ),
    ),
    BadgeCatalogItem(
      id: 'ngaji_ustadz_5',
      category: AchievementCategory.hafalanMushaf,
      title: 'Murid Tartil Ustadz',
      subtitle: 'Selesaikan 5 evaluasi bacaan di Mode Ngaji',
      icon: Icons.mic_external_on_rounded,
      color: Color(0xFF1E40AF),
      border: ProfileBorderSpec(
        id: 'border_ngaji_ustadz_5',
        name: 'Bingkai Mihrab Tartil',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.mihrabDoubleRing,
        colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
        accentColor: Color(0xFF93C5FD),
      ),
    ),

    // ==================== 2. STREAK KONSISTEN (8) ====================
    BadgeCatalogItem(
      id: 'streak_1',
      category: AchievementCategory.streakKonsisten,
      title: 'Awal Istiqamah',
      subtitle: 'Nyalakan Api Semangat hari pertamamu',
      icon: Icons.bolt_rounded,
      color: Color(0xFFF97316),
      border: ProfileBorderSpec(
        id: 'border_streak_1',
        name: 'Bingkai Percik Semangat',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.pearlBeads,
        colors: [Color(0xFFFB923C), Color(0xFFFDE047)],
        accentColor: Color(0xFFFFFBEB),
      ),
    ),
    BadgeCatalogItem(
      id: 'streak_3',
      category: AchievementCategory.streakKonsisten,
      title: 'Api 3 Hari',
      subtitle: 'Jaga Api Semangat menyala 3 hari beruntun',
      icon: Icons.local_fire_department_rounded,
      color: AppColors.accent,
      border: ProfileBorderSpec(
        id: 'border_streak_3',
        name: 'Bingkai Api Mentari',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.diamondCrest,
        colors: [Color(0xFFF97316), Color(0xFFFBBF24)],
        accentColor: Color(0xFFFEF3C7),
      ),
    ),
    BadgeCatalogItem(
      id: 'streak_7',
      category: AchievementCategory.streakKonsisten,
      title: 'Pejuang 7 Hari',
      subtitle: 'Hebat! 7 hari berturut-turut bersama Al-Qur\'an',
      icon: Icons.whatshot_rounded,
      color: AppColors.streakFlame,
      border: ProfileBorderSpec(
        id: 'border_streak_7',
        name: 'Bingkai Sepekan Cahaya',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.sunburstRays,
        colors: [Color(0xFFEA580C), Color(0xFFFB7185)],
        accentColor: Color(0xFFFDE047),
      ),
    ),
    BadgeCatalogItem(
      id: 'streak_14',
      category: AchievementCategory.streakKonsisten,
      title: 'Sahabat 2 Pekan',
      subtitle: '14 hari berturut-turut konsisten belajar',
      icon: Icons.wb_sunny_rounded,
      color: Color(0xFF2563EB),
      border: ProfileBorderSpec(
        id: 'border_streak_14',
        name: 'Bingkai Dua Pekan Biru',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.crescentCrown,
        colors: [Color(0xFF2563EB), Color(0xFF38BDF8)],
        accentColor: Color(0xFFFACC15),
      ),
    ),
    BadgeCatalogItem(
      id: 'streak_21',
      category: AchievementCategory.streakKonsisten,
      title: 'Kebiasaan Mulia 21 Hari',
      subtitle: '21 hari beruntun menjaga murajaah harian',
      icon: Icons.auto_graph_rounded,
      color: Color(0xFF7C3AED),
      border: ProfileBorderSpec(
        id: 'border_streak_21',
        name: 'Bingkai Istiqamah Ungu',
        rarity: BorderRarity.epic,
        ornament: BorderOrnamentStyle.rosetteMedallion,
        colors: [Color(0xFF7C3AED), Color(0xFFEC4899), Color(0xFFFBBF24)],
        accentColor: Color(0xFFFFF3BF),
      ),
    ),
    BadgeCatalogItem(
      id: 'streak_30',
      category: AchievementCategory.streakKonsisten,
      title: 'Bintang Sebulan Penuh',
      subtitle: '30 hari berturut-turut mengaji tanpa putus',
      icon: Icons.nights_stay_rounded,
      color: Color(0xFF4F46E5),
      border: ProfileBorderSpec(
        id: 'border_streak_30',
        name: 'Bingkai Purnama Ramadan',
        rarity: BorderRarity.epic,
        ornament: BorderOrnamentStyle.crescentCrown,
        colors: [Color(0xFF312E81), Color(0xFF6366F1), Color(0xFFFACC15)],
        accentColor: Color(0xFFFFE066),
      ),
    ),
    BadgeCatalogItem(
      id: 'streak_60',
      category: AchievementCategory.streakKonsisten,
      title: 'Penjaga Fajar 60 Hari',
      subtitle: '60 hari berturut-turut menjaga semangat mengaji',
      icon: Icons.sunny_snowing,
      color: Color(0xFFD97706),
      border: ProfileBorderSpec(
        id: 'border_streak_60',
        name: 'Bingkai Surya Fajar Emas',
        rarity: BorderRarity.legendary,
        ornament: BorderOrnamentStyle.sunburstRays,
        colors: [Color(0xFFDC2626), Color(0xFFF59E0B), Color(0xFFFEF08A)],
        accentColor: Color(0xFFFFFFFF),
      ),
    ),
    BadgeCatalogItem(
      id: 'streak_100',
      category: AchievementCategory.streakKonsisten,
      title: 'Legenda 100 Hari',
      subtitle: '100 hari istiqamah bersama Al-Qur\'an & Doa',
      icon: Icons.emoji_events_rounded,
      color: Color(0xFFB45309),
      border: ProfileBorderSpec(
        id: 'border_streak_100',
        name: 'Bingkai Mahkota Istiqamah',
        rarity: BorderRarity.legendary,
        ornament: BorderOrnamentStyle.royalTiara,
        colors: [Color(0xFFB45309), Color(0xFFFFB703), Color(0xFFFFF8DC)],
        accentColor: Color(0xFFFFD700),
      ),
    ),

    // ==================== 3. MINI-GAME CERIA (10) ====================
    BadgeCatalogItem(
      id: 'first_step',
      category: AchievementCategory.miniGameCeria,
      title: 'Langkah Pertama',
      subtitle: 'Selesaikan sesi murajaah atau mini-game pertamamu',
      icon: Icons.flag_circle_rounded,
      color: AppColors.primary,
      border: ProfileBorderSpec(
        id: 'border_first_step',
        name: 'Bingkai Langkah Ceria',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.pearlBeads,
        colors: [Color(0xFF2EC4B6), Color(0xFFFFBF69)],
        accentColor: Color(0xFFFFFFFF),
      ),
    ),
    BadgeCatalogItem(
      id: 'game_play_3',
      category: AchievementCategory.miniGameCeria,
      title: 'Pemain Ceria',
      subtitle: 'Selesaikan 3 sesi Mini-Game Murajaah',
      icon: Icons.videogame_asset_rounded,
      color: Color(0xFF10B981),
      border: ProfileBorderSpec(
        id: 'border_game_play_3',
        name: 'Bingkai Taman Bermain',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.floralGarden,
        colors: [Color(0xFF34D399), Color(0xFF60A5FA)],
        accentColor: Color(0xFFFEF08A),
      ),
    ),
    BadgeCatalogItem(
      id: 'sambung_master',
      category: AchievementCategory.miniGameCeria,
      title: 'Ahli Sambung Ayat',
      subtitle: 'Raih skor minimal 80% pada Mini-Game Sambung Ayat',
      icon: Icons.link_rounded,
      color: Color(0xFF0D9488),
      border: ProfileBorderSpec(
        id: 'border_sambung_master',
        name: 'Bingkai Rantai Ayat',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.mihrabDoubleRing,
        colors: [Color(0xFF14B8A6), Color(0xFFA7F3D0)],
        accentColor: Color(0xFFFBBF24),
      ),
    ),
    BadgeCatalogItem(
      id: 'tebak_master',
      category: AchievementCategory.miniGameCeria,
      title: 'Detektif Nama Surah',
      subtitle: 'Raih skor minimal 80% pada Mini-Game Tebak Surah',
      icon: Icons.travel_explore_rounded,
      color: Color(0xFFF59E0B),
      border: ProfileBorderSpec(
        id: 'border_tebak_master',
        name: 'Bingkai Lencana Surah',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.diamondCrest,
        colors: [Color(0xFFF59E0B), Color(0xFFFDE68A)],
        accentColor: Color(0xFFFFFFFF),
      ),
    ),
    BadgeCatalogItem(
      id: 'puzzle_master',
      category: AchievementCategory.miniGameCeria,
      title: 'Arsitek Puzzle Ayat',
      subtitle: 'Raih skor minimal 80% pada Mini-Game Susun Puzzle Ayat',
      icon: Icons.extension_rounded,
      color: Color(0xFF3B82F6),
      border: ProfileBorderSpec(
        id: 'border_puzzle_master',
        name: 'Bingkai Mozaik Ayat',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.islamicOctagram,
        colors: [Color(0xFF2563EB), Color(0xFF818CF8)],
        accentColor: Color(0xFFBAE6FD),
      ),
    ),
    BadgeCatalogItem(
      id: 'game_play_10',
      category: AchievementCategory.miniGameCeria,
      title: 'Penjelajah Kuis',
      subtitle: 'Selesaikan 10 sesi Mini-Game Murajaah',
      icon: Icons.explore_rounded,
      color: Color(0xFF0284C7),
      border: ProfileBorderSpec(
        id: 'border_game_play_10',
        name: 'Bingkai Kompas Kuis',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.rosetteMedallion,
        colors: [Color(0xFF0369A1), Color(0xFF38BDF8)],
        accentColor: Color(0xFFFDE047),
      ),
    ),
    BadgeCatalogItem(
      id: 'perfect_quiz',
      category: AchievementCategory.miniGameCeria,
      title: 'Bintang Kuis Ceria',
      subtitle: 'Raih skor sempurna 100% di salah satu Mini-Game',
      icon: Icons.emoji_events_rounded,
      color: AppColors.starGold,
      border: ProfileBorderSpec(
        id: 'border_perfect_quiz',
        name: 'Bingkai Kuis Sempurna',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.sunburstRays,
        colors: [Color(0xFF0284C7), Color(0xFFFBBF24)],
        accentColor: Color(0xFFFFF8DC),
      ),
    ),
    BadgeCatalogItem(
      id: 'game_play_25',
      category: AchievementCategory.miniGameCeria,
      title: 'Master Arena Murajaah',
      subtitle: 'Selesaikan 25 sesi Mini-Game Murajaah',
      icon: Icons.stadium_rounded,
      color: Color(0xFF7C3AED),
      border: ProfileBorderSpec(
        id: 'border_game_play_25',
        name: 'Bingkai Arena Bintang',
        rarity: BorderRarity.epic,
        ornament: BorderOrnamentStyle.lanternStars,
        colors: [Color(0xFF6D28D9), Color(0xFFC084FC), Color(0xFF38BDF8)],
        accentColor: Color(0xFFFEF08A),
      ),
    ),
    BadgeCatalogItem(
      id: 'perfect_quiz_5',
      category: AchievementCategory.miniGameCeria,
      title: 'Juara Tanpa Salah',
      subtitle: 'Raih skor sempurna 100% sebanyak 5 kali di Mini-Game',
      icon: Icons.verified_rounded,
      color: Color(0xFF9333EA),
      border: ProfileBorderSpec(
        id: 'border_perfect_quiz_5',
        name: 'Bingkai Kristal Juara',
        rarity: BorderRarity.epic,
        ornament: BorderOrnamentStyle.diamondCrest,
        colors: [Color(0xFF86198F), Color(0xFFE879F9), Color(0xFFFACC15)],
        accentColor: Color(0xFFFFFFFF),
      ),
    ),
    BadgeCatalogItem(
      id: 'all_games_90',
      category: AchievementCategory.miniGameCeria,
      title: 'Grandmaster 3 Kuis',
      subtitle: 'Raih rekor minimal 90% di Sambung Ayat, Tebak Surah & Puzzle',
      icon: Icons.workspace_premium_rounded,
      color: Color(0xFFD97706),
      border: ProfileBorderSpec(
        id: 'border_all_games_90',
        name: 'Bingkai Grandmaster Emas',
        rarity: BorderRarity.legendary,
        ornament: BorderOrnamentStyle.royalTiara,
        colors: [Color(0xFF7C2D12), Color(0xFFF59E0B), Color(0xFFFEF08A)],
        accentColor: Color(0xFFFFD700),
      ),
    ),

    // ==================== 4. DOA HARIAN (7) ====================
    BadgeCatalogItem(
      id: 'doa_1',
      category: AchievementCategory.doaHarian,
      title: 'Tangan Menengadah',
      subtitle: 'Hafalkan 1 Doa Harian pertamamu',
      icon: Icons.pan_tool_alt_rounded,
      color: Color(0xFF0D9488),
      border: ProfileBorderSpec(
        id: 'border_doa_1',
        name: 'Bingkai Embun Doa',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.floralGarden,
        colors: [Color(0xFF14B8A6), Color(0xFF99F6E4)],
        accentColor: Color(0xFFFFFFFF),
      ),
    ),
    BadgeCatalogItem(
      id: 'doa_5',
      category: AchievementCategory.doaHarian,
      title: 'Anak Shalih Berdoa',
      subtitle: 'Hafalkan 5 Doa Harian Anak',
      icon: Icons.favorite_rounded,
      color: Color(0xFFE11D48),
      border: ProfileBorderSpec(
        id: 'border_doa_5',
        name: 'Bingkai Melati Doa',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.pearlBeads,
        colors: [Color(0xFFF43F5E), Color(0xFFFDA4AF)],
        accentColor: Color(0xFFFFF1F2),
      ),
    ),
    BadgeCatalogItem(
      id: 'doa_12',
      category: AchievementCategory.doaHarian,
      title: 'Penjaga Adab Harian',
      subtitle: 'Hafalkan 12 Doa Harian Anak',
      icon: Icons.handshake_rounded,
      color: Color(0xFF0284C7),
      border: ProfileBorderSpec(
        id: 'border_doa_12',
        name: 'Bingkai Adab Mulia',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.mihrabDoubleRing,
        colors: [Color(0xFF0284C7), Color(0xFF5EEAD4)],
        accentColor: Color(0xFFFEF08A),
      ),
    ),
    BadgeCatalogItem(
      id: 'doa_25',
      category: AchievementCategory.doaHarian,
      title: 'Lentera Dzikir Cilik',
      subtitle: 'Hafalkan 25 Doa Harian Anak',
      icon: Icons.lightbulb_rounded,
      color: Color(0xFF2563EB),
      border: ProfileBorderSpec(
        id: 'border_doa_25',
        name: 'Bingkai Tasbih Pirus',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.lanternStars,
        colors: [Color(0xFF1D4ED8), Color(0xFF2DD4BF)],
        accentColor: Color(0xFFFDE68A),
      ),
    ),
    BadgeCatalogItem(
      id: 'doa_50',
      category: AchievementCategory.doaHarian,
      title: 'Separuh Seratus Doa',
      subtitle: 'Hafalkan 50 Doa Harian Anak',
      icon: Icons.mosque_rounded,
      color: Color(0xFF7C3AED),
      border: ProfileBorderSpec(
        id: 'border_doa_50',
        name: 'Bingkai Mihrab Dzikir',
        rarity: BorderRarity.epic,
        ornament: BorderOrnamentStyle.islamicOctagram,
        colors: [Color(0xFF5B21B6), Color(0xFF14B8A6), Color(0xFFFBBF24)],
        accentColor: Color(0xFFFFF3BF),
      ),
    ),
    BadgeCatalogItem(
      id: 'doa_75',
      category: AchievementCategory.doaHarian,
      title: 'Perisai Doa Pilihan',
      subtitle: 'Hafalkan 75 Doa Harian Anak',
      icon: Icons.shield_rounded,
      color: Color(0xFF4F46E5),
      border: ProfileBorderSpec(
        id: 'border_doa_75',
        name: 'Bingkai Perisai Langit',
        rarity: BorderRarity.epic,
        ornament: BorderOrnamentStyle.crescentCrown,
        colors: [Color(0xFF3730A3), Color(0xFF818CF8), Color(0xFFF472B6)],
        accentColor: Color(0xFFFFE066),
      ),
    ),
    BadgeCatalogItem(
      id: 'doa_100',
      category: AchievementCategory.doaHarian,
      title: 'Hafidz 100 Doa Harian',
      subtitle: 'Kuasai seluruh 100 Doa Harian Anak secara lengkap!',
      icon: Icons.volunteer_activism_rounded,
      color: Color(0xFFD97706),
      border: ProfileBorderSpec(
        id: 'border_doa_100',
        name: 'Bingkai Surga Seratus Doa',
        rarity: BorderRarity.legendary,
        ornament: BorderOrnamentStyle.royalTiara,
        colors: [Color(0xFF065F46), Color(0xFF10B981), Color(0xFFFFD166)],
        accentColor: Color(0xFFFFD700),
      ),
    ),

    // ==================== 5. STUDIO LAFAL (7) ====================
    BadgeCatalogItem(
      id: 'lafal_1',
      category: AchievementCategory.studioLafal,
      title: 'Suara Pertama',
      subtitle: 'Lulus 1 materi latihan di Studio Lafal Ceria',
      icon: Icons.record_voice_over_rounded,
      color: Color(0xFF8B5CF6),
      border: ProfileBorderSpec(
        id: 'border_lafal_1',
        name: 'Bingkai Gelombang Ceria',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.pearlBeads,
        colors: [Color(0xFF8B5CF6), Color(0xFFC4B5FD)],
        accentColor: Color(0xFFFFFFFF),
      ),
    ),
    BadgeCatalogItem(
      id: 'lafal_5',
      category: AchievementCategory.studioLafal,
      title: 'Lisan Fasih',
      subtitle: 'Lulus 5 materi di Studio Lafal Ceria',
      icon: Icons.graphic_eq_rounded,
      color: Color(0xFF6366F1),
      border: ProfileBorderSpec(
        id: 'border_lafal_5',
        name: 'Bingkai Nada Makhraj',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.diamondCrest,
        colors: [Color(0xFF6366F1), Color(0xFF93C5FD)],
        accentColor: Color(0xFFFEF08A),
      ),
    ),
    BadgeCatalogItem(
      id: 'lafal_huruf_all',
      category: AchievementCategory.studioLafal,
      title: 'Ahli Makhraj Huruf',
      subtitle: 'Lulus seluruh 12 materi Jenjang Huruf & Makhraj',
      icon: Icons.abc_rounded,
      color: Color(0xFF0284C7),
      border: ProfileBorderSpec(
        id: 'border_lafal_huruf_all',
        name: 'Bingkai Huruf Hijaiyah',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.rosetteMedallion,
        colors: [Color(0xFF0284C7), Color(0xFF34D399)],
        accentColor: Color(0xFFFDE68A),
      ),
    ),
    BadgeCatalogItem(
      id: 'lafal_15',
      category: AchievementCategory.studioLafal,
      title: 'Bintang Tajwid Cilik',
      subtitle: 'Lulus 15 materi latihan di Studio Lafal Ceria',
      icon: Icons.surround_sound_rounded,
      color: Color(0xFF2563EB),
      border: ProfileBorderSpec(
        id: 'border_lafal_15',
        name: 'Bingkai Pelangi Tajwid',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.floralGarden,
        colors: [Color(0xFF2563EB), Color(0xFFA855F7)],
        accentColor: Color(0xFFFDE047),
      ),
    ),
    BadgeCatalogItem(
      id: 'lafal_kata_all',
      category: AchievementCategory.studioLafal,
      title: 'Pendekar Kata Tajwid',
      subtitle: 'Lulus seluruh 10 materi Potongan Kata Bertajwid',
      icon: Icons.spellcheck_rounded,
      color: Color(0xFF7C3AED),
      border: ProfileBorderSpec(
        id: 'border_lafal_kata_all',
        name: 'Bingkai Dengung Merdu',
        rarity: BorderRarity.epic,
        ornament: BorderOrnamentStyle.islamicOctagram,
        colors: [Color(0xFF7C3AED), Color(0xFFEC4899), Color(0xFF38BDF8)],
        accentColor: Color(0xFFFFF3BF),
      ),
    ),
    BadgeCatalogItem(
      id: 'lafal_ayat_all',
      category: AchievementCategory.studioLafal,
      title: 'Qari Ayat Pendek',
      subtitle: 'Lulus seluruh 8 materi Ayat Pendek Tartil di Studio Lafal',
      icon: Icons.lyrics_rounded,
      color: Color(0xFF9333EA),
      border: ProfileBorderSpec(
        id: 'border_lafal_ayat_all',
        name: 'Bingkai Tartil Ungu',
        rarity: BorderRarity.epic,
        ornament: BorderOrnamentStyle.lanternStars,
        colors: [Color(0xFF581C87), Color(0xFFA855F7), Color(0xFFFACC15)],
        accentColor: Color(0xFFFFE066),
      ),
    ),
    BadgeCatalogItem(
      id: 'lafal_30_all',
      category: AchievementCategory.studioLafal,
      title: 'Maestro Studio Lafal',
      subtitle: 'Tuntaskan seluruh 30 materi Studio Lafal Ceria!',
      icon: Icons.stars_rounded,
      color: Color(0xFFD97706),
      border: ProfileBorderSpec(
        id: 'border_lafal_30_all',
        name: 'Bingkai Maestro Makhraj',
        rarity: BorderRarity.legendary,
        ornament: BorderOrnamentStyle.royalTiara,
        colors: [Color(0xFF5B21B6), Color(0xFFF59E0B), Color(0xFFFEF08A)],
        accentColor: Color(0xFFFFD700),
      ),
    ),

    // ==================== 6. KOLEKTOR & MUROTTAL (6) ====================
    BadgeCatalogItem(
      id: 'murottal_first',
      category: AchievementCategory.kolektorMurottal,
      title: 'Pendengar Setia',
      subtitle: 'Putar sesi Murottal Al-Qur\'an pertamamu',
      icon: Icons.headphones_rounded,
      color: Color(0xFF0D9488),
      border: ProfileBorderSpec(
        id: 'border_murottal_first',
        name: 'Bingkai Irama Tilawah',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.mihrabDoubleRing,
        colors: [Color(0xFF0D9488), Color(0xFF6EE7B7)],
        accentColor: Color(0xFFFFFFFF),
      ),
    ),
    BadgeCatalogItem(
      id: 'avatar_shopper_1',
      category: AchievementCategory.kolektorMurottal,
      title: 'Gaya Baru Ceria',
      subtitle: 'Buka 1 item kustomisasi pilihanmu di Avatar Studio',
      icon: Icons.checkroom_rounded,
      color: Color(0xFFEC4899),
      border: ProfileBorderSpec(
        id: 'border_avatar_shopper_1',
        name: 'Bingkai Busana Ceria',
        rarity: BorderRarity.common,
        ornament: BorderOrnamentStyle.floralGarden,
        colors: [Color(0xFFEC4899), Color(0xFFF9A8D4)],
        accentColor: Color(0xFFFEF08A),
      ),
    ),
    BadgeCatalogItem(
      id: 'murottal_10',
      category: AchievementCategory.kolektorMurottal,
      title: 'Sahabat Tilawah Haramain',
      subtitle: 'Dengarkan 10 sesi Murottal Al-Qur\'an',
      icon: Icons.queue_music_rounded,
      color: Color(0xFF2563EB),
      border: ProfileBorderSpec(
        id: 'border_murottal_10',
        name: 'Bingkai Gema Haramain',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.crescentCrown,
        colors: [Color(0xFF1E40AF), Color(0xFF10B981)],
        accentColor: Color(0xFFFDE68A),
      ),
    ),
    BadgeCatalogItem(
      id: 'avatar_shopper_5',
      category: AchievementCategory.kolektorMurottal,
      title: 'Kolektor Busana Muslim',
      subtitle: 'Miliki 5 item berbayar di Avatar Studio',
      icon: Icons.shopping_bag_rounded,
      color: Color(0xFF0284C7),
      border: ProfileBorderSpec(
        id: 'border_avatar_shopper_5',
        name: 'Bingkai Lemari Bintang',
        rarity: BorderRarity.rare,
        ornament: BorderOrnamentStyle.rosetteMedallion,
        colors: [Color(0xFF0369A1), Color(0xFFA855F7)],
        accentColor: Color(0xFFFDE047),
      ),
    ),
    BadgeCatalogItem(
      id: 'star_collector',
      category: AchievementCategory.kolektorMurottal,
      title: 'Kolektor 200 Bintang',
      subtitle: 'Kumpulkan total 200 Bintang dari hasil belajarmu',
      icon: Icons.stars_rounded,
      color: AppColors.purplePlayful,
      border: ProfileBorderSpec(
        id: 'border_star_collector',
        name: 'Bingkai Hujan Bintang',
        rarity: BorderRarity.epic,
        ornament: BorderOrnamentStyle.sunburstRays,
        colors: [Color(0xFF6D28D9), Color(0xFFF59E0B), Color(0xFF38BDF8)],
        accentColor: Color(0xFFFFF3BF),
      ),
    ),
    BadgeCatalogItem(
      id: 'star_legend_500',
      category: AchievementCategory.kolektorMurottal,
      title: 'Sultan 500 Bintang',
      subtitle: 'Kumpulkan total 500 Bintang dari ketekunan belajar',
      icon: Icons.auto_awesome_rounded,
      color: Color(0xFFD97706),
      border: ProfileBorderSpec(
        id: 'border_star_legend_500',
        name: 'Bingkai Sultan Al-Hafidz',
        rarity: BorderRarity.legendary,
        ornament: BorderOrnamentStyle.royalTiara,
        colors: [Color(0xFF92400E), Color(0xFFFFB703), Color(0xFFFFFACD)],
        accentColor: Color(0xFFFFD700),
      ),
    ),
  ];

  static final Map<String, BadgeCatalogItem> _badgeById = {
    for (final b in badges) b.id: b,
  };

  static final Map<String, BadgeCatalogItem> _badgeByBorderId = {
    for (final b in badges) b.border.id: b,
  };

  static BadgeCatalogItem? badgeById(String id) => _badgeById[id];

  static BadgeCatalogItem? badgeByBorderId(String? borderId) =>
      borderId == null ? null : _badgeByBorderId[borderId];

  static ProfileBorderSpec? borderById(String? borderId) =>
      badgeByBorderId(borderId)?.border;

  static List<BadgeCatalogItem> byCategory(AchievementCategory category) =>
      badges.where((b) => b.category == category).toList(growable: false);
}
