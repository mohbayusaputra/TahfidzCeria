import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Item katalog Avatar 3D ramah anak yang dapat dibuka dengan Bintang (Fase 6B).
class AvatarCatalogItem {
  const AvatarCatalogItem({
    required this.id,
    required this.index,
    required this.label,
    required this.description,
    required this.imageAsset,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.costStars,
  });

  final String id;
  final int index;
  final String label;
  final String description;
  final String imageAsset;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final int costStars;

  bool get isFreeStarter => costStars == 0;
}

/// Item katalog Lencana (Badge) pencapaian anak (PRD Bab 3.5).
class BadgeCatalogItem {
  const BadgeCatalogItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
}

abstract final class RewardCatalog {
  static const int maxStreakFreezeStock = 3;
  static const int streakFreezeCostStars = 30;

  static const List<AvatarCatalogItem> avatars = [
    AvatarCatalogItem(
      id: 'avatar_0',
      index: 0,
      label: 'Sahabat Tahfidz',
      description: 'Santri ceria berpeci putih penuh semangat',
      imageAsset: 'assets/images/avatars/avatar_0.png',
      icon: Icons.sentiment_very_satisfied_rounded,
      backgroundColor: AppColors.primarySoft,
      iconColor: AppColors.primaryDark,
      costStars: 0,
    ),
    AvatarCatalogItem(
      id: 'avatar_1',
      index: 1,
      label: 'Hafidzah Ceria',
      description: 'Sahabat shalihah pembawa bintang kebaikan',
      imageAsset: 'assets/images/avatars/avatar_1.png',
      icon: Icons.auto_awesome_rounded,
      backgroundColor: AppColors.secondarySoft,
      iconColor: AppColors.accentDark,
      costStars: 0,
    ),
    AvatarCatalogItem(
      id: 'avatar_2',
      index: 2,
      label: 'Sahabat Taman',
      description: 'Ceria seperti bunga mekar di taman surga',
      imageAsset: 'assets/images/avatars/avatar_2.png',
      icon: Icons.emoji_nature_rounded,
      backgroundColor: AppColors.accentSoft,
      iconColor: AppColors.streakFlame,
      costStars: 30,
    ),
    AvatarCatalogItem(
      id: 'avatar_3',
      index: 3,
      label: 'Juara Mahkota',
      description: 'Mahkota cahaya penghafal Al-Qur\'an',
      imageAsset: 'assets/images/avatars/avatar_3.png',
      icon: Icons.workspace_premium_rounded,
      backgroundColor: AppColors.purpleSoft,
      iconColor: AppColors.purplePlayful,
      costStars: 40,
    ),
    AvatarCatalogItem(
      id: 'avatar_4',
      index: 4,
      label: 'Penjelajah Bulan',
      description: 'Bersinar terang di waktu murajaah',
      imageAsset: 'assets/images/avatars/avatar_4.png',
      icon: Icons.nights_stay_rounded,
      backgroundColor: Color(0xFFE3F2FD),
      iconColor: Color(0xFF1D4ED8),
      costStars: 50,
    ),
    AvatarCatalogItem(
      id: 'avatar_5',
      index: 5,
      label: 'Pelita Ilmu',
      description: 'Lentera ilmu yang menerangi hati',
      imageAsset: 'assets/images/avatars/avatar_5.png',
      icon: Icons.lightbulb_rounded,
      backgroundColor: Color(0xFFFFF8E1),
      iconColor: Color(0xFFD97706),
      costStars: 60,
    ),
    AvatarCatalogItem(
      id: 'avatar_6',
      index: 6,
      label: 'Ksatria Hati',
      description: 'Istiqamah menjaga hafalan setiap hari',
      imageAsset: 'assets/images/avatars/avatar_6.png',
      icon: Icons.shield_moon_rounded,
      backgroundColor: AppColors.coralSoft,
      iconColor: AppColors.coralReminder,
      costStars: 75,
    ),
    AvatarCatalogItem(
      id: 'avatar_7',
      index: 7,
      label: 'Al-Hafidz Cilik',
      description: 'Kebanggaan Ayah & Bunda tercinta',
      imageAsset: 'assets/images/avatars/avatar_7.png',
      icon: Icons.stars_rounded,
      backgroundColor: Color(0xFFE0F7FA),
      iconColor: Color(0xFF00838F),
      costStars: 90,
    ),
  ];

  static const List<BadgeCatalogItem> badges = [
    BadgeCatalogItem(
      id: 'first_step',
      title: 'Langkah Pertama',
      subtitle: 'Selesaikan sesi murajaah atau mini-game pertamamu',
      icon: Icons.flag_circle_rounded,
      color: AppColors.primary,
    ),
    BadgeCatalogItem(
      id: 'streak_3',
      title: 'Api 3 Hari',
      subtitle: 'Jaga Api Semangat menyala 3 hari beruntun',
      icon: Icons.local_fire_department_rounded,
      color: AppColors.accent,
    ),
    BadgeCatalogItem(
      id: 'streak_7',
      title: 'Pejuang 7 Hari',
      subtitle: 'Hebat! 7 hari berturut-turut bersama Al-Qur\'an',
      icon: Icons.whatshot_rounded,
      color: AppColors.streakFlame,
    ),
    BadgeCatalogItem(
      id: 'hafal_ayat',
      title: 'Sahabat Hafalan',
      subtitle: 'Tandai minimal 1 ayat Sudah Hafal di Mushaf',
      icon: Icons.menu_book_rounded,
      color: AppColors.primaryDark,
    ),
    BadgeCatalogItem(
      id: 'perfect_quiz',
      title: 'Bintang Kuis Ceria',
      subtitle: 'Raih skor sempurna 100% di salah satu Mini-Game',
      icon: Icons.emoji_events_rounded,
      color: AppColors.starGold,
    ),
    BadgeCatalogItem(
      id: 'star_collector',
      title: 'Kolektor 200 Bintang',
      subtitle: 'Kumpulkan minimal 200 Bintang dari hasil belajarmu',
      icon: Icons.stars_rounded,
      color: AppColors.purplePlayful,
    ),
  ];
}
