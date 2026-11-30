import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../domain/murajaah_schedule.dart';

/// Status izin notifikasi pada perangkat (khususnya Android 13/14 seperti Oppo Reno 12 5G).
@immutable
class NotificationPermissionStatus {
  const NotificationPermissionStatus({
    required this.notificationsGranted,
    required this.exactAlarmGranted,
  });

  final bool notificationsGranted;
  final bool exactAlarmGranted;
}

/// Layanan notifikasi lokal terjadwal Pengingat Murajaah Ceria berbasis
/// `flutter_local_notifications` + `timezone` (offline-first & test-safe).
class LocalNotificationService {
  LocalNotificationService._();
  static final LocalNotificationService instance = LocalNotificationService._();

  static const String _channelId = 'murajaah_ceria_channel_v1';
  static const String _channelName = 'Pengingat Murajaah Ceria';
  static const String _channelDesc =
      'Sapaan harian ceria dari Sahabat Hafidz untuk mengingatkan waktu murajaah ananda.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> ensureInitialized() async {
    if (_initialized) return;
    _configureLocalTimeZone();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const linuxInit = LinuxInitializationSettings(
      defaultActionName: 'Buka HafidzCeria',
    );
    const windowsInit = WindowsInitializationSettings(
      appName: 'HafidzCeria',
      appUserModelId: 'com.tahfidzceria.tahfidz_ceria',
      guid: '8f4c1a71-6d40-4d3f-9d1a-510d7d810a21',
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
      linux: linuxInit,
      windows: windowsInit,
    );

    try {
      await _plugin.initialize(settings: initSettings);
      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidImpl?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDesc,
          importance: Importance.max,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('ceria_notif'),
          enableVibration: true,
        ),
      );
      _initialized = true;
    } on MissingPluginException {
      // Aman saat dijalankan di dalam headless flutter test.
      _initialized = true;
    } catch (_) {
      _initialized = true;
    }
  }

  void _configureLocalTimeZone() {
    tz_data.initializeTimeZones();
    final offsetHours = DateTime.now().timeZoneOffset.inHours;
    String zoneName = 'Asia/Jakarta';
    if (offsetHours == 8) {
      zoneName = 'Asia/Makassar';
    } else if (offsetHours == 9) {
      zoneName = 'Asia/Jayapura';
    } else if (offsetHours != 7) {
      zoneName = 'UTC';
    }
    try {
      tz.setLocalLocation(tz.getLocation(zoneName));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
  }

  NotificationDetails _buildDetails() {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('ceria_notif'),
      enableVibration: true,
      category: AndroidNotificationCategory.reminder,
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    return const NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );
  }

  /// Mengecek status izin notifikasi & exact alarm pada Android 13/14.
  Future<NotificationPermissionStatus> checkPermissions() async {
    await ensureInitialized();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final notif = await androidImpl?.areNotificationsEnabled() ?? false;
        final exact =
            await androidImpl?.canScheduleExactNotifications() ?? false;
        return NotificationPermissionStatus(
          notificationsGranted: notif,
          exactAlarmGranted: exact,
        );
      }
      return const NotificationPermissionStatus(
        notificationsGranted: true,
        exactAlarmGranted: true,
      );
    } on MissingPluginException {
      return const NotificationPermissionStatus(
        notificationsGranted: true,
        exactAlarmGranted: true,
      );
    } catch (_) {
      return const NotificationPermissionStatus(
        notificationsGranted: false,
        exactAlarmGranted: false,
      );
    }
  }

  /// Meminta izin runtime notifikasi (Android 13+ POST_NOTIFICATIONS & iOS).
  Future<bool> requestNotificationPermission() async {
    await ensureInitialized();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final granted = await androidImpl?.requestNotificationsPermission();
        return granted ?? false;
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosImpl = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final granted = await iosImpl?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      return true;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Meminta izin jadwal alarm presisi (Android 14+ SCHEDULE_EXACT_ALARM).
  Future<bool> requestExactAlarmPermission() async {
    await ensureInitialized();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final granted = await androidImpl?.requestExactAlarmsPermission();
        return granted ?? false;
      }
      return true;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Mengirim notifikasi uji coba instan agar orang tua/anak dapat langsung
  /// melihat tampilan sapaan ceria di layar Oppo Reno 12 5G.
  Future<bool> showTestCheerNotification({required String childNickname}) async {
    final allowed = await requestNotificationPermission();
    if (!allowed) return false;

    try {
      await _plugin.show(
        id: 999,
        title: 'Sahabat Hafidz Menyapa, $childNickname! 🌟',
        body:
            'Assalamu\'alaikum! Yuk murajaah 5 menit bersama Al-Qur\'an supaya Api Semangatmu makin terang!',
        notificationDetails: _buildDetails(),
        payload: '/mushaf',
      );
      return true;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Menjadwalkan ulang seluruh jadwal aktif secara harian (dengan fallback aman
  /// dari exactAllowWhileIdle ke inexactAllowWhileIdle jika izin exact belum aktif).
  Future<void> syncAllSchedules(List<MurajaahSchedule> schedules) async {
    await ensureInitialized();
    final perm = await checkPermissions();

    for (final item in schedules) {
      try {
        await _plugin.cancel(id: item.id);
      } catch (_) {}

      if (!item.isEnabled || !perm.notificationsGranted) {
        continue;
      }

      final nextTime = _nextInstanceOfTime(item.hour, item.minute);
      final preferredMode = perm.exactAlarmGranted
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

      try {
        await _plugin.zonedSchedule(
          id: item.id,
          title: 'Saatnya Murajaah Ceria! ✨ (${item.label})',
          body: item.cheerMessage,
          scheduledDate: nextTime,
          notificationDetails: _buildDetails(),
          androidScheduleMode: preferredMode,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: '/mushaf',
        );
      } on PlatformException {
        // Fallback aman jika perangkat menolak exact alarm
        try {
          await _plugin.zonedSchedule(
            id: item.id,
            title: 'Saatnya Murajaah Ceria! ✨ (${item.label})',
            body: item.cheerMessage,
            scheduledDate: nextTime,
            notificationDetails: _buildDetails(),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.time,
            payload: '/mushaf',
          );
        } catch (_) {}
      } on MissingPluginException {
        // Aman pada widget test.
      } catch (_) {}
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
