import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/curved_safe_padding.dart';

/// Indikator 3D Bintang & Koin di Beranda (Fase 6B — Upgrade Visual 3D & Read-Only Otomatis).
class StarCounterPill extends StatelessWidget {
  const StarCounterPill({
    super.key,
    required this.stars,
    required this.coins,
  });

  final int stars;
  final int coins;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      label:
          '$stars ${AppStrings.starLabel} dan $coins ${AppStrings.coinLabel} otomatis',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.white, Color(0xFFFFFAF0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(
            CurvedSafePadding.cardRadiusLarge,
          ),
          border: Border.all(
            color: AppColors.secondary.withValues(alpha: 0.80),
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withValues(alpha: 0.14),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/images/cards/icon3d_stars_coins.png',
                width: 52,
                height: 52,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 52,
                  height: 52,
                  color: AppColors.secondarySoft,
                  child: const Icon(
                    Icons.star_rounded,
                    color: AppColors.starGold,
                    size: 28,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatColumn(
                valueText: '$stars',
                unitLabel: AppStrings.starLabel,
                accentColor: AppColors.accentDark,
                textTheme: textTheme,
              ),
            ),
            Container(
              width: 1.5,
              height: 34,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              color: AppColors.cardBorder,
            ),
            Expanded(
              child: _StatColumn(
                valueText: '$coins',
                unitLabel: AppStrings.coinLabel,
                accentColor: AppColors.primaryDark,
                textTheme: textTheme,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.valueText,
    required this.unitLabel,
    required this.accentColor,
    required this.textTheme,
  });

  final String valueText;
  final String unitLabel;
  final Color accentColor;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            valueText,
            maxLines: 1,
            softWrap: false,
            style: textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              height: 1.15,
            ),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            unitLabel,
            maxLines: 1,
            softWrap: false,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
        ),
      ],
    );
  }
}
