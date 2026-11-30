import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../providers/daily_challenge_provider.dart';

/// Tampilan perayaan hasil akhir Mini-Game ramah anak beserta hadiah Bintang & Koin
/// (mendukung bonus ekstra untuk mode Tantangan Harian Fase 5B).
class QuizResultView extends StatelessWidget {
  const QuizResultView({
    super.key,
    required this.gameTitle,
    required this.correctCount,
    required this.totalQuestions,
    required this.onPlayAgain,
    this.earnedDailyBonus = false,
  });

  final String gameTitle;
  final int correctCount;
  final int totalQuestions;
  final VoidCallback onPlayAgain;
  final bool earnedDailyBonus;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final baseStars = math.max(5, correctCount * 5);
    final baseCoins = math.max(2, correctCount * 2);
    final starsEarned = earnedDailyBonus
        ? baseStars + DailyChallengeNotifier.bonusStars
        : baseStars;
    final coinsEarned = earnedDailyBonus
        ? baseCoins + DailyChallengeNotifier.bonusCoins
        : baseCoins;
    final isPerfect = correctCount == totalQuestions;

    return Center(
      child: SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 460),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(
              CurvedSafePadding.cardRadiusLarge,
            ),
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.8),
              width: 2.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.14),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(
                  color: AppColors.secondarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPerfect
                      ? Icons.emoji_events_rounded
                      : Icons.celebration_rounded,
                  size: 48,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 14),
              if (earnedDailyBonus)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3C4),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.secondary, width: 1.5),
                  ),
                  child: const Text(
                    'Misi Tantangan Harian Tuntas! 🔥 Streak Aman!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentDark,
                    ),
                  ),
                ),
              Text(
                isPerfect ? 'MasyaAllah, Sempurna!' : 'Alhamdulillah, Hebat!',
                textAlign: TextAlign.center,
                style: textTheme.displayMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Kamu menjawab benar $correctCount dari $totalQuestions soal pada $gameTitle!',
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondarySoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '+$starsEarned ⭐ Bintang',
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentDark,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '+$coinsEarned 🪙 Koin',
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onPlayAgain,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Main Lagi'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/games');
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: const Icon(Icons.apps_rounded),
                  label: const Text('Pilih Game Lain'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
