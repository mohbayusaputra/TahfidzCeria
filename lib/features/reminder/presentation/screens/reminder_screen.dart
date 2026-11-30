import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/curved_safe_padding.dart';
import '../../../../core/widgets/bouncy_tap_wrapper.dart';
import '../../../../core/widgets/curved_safe_scaffold.dart';
import '../../../home/providers/home_profile_provider.dart';
import '../../providers/reminder_provider.dart';

/// Layar Pengingat / Alarm Murajaah Ceria dengan bahasa ramah anak
/// dan manajemen izin notifikasi Android 13/14 (Oppo Reno 12 5G ready).
class ReminderScreen extends ConsumerWidget {
  const ReminderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminder = ref.watch(reminderProvider);
    final notifier = ref.read(reminderProvider.notifier);
    final profile = ref.watch(homeProfileProvider);
    final textTheme = Theme.of(context).textTheme;

    return CurvedSafeScaffold(
      verticalPadding: CurvedSafePadding.verticalStandard,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              BouncyTapWrapper(
                semanticLabel: 'Kembali ke Beranda',
                onTap: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/');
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
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Pengingat Murajaah Ceria',
                  style: textTheme.headlineMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Kartu Sapaan & Tes Instan Notifikasi
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.coralReminder, Color(0xFFFF5C7C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(
                        CurvedSafePadding.cardRadiusLarge,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.notifications_active_rounded,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sapaan Harian Sahabat Hafidz',
                                    style: TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'Atur jam pengingat lembut supaya Api Semangatmu tetap menyala setiap hari!',
                                    style: TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final ok = await notifier
                                .sendInstantTestNotification(profile.nickname);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: AppColors.textPrimary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  content: Text(
                                    ok
                                        ? 'Notifikasi ceria berhasil dikirim! Cek bagian atas layar HP Anda.'
                                        : 'Mohon izinkan notifikasi terlebih dahulu agar sapaan dapat muncul.',
                                  ),
                                ),
                              );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.coralReminder,
                          ),
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: const Text('Tes Kirim Notifikasi Sekarang'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2. Status Izin Notifikasi Android 13/14
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: reminder.notificationsGranted
                          ? AppColors.primarySoft
                          : AppColors.secondarySoft,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: reminder.notificationsGranted
                            ? AppColors.primary
                            : AppColors.accent,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              reminder.notificationsGranted
                                  ? Icons.check_circle_rounded
                                  : Icons.info_rounded,
                              color: reminder.notificationsGranted
                                  ? AppColors.primaryDark
                                  : AppColors.accentDark,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                reminder.notificationsGranted
                                    ? 'Izin Notifikasi Aktif — Sapaan siap tampil di layar HP!'
                                    : 'Izin Notifikasi belum aktif. Ketuk tombol di samping agar pengingat muncul.',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (!reminder.notificationsGranted) ...[
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed:
                                    notifier.requestNotificationPermission,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.accent,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                ),
                                child: const Text('Izinkan'),
                              ),
                            ],
                          ],
                        ),
                        if (reminder.notificationsGranted &&
                            !reminder.exactAlarmGranted) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 18,
                                color: AppColors.primaryDark,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Opsional: Aktifkan izin Alarm Presisi agar berbunyi tepat di menit yang dipilih.',
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: notifier.requestExactAlarmPermission,
                                child: const Text('Aktifkan'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 3. Daftar Jadwal Harian
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Jadwal Harian Ananda',
                          style: textTheme.headlineMedium,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () =>
                            _showAddScheduleDialog(context, notifier),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        icon: const Icon(Icons.add_alarm_rounded, size: 18),
                        label: const Text('Tambah'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  ...reminder.schedules.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: item.isEnabled
                                ? AppColors.primary.withValues(alpha: 0.6)
                                : AppColors.cardBorder,
                            width: item.isEnabled ? 2.0 : 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    final picked = await showTimePicker(
                                      context: context,
                                      initialTime: TimeOfDay(
                                        hour: item.hour,
                                        minute: item.minute,
                                      ),
                                    );
                                    if (picked != null) {
                                      await notifier.updateScheduleTime(
                                        item.id,
                                        picked.hour,
                                        picked.minute,
                                      );
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: item.isEnabled
                                          ? AppColors.primarySoft
                                          : AppColors.background,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      item.formattedTime,
                                      style: const TextStyle(
                                        fontFamily: 'Fredoka',
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.label,
                                        style: textTheme.titleMedium,
                                      ),
                                      Text(
                                        'Ketuk jam untuk mengubah waktu',
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: item.isEnabled,
                                  onChanged: (val) async {
                                    final ok = await notifier.toggleSchedule(
                                      item.id,
                                      val,
                                    );
                                    if (!ok && context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Izin notifikasi diperlukan untuk mengaktifkan jadwal.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                                if (item.id > 200)
                                  IconButton(
                                    onPressed: () =>
                                        notifier.deleteSchedule(item.id),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppColors.coralReminder,
                                    ),
                                    tooltip: 'Hapus Jadwal',
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      item.cheerMessage,
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontSize: 12,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddScheduleDialog(
    BuildContext context,
    ReminderNotifier notifier,
  ) async {
    final labelController = TextEditingController(text: 'Murajaah Malam');
    TimeOfDay selectedTime = const TimeOfDay(hour: 20, minute: 0);

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Text('Tambah Pengingat Ceria'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: labelController,
                    maxLength: 28,
                    decoration: InputDecoration(
                      labelText: 'Nama Jadwal',
                      filled: true,
                      fillColor: AppColors.surfaceCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    tileColor: AppColors.surfaceCard,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: const Icon(
                      Icons.access_time_filled_rounded,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    trailing: const Text('Ubah Jam'),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: ctx,
                        initialTime: selectedTime,
                      );
                      if (picked != null) {
                        setDialogState(() => selectedTime = picked);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.of(dialogCtx).pop();
                    await notifier.addCustomSchedule(
                      label: labelController.text,
                      hour: selectedTime.hour,
                      minute: selectedTime.minute,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: const Text('Simpan Jadwal'),
                ),
              ],
            );
          },
        );
      },
    );
    labelController.dispose();
  }
}
