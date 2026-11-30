import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../providers/mushaf_providers.dart';

/// Bottom sheet fitur Rekam Suara Sendiri (Self-Check) agar anak atau orang tua
/// dapat membandingkan langsung bacaan anak dengan suara Qari (PRD Bab 3.4).
class SelfCheckRecorderSheet extends ConsumerWidget {
  const SelfCheckRecorderSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(mushafSessionProvider);
    final notifier = ref.read(mushafSessionProvider.notifier);
    final hotspot = session.selectedHotspot;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          CurvedSafePadding.horizontalMin,
          16,
          CurvedSafePadding.horizontalMin,
          20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.cardBorder,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.coralSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.mic_rounded,
                    color: AppColors.coralReminder,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Uji Suara Bacaanku', style: textTheme.titleLarge),
                      Text(
                        hotspot == null
                            ? 'Rekam bacaanmu lalu bandingkan dengan Qari!'
                            : '${hotspot.surahNameLatin} • Ayat ${hotspot.ayahNumber}',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (hotspot != null && hotspot.arabicSnippet.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.mushafPaperSepia,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.cardBorder, width: 1.5),
                ),
                child: Text(
                  hotspot.arabicSnippet,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),

            // Tombol besar Mulai / Berhenti Rekam
            Center(
              child: ElevatedButton.icon(
                onPressed: () async {
                  if (session.isRecordingVoice) {
                    await notifier.stopSelfCheckRecording();
                  } else {
                    final ok = await notifier.startSelfCheckRecording();
                    if (!ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Izin mikrofon diperlukan untuk merekam suara bacaanmu.',
                          ),
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: session.isRecordingVoice
                      ? const Color(0xFFE63946)
                      : AppColors.coralReminder,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(220, 54),
                ),
                icon: Icon(
                  session.isRecordingVoice
                      ? Icons.stop_circle_rounded
                      : Icons.fiber_manual_record_rounded,
                  size: 24,
                ),
                label: Text(
                  session.isRecordingVoice
                      ? 'Selesai Merekam'
                      : 'Mulai Rekam Suaraku',
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tombol perbandingan berdampingan: Suaraku vs Suara Qari
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed:
                        session.latestRecordingPath == null ||
                            session.isRecordingVoice
                        ? null
                        : () => notifier.playMyRecordedVoice(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(
                        CurvedSafePadding.minTouchTarget,
                        50,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    icon: Icon(
                      session.isPlayingRecordedVoice
                          ? Icons.stop_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      session.isPlayingRecordedVoice
                          ? 'Berhenti'
                          : 'Putar Suaraku',
                      style: const TextStyle(fontFamily: 'Fredoka'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: session.isRecordingVoice || hotspot == null
                        ? null
                        : () => notifier.togglePlayPauseCurrent(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      minimumSize: const Size(
                        CurvedSafePadding.minTouchTarget,
                        50,
                      ),
                    ),
                    icon: Icon(
                      session.isPlayingAudio
                          ? Icons.pause_rounded
                          : Icons.volume_up_rounded,
                    ),
                    label: Text(
                      session.isPlayingAudio ? 'Jeda Qari' : 'Dengar Qari',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
