import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/murajaah_schedule.dart';
import '../services/local_notification_service.dart';

@immutable
class ReminderState {
  const ReminderState({
    required this.schedules,
    required this.notificationsGranted,
    required this.exactAlarmGranted,
    required this.isLoaded,
  });

  final List<MurajaahSchedule> schedules;
  final bool notificationsGranted;
  final bool exactAlarmGranted;
  final bool isLoaded;

  factory ReminderState.initial() {
    return ReminderState(
      schedules: MurajaahSchedule.defaultSchedules(),
      notificationsGranted: false,
      exactAlarmGranted: false,
      isLoaded: false,
    );
  }

  ReminderState copyWith({
    List<MurajaahSchedule>? schedules,
    bool? notificationsGranted,
    bool? exactAlarmGranted,
    bool? isLoaded,
  }) {
    return ReminderState(
      schedules: schedules ?? this.schedules,
      notificationsGranted: notificationsGranted ?? this.notificationsGranted,
      exactAlarmGranted: exactAlarmGranted ?? this.exactAlarmGranted,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }
}

final reminderProvider = NotifierProvider<ReminderNotifier, ReminderState>(
  ReminderNotifier.new,
);

class ReminderNotifier extends Notifier<ReminderState> {
  static const String _storageKey = 'hafidz_ceria_reminders_v3';

  @override
  ReminderState build() {
    unawaited(_loadAndCheckPermissions());
    return ReminderState.initial();
  }

  Future<void> _loadAndCheckPermissions() async {
    final service = LocalNotificationService.instance;
    final perm = await service.checkPermissions();
    List<MurajaahSchedule> loaded = MurajaahSchedule.defaultSchedules();

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        loaded = decoded
            .map((e) => MurajaahSchedule.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}

    state = state.copyWith(
      schedules: loaded,
      notificationsGranted: perm.notificationsGranted,
      exactAlarmGranted: perm.exactAlarmGranted,
      isLoaded: true,
    );

    if (perm.notificationsGranted) {
      await service.syncAllSchedules(loaded);
    }
  }

  Future<void> _persistAndSync(List<MurajaahSchedule> schedules) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(schedules.map((s) => s.toJson()).toList());
      await prefs.setString(_storageKey, encoded);
    } catch (_) {}
    await LocalNotificationService.instance.syncAllSchedules(schedules);
  }

  Future<bool> requestNotificationPermission() async {
    final granted = await LocalNotificationService.instance
        .requestNotificationPermission();
    final perm = await LocalNotificationService.instance.checkPermissions();
    state = state.copyWith(
      notificationsGranted: granted || perm.notificationsGranted,
      exactAlarmGranted: perm.exactAlarmGranted,
    );
    if (state.notificationsGranted) {
      await LocalNotificationService.instance.syncAllSchedules(state.schedules);
    }
    return state.notificationsGranted;
  }

  Future<bool> requestExactAlarmPermission() async {
    await LocalNotificationService.instance.requestExactAlarmPermission();
    final perm = await LocalNotificationService.instance.checkPermissions();
    state = state.copyWith(
      notificationsGranted: perm.notificationsGranted,
      exactAlarmGranted: perm.exactAlarmGranted,
    );
    if (state.notificationsGranted) {
      await LocalNotificationService.instance.syncAllSchedules(state.schedules);
    }
    return state.exactAlarmGranted;
  }

  Future<bool> toggleSchedule(int id, bool enabled) async {
    if (enabled && !state.notificationsGranted) {
      final ok = await requestNotificationPermission();
      if (!ok) return false;
    }

    final updated = state.schedules
        .map((s) => s.id == id ? s.copyWith(isEnabled: enabled) : s)
        .toList();
    state = state.copyWith(schedules: updated);
    await _persistAndSync(updated);
    return true;
  }

  Future<void> updateScheduleTime(int id, int hour, int minute) async {
    final updated = state.schedules.map((s) {
      if (s.id != id) return s;
      return s.copyWith(
        hour: hour,
        minute: minute,
        cheerMessage: MurajaahSchedule.defaultCheerForHour(hour),
      );
    }).toList();
    state = state.copyWith(schedules: updated);
    await _persistAndSync(updated);
  }

  Future<bool> addCustomSchedule({
    required String label,
    required int hour,
    required int minute,
  }) async {
    if (!state.notificationsGranted) {
      await requestNotificationPermission();
    }
    final nextId =
        state.schedules.fold<int>(200, (m, s) => s.id > m ? s.id : m) + 1;
    final cleanLabel = label.trim().isEmpty ? 'Jadwal Murajaah' : label.trim();
    final created = MurajaahSchedule(
      id: nextId,
      label: cleanLabel,
      hour: hour,
      minute: minute,
      isEnabled: state.notificationsGranted,
      cheerMessage: MurajaahSchedule.defaultCheerForHour(hour),
    );
    final updated = [...state.schedules, created];
    state = state.copyWith(schedules: updated);
    await _persistAndSync(updated);
    return state.notificationsGranted;
  }

  Future<void> deleteSchedule(int id) async {
    try {
      await LocalNotificationService.instance.syncAllSchedules(
        state.schedules
            .map((s) => s.id == id ? s.copyWith(isEnabled: false) : s)
            .toList(),
      );
    } catch (_) {}
    final updated = state.schedules.where((s) => s.id != id).toList();
    state = state.copyWith(schedules: updated);
    await _persistAndSync(updated);
  }

  Future<bool> sendInstantTestNotification(String childNickname) async {
    final ok = await LocalNotificationService.instance
        .showTestCheerNotification(childNickname: childNickname);
    final perm = await LocalNotificationService.instance.checkPermissions();
    state = state.copyWith(
      notificationsGranted: perm.notificationsGranted || ok,
      exactAlarmGranted: perm.exactAlarmGranted,
    );
    return ok;
  }
}
