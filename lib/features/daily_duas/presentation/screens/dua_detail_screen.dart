import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../data/daily_duas_catalog.dart';
import '../../providers/daily_duas_provider.dart';

/// Halaman Detail Doa Harian Anak:
/// Menampilkan Teks Arab berharakat, Bacaan Latin, Arti Bahasa Indonesia,
/// tombol Putar Audio (`1x` / `3x`), Tandai Hafal, & navigasi antar doa.
class DuaDetailScreen extends ConsumerStatefulWidget {
  const DuaDetailScreen({super.key, required this.initialDuaId});

  final String initialDuaId;

  @override
  ConsumerState<DuaDetailScreen> createState() => _DuaDetailScreenState();
}

class _DuaDetailScreenState extends ConsumerState<DuaDetailScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    final found = DailyDuasCatalog.items.indexWhere(
      (d) => d.id == widget.initialDuaId,
    );
    _currentIndex = found >= 0 ? found : 0;
  }

  void _stepDua(int delta) {
    final next = _currentIndex + delta;
    if (next < 0 || next >= DailyDuasCatalog.items.length) return;
    ref.read(dailyDuasProvider.notifier).stopAudio();
    setState(() => _currentIndex = next);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dailyDuasProvider);
    final notifier = ref.read(dailyDuasProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    final dua = DailyDuasCatalog.items[_currentIndex];
    final isPlayingThis = state.isPlaying && state.playingDuaId == dua.id;
    final isMemorized = state.memorizedDuaIds.contains(dua.id);

    return CurvedSafeScaffold(
      verticalPadding: CurvedSafePadding.verticalStandard,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Kembali + Toggle Ulang 3x
          Row(
            children: [
              BouncyTapWrapper(
                semanticLabel: 'Kembali ke Daftar Doa',
                onTap: () {
                  notifier.stopAudio();
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/daily-duas');
                  }
                },
                child: Container(
                  width: CurvedSafePadding.minTouchTarget,
                  height: CurvedSafePadding.minTouchTarget,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Doa ${dua.number} dari ${DailyDuasCatalog.items.length}',
                  style: textTheme.titleLarge,
                ),
              ),
              BouncyTapWrapper(
                semanticLabel: 'Mode Ulang 3x Audio Doa',
                onTap: notifier.toggleRepeatThreeTimes,
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: state.repeatThreeTimes
                        ? AppColors.accent
                        : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: state.repeatThreeTimes
                          ? AppColors.accent
                          : AppColors.cardBorder,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.repeat_rounded,
                        size: 18,
                        color: state.repeatThreeTimes
                            ? Colors.white
                            : AppColors.textPrimary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        state.repeatThreeTimes ? 'Ulang 3x' : 'Putar 1x',
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: state.repeatThreeTimes
                              ? Colors.white
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Banner Judul Doa
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: dua.category.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: dua.category.color.withValues(alpha: 0.35),
                        width: 1.8,
                      ),
                    ),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: Colors.white,
                          child: Icon(
                            dua.category.icon,
                            color: dua.category.color,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          dua.title,
                          textAlign: TextAlign.center,
                          style: textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${dua.category.label} • ${dua.sourceNote}',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Kartu Teks Arab Berharakat
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 22,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mushafPaperSepia,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.secondary, width: 2),
                    ),
                    child: Text(
                      dua.arabicText,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1.75,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Kartu Bacaan Latin
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bacaan Latin:',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dua.latinText,
                          style: textTheme.bodyLarge?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Kartu Arti Bahasa Indonesia
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Artinya:',
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.accentDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '"${dua.meaningId}"',
                          style: textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Kontrol Putar Audio & Tandai Hafal
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          final ok = await notifier.togglePlayDua(dua);
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: AppColors.textPrimary,
                                  duration: const Duration(seconds: 3),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  content: const Text(
                                    'Rekaman suara offline saat ini tersedia untuk 12 Doa Utama Harian (Doa 1–12). Yuk baca bersama teks Arab & Latin di layar!',
                                  ),
                                ),
                              );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPlayingThis
                              ? AppColors.accent
                              : AppColors.primary,
                          minimumSize: const Size(165, 52),
                        ),
                        icon: Icon(
                          isPlayingThis
                              ? Icons.stop_rounded
                              : Icons.volume_up_rounded,
                        ),
                        label: Text(
                          isPlayingThis ? 'Berhenti' : 'Putar Audio Doa',
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final added = await notifier.toggleMemorizedDua(
                            dua.id,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: AppColors.textPrimary,
                                duration: const Duration(seconds: 2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                content: Text(
                                  added
                                      ? 'Alhamdulillah! ${dua.title} ditandai Hafal (+5 ⭐)!'
                                      : 'Tanda hafal ${dua.title} dibatalkan.',
                                ),
                              ),
                            );
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(165, 52),
                          backgroundColor: isMemorized
                              ? AppColors.primarySoft
                              : Colors.white,
                          side: BorderSide(
                            color: isMemorized
                                ? AppColors.primary
                                : AppColors.cardBorder,
                            width: 1.6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        icon: Icon(
                          isMemorized
                              ? Icons.verified_rounded
                              : Icons.check_circle_outline_rounded,
                          color: AppColors.primaryDark,
                        ),
                        label: Text(
                          isMemorized ? 'Sudah Hafal ✓' : 'Tandai Hafal (+5 ⭐)',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Navigasi Doa Sebelumnya / Berikutnya
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: TextButton.icon(
                          onPressed: _currentIndex > 0
                              ? () => _stepDua(-1)
                              : null,
                          icon: const Icon(Icons.chevron_left_rounded),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Doa Sebelumnya'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: TextButton.icon(
                          onPressed:
                              _currentIndex < DailyDuasCatalog.items.length - 1
                              ? () => _stepDua(1)
                              : null,
                          icon: const Icon(Icons.chevron_right_rounded),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Doa Berikutnya'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
