import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/quiz_models.dart';

/// Lencana ceria penanda sumber soal dari hafalan anak pada Mini-Games (Fase 5A).
class MemorizationSourceChip extends StatelessWidget {
  const MemorizationSourceChip({super.key, required this.badgeText});

  final String badgeText;

  @override
  Widget build(BuildContext context) {
    final isToday = badgeText == MemorizationQuizBadges.today;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isToday ? const Color(0xFFFFF3C4) : const Color(0xFFDFF7EE),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isToday ? AppColors.secondary : AppColors.primary,
          width: 1.4,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isToday ? Icons.auto_awesome_rounded : Icons.verified_rounded,
            size: 16,
            color: isToday ? AppColors.accentDark : AppColors.primaryDark,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              badgeText,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: isToday ? AppColors.accentDark : AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
