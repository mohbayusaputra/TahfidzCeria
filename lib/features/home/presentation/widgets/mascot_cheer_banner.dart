import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/utils/streak_date_helper.dart';

/// Kartu Maskot Penyemangat & Akses Cepat Lanjut Mengaji di Beranda (Fase 6A):
/// - Tombol utama `'Mulai Hafalan Yuk!'` langsung mengarah ke fitur aktif **Mushaf** (`/mushaf`).
/// - Tombol pendamping mengarah ke **Mode Ustadz & Open Mic** (`/ustadz-ngaji`).
/// - Bebas dari tombol klik manual penambah bintang.
class MascotCheerBanner extends StatelessWidget {
  const MascotCheerBanner({
    super.key,
    required this.childNickname,
    required this.lastSurahName,
    required this.lastMushafPage,
    required this.completedToday,
    required this.onStartMushaf,
    required this.onOpenUstadzNgaji,
  });

  final String childNickname;
  final String lastSurahName;
  final int lastMushafPage;
  final bool completedToday;
  final VoidCallback onStartMushaf;
  final VoidCallback onOpenUstadzNgaji;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final timeGreeting = StreakDateHelper.greetingForHour(DateTime.now().hour);

    final speechMessage = completedToday
        ? 'MasyaAllah $childNickname! Kamu sudah murajaah hari ini. Yuk lanjutkan Surah $lastSurahName (Hal. $lastMushafPage)!'
        : '$timeGreeting, $childNickname! Yuk lanjutkan bacaan Surah $lastSurahName (Hal. $lastMushafPage) bersama Sahabat Tahfidz!';

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF28BFB1), Color(0xFF1A9E90)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(CurvedSafePadding.cardRadiusLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Semantics(
                label: 'Maskot Sahabat Tahfidz',
                child: Container(
                  width: 94,
                  height: 94,
                  padding: const EdgeInsets.all(3.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFE599), Colors.white],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/mascot_sahabat_tahfidz.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: AppColors.background,
                        child: Icon(
                          Icons.auto_stories_rounded,
                          size: 44,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                      bottomLeft: Radius.circular(6),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.stars_rounded,
                              size: 15,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                AppStrings.mascotName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium?.copyWith(
                                  fontSize: 13.5,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        speechMessage,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.38,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: onStartMushaf,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                icon: const Icon(Icons.menu_book_rounded, size: 21),
                label: const Text(AppStrings.mascotPrimaryCta),
              ),
              OutlinedButton.icon(
                onPressed: onOpenUstadzNgaji,
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(
                    CurvedSafePadding.minTouchTarget,
                    CurvedSafePadding.minTouchTarget,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  side: const BorderSide(color: Colors.white, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      CurvedSafePadding.cardRadiusMedium,
                    ),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                icon: const Icon(Icons.record_voice_over_rounded, size: 19),
                label: const Text('Ustadz & Mic'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
