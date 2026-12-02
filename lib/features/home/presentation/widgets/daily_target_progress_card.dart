import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../gamification/domain/gamification_state.dart';

/// Kartu Progres Target Harian Anak di Dashboard Beranda (Fase 6A):
/// Menampilkan capaian aktivitas harian nyata serta indikator misi harian otomatis.
class DailyTargetProgressCard extends StatelessWidget {
  const DailyTargetProgressCard({super.key, required this.gamification});

  final GamificationState gamification;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final doneCount = gamification.todayCompletedActivities;
    final targetCount = gamification.dailyTargetActivities;
    final isReached = gamification.isDailyTargetReached;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(CurvedSafePadding.cardRadiusLarge),
        border: Border.all(
          color: isReached
              ? AppColors.primary.withValues(alpha: 0.60)
              : AppColors.cardBorder,
          width: 1.7,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: isReached
                      ? AppColors.primarySoft
                      : AppColors.secondarySoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isReached ? Icons.verified_rounded : Icons.flag_rounded,
                  color: isReached ? AppColors.primaryDark : AppColors.accentDark,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Target Hafalan Hari Ini',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge?.copyWith(fontSize: 17),
                    ),
                    Text(
                      isReached
                          ? 'Alhamdulillah! Target harian tercapai (+15 ⭐ otomatis)'
                          : 'Selesaikan $targetCount aktivitas belajar untuk bonus +15 ⭐!',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isReached ? AppColors.primary : AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$doneCount/$targetCount',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isReached ? Colors.white : AppColors.accentDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: gamification.dailyTargetProgressRatio,
              minHeight: 10,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation<Color>(
                isReached ? AppColors.primary : AppColors.accent,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _MissionStepPill(
                label: 'Hafal / Ngaji Ayat',
                done: gamification.todayDidMushafOrNgaji,
              ),
              _MissionStepPill(
                label: 'Hafal Doa Harian',
                done: gamification.todayDidDua,
              ),
              _MissionStepPill(
                label: 'Kuis Murajaah',
                done: gamification.todayDidGame,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MissionStepPill extends StatelessWidget {
  const _MissionStepPill({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: done ? const Color(0xFFE3F9F4) : AppColors.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: done ? AppColors.primary : AppColors.cardBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 15,
            color: done ? AppColors.primaryDark : AppColors.textSecondary,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 11.5,
                color: done ? AppColors.primaryDark : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
