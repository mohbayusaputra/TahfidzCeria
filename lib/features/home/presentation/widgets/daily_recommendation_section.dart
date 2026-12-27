import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../daily_duas/data/daily_duas_catalog.dart';
import '../../../daily_duas/domain/dua_item.dart';
import '../../../daily_duas/providers/daily_duas_provider.dart';
import '../../../games/providers/daily_challenge_provider.dart';
import '../../../lafal_trainer/data/lafal_practice_catalog.dart';
import '../../../lafal_trainer/providers/lafal_trainer_provider.dart';
import '../../../mushaf/providers/mushaf_providers.dart';
import '../../../reminder/providers/reminder_provider.dart';

/// Bagian Ringkasan Capaian 3D & Rekomendasi Harian Pintar di Beranda:
/// - 2 Kartu Statistik Kumulatif di atas "Latihan Interaktif" memakai
///   `IntrinsicHeight` + tinggi dinamis (`mainAxisSize: MainAxisSize.min`)
///   dan `softWrap: true` agar judul & deskripsi tidak pernah terpotong.
class DailyRecommendationSection extends ConsumerWidget {
  const DailyRecommendationSection({super.key});

  DuaItem _pickRecommendedDua(Set<String> memorizedIds, int dailySeed) {
    final unmemorized = DailyDuasCatalog.items
        .where((d) => !memorizedIds.contains(d.id))
        .toList();
    if (unmemorized.isEmpty) {
      return DailyDuasCatalog.items[dailySeed % DailyDuasCatalog.items.length];
    }
    return unmemorized[dailySeed % unmemorized.length];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mushaf = ref.watch(mushafSessionProvider);
    final duas = ref.watch(dailyDuasProvider);
    final challenge = ref.watch(dailyChallengeProvider);
    final lafal = ref.watch(lafalTrainerProvider);
    final reminders = ref.watch(reminderProvider);
    final textTheme = Theme.of(context).textTheme;

    final recommendedDua = _pickRecommendedDua(
      duas.memorizedDuaIds,
      challenge.dailySeed,
    );
    final enabledSchedules = reminders.schedules
        .where((s) => s.isEnabled)
        .toList();
    final reminderSummary = enabledSchedules.isEmpty
        ? 'Ketuk untuk menyalakan sapaan jadwal murajaah harian'
        : 'Aktif pukul ${enabledSchedules.map((s) => s.formattedTime).join(" & ")}';

    final activeSurah =
        mushaf.selectedHotspot?.surahNameLatin ?? 'Surah Pilihan Juz 30';
    final activeAyah = mushaf.selectedHotspot?.ayahNumber ?? 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. 2 Card View di Atas Bagian "Latihan Interaktif" (Tinggi Adaptif & Anti-Terpotong)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _CumulativeStatCard3D(
                  title: '${mushaf.memorizedAyahKeys.length} Ayat',
                  subtitle: 'Hafalan Al-Qur\'an',
                  imageAsset: 'assets/images/app_icon_master.png',
                  fallbackIcon: Icons.auto_stories_rounded,
                  accentColor: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CumulativeStatCard3D(
                  title: '${duas.memorizedDuaIds.length}/100 Doa',
                  subtitle: 'Doa Harian Hafal',
                  imageAsset: 'assets/images/illus_doa_anak.png',
                  fallbackIcon: Icons.volunteer_activism_rounded,
                  accentColor: AppColors.accentDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2. Kartu Unggulan 3D: Latihan Interaktif — Studio Lafal Ceria
        BouncyTapWrapper(
          semanticLabel: 'Buka Studio Lafal Ceria',
          onTap: () => context.push('/latihan-lafal'),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE6FBF7), Color(0xFFFFF8E8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(
                CurvedSafePadding.cardRadiusLarge,
              ),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.45),
                width: 1.8,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/images/cards/icon3d_lafal_mic.png',
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 64,
                      height: 64,
                      color: AppColors.primarySoft,
                      child: const Icon(
                        Icons.mic_rounded,
                        color: AppColors.primaryDark,
                        size: 32,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Latihan Interaktif • ${lafal.completedCardIds.length}/${LafalPracticeCatalog.cards.length} Lulus',
                          softWrap: true,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 11,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Studio Lafal Ceria',
                        softWrap: true,
                        style: textTheme.titleLarge?.copyWith(fontSize: 17),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Latih makhraj huruf, potongan kata tajwid & ayat pendek dengan feedback suara real-time!',
                        softWrap: true,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 12.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.play_circle_fill_rounded,
                  color: AppColors.primaryDark,
                  size: 30,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        Text(
          'Rekomendasi Hari Ini Untukmu',
          softWrap: true,
          style: textTheme.headlineMedium?.copyWith(fontSize: 19.5),
        ),
        const SizedBox(height: 12),

        // 3. Rekomendasi 1: Lanjut Baca / Setor Ayat Terakhir
        _ActionRecommendationTile3D(
          badgeText: 'Lanjut Mengaji',
          title: '$activeSurah • Ayat $activeAyah (Hal. ${mushaf.currentPage})',
          subtitle:
              'Lanjutkan bacaan terakhir di Mushaf 15 Baris Tajwid Warna',
          imageAsset: 'assets/images/mascot_sahabat_tahfidz.png',
          fallbackIcon: Icons.chrome_reader_mode_rounded,
          accentColor: AppColors.primaryDark,
          softColor: AppColors.primarySoft,
          onTap: () => context.push('/mushaf'),
        ),
        const SizedBox(height: 10),

        // 4. Rekomendasi 2: Doa Pilihan Hari Ini (Belum Dihafal)
        _ActionRecommendationTile3D(
          badgeText: duas.memorizedDuaIds.contains(recommendedDua.id)
              ? 'Murajaah Doa Pilihan'
              : 'Target Doa Baru (+5 ⭐)',
          title: recommendedDua.title,
          subtitle:
              '${recommendedDua.category.label} • Ketuk untuk baca & dengarkan',
          imageAsset: recommendedDua.category.category3dAsset,
          fallbackIcon: recommendedDua.category.icon,
          accentColor: recommendedDua.category.color,
          softColor: recommendedDua.category.color.withValues(alpha: 0.14),
          onTap: () => context.push('/daily-duas/${recommendedDua.id}'),
        ),
        const SizedBox(height: 10),

        // 5. Rekomendasi 3: Misi Tantangan Kuis Hari Ini
        _ActionRecommendationTile3D(
          badgeText: challenge.isCompletedToday
              ? 'Tantangan Tuntas ✓'
              : 'Misi Kuis Hari Ini (+25 ⭐)',
          title: challenge.featuredGameMode.title,
          subtitle: challenge.isCompletedToday
              ? 'Skor hari ini ${challenge.todayScorePercent}%. Siap reset otomatis besok!'
              : 'Selesaikan 5 soal murajaah hari ini untuk bonus bintang & jaga streak!',
          imageAsset: 'assets/images/illus_daily_challenge.png',
          fallbackIcon: Icons.emoji_events_rounded,
          accentColor: const Color(0xFFD97706),
          softColor: AppColors.secondarySoft,
          onTap: () => context.push(challenge.featuredGameMode.route),
        ),
        const SizedBox(height: 10),

        // 6. Info Ringkas Pengingat Murajaah Harian
        BouncyTapWrapper(
          semanticLabel: 'Pengingat Murajaah Ceria',
          onTap: () => context.push('/reminder'),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFF1F3), Color(0xFFFFFAF5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.coralReminder.withValues(alpha: 0.32),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.coralReminder,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pengingat Murajaah Ceria',
                        softWrap: true,
                        style: textTheme.titleMedium?.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        reminderSummary,
                        softWrap: true,
                        style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.coralReminder,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CumulativeStatCard3D extends StatelessWidget {
  const _CumulativeStatCard3D({
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.fallbackIcon,
    required this.accentColor,
  });

  final String title;
  final String subtitle;
  final String imageAsset;
  final IconData fallbackIcon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.28),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  imageAsset,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 44,
                    height: 44,
                    color: accentColor.withValues(alpha: 0.14),
                    child: Icon(fallbackIcon, color: accentColor, size: 22),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(fallbackIcon, size: 15, color: accentColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            softWrap: true,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            softWrap: true,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRecommendationTile3D extends StatelessWidget {
  const _ActionRecommendationTile3D({
    required this.badgeText,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.fallbackIcon,
    required this.accentColor,
    required this.softColor,
    required this.onTap,
  });

  final String badgeText;
  final String title;
  final String subtitle;
  final String imageAsset;
  final IconData fallbackIcon;
  final Color accentColor;
  final Color softColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BouncyTapWrapper(
      semanticLabel: '$badgeText: $title',
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(
            CurvedSafePadding.cardRadiusLarge,
          ),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.28),
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                imageAsset,
                width: 54,
                height: 54,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 54,
                  height: 54,
                  color: softColor,
                  child: Icon(fallbackIcon, color: accentColor, size: 25),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: softColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeText,
                      softWrap: true,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    softWrap: true,
                    style: textTheme.titleLarge?.copyWith(
                      fontSize: 15.5,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    softWrap: true,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, color: accentColor),
          ],
        ),
      ),
    );
  }
}
