import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';

/// Widget Bintang & Koin di Beranda (Fase 5B — Anti Mid-Word Wrap).
/// Menjamin kata 'Bintang' dan 'Koin' selalu utuh dalam satu baris tanpa
/// pernah pecah menjadi 'Bintan g' pada ukuran font apa pun.
class StarCounterPill extends StatelessWidget {
  const StarCounterPill({
    super.key,
    required this.stars,
    required this.coins,
    this.onTap,
  });

  final int stars;
  final int coins;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BouncyTapWrapper(
      semanticLabel:
          '$stars ${AppStrings.starLabel} dan $coins ${AppStrings.coinLabel}',
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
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
              color: AppColors.secondary.withValues(alpha: 0.16),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _StatMetricItem(
                icon: Icons.star_rounded,
                iconColor: AppColors.starGold,
                badgeBg: AppColors.secondarySoft,
                valueText: '$stars',
                unitLabel: AppStrings.starLabel,
                textTheme: textTheme,
              ),
            ),
            Container(
              width: 1.5,
              height: 36,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              color: AppColors.cardBorder,
            ),
            Expanded(
              child: _StatMetricItem(
                icon: Icons.monetization_on_rounded,
                iconColor: AppColors.primary,
                badgeBg: AppColors.primarySoft,
                valueText: '$coins',
                unitLabel: AppStrings.coinLabel,
                textTheme: textTheme,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatMetricItem extends StatelessWidget {
  const _StatMetricItem({
    required this.icon,
    required this.iconColor,
    required this.badgeBg,
    required this.valueText,
    required this.unitLabel,
    required this.textTheme,
  });

  final IconData icon;
  final Color iconColor;
  final Color badgeBg;
  final String valueText;
  final String unitLabel;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: iconColor, size: 25),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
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
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
