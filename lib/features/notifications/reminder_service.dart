import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../breeding/breeding_repository.dart';

/// Local breeding reminders. Spark has no server push without Cloud Functions,
/// so each owner's phone schedules its own reminders from the shared plans.
class ReminderService {
  ReminderService._();

  static final instance = ReminderService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    final info = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(info.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  /// Replaces all scheduled reminders with the ones for [plans] (kind name to plan).
  Future<void> reschedule(
    Map<String, BreedingPlan> plans,
    String Function(String kind) body,
  ) async {
    try {
      await _init();
      await _plugin.cancelAll();
      var id = 0;
      for (final entry in plans.entries) {
        for (final date in reminderDates(entry.value, DateTime.now())) {
          await _plugin.zonedSchedule(
            id: id++,
            scheduledDate: tz.TZDateTime.from(date, tz.local),
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                'breeding',
                'Breeding reminders',
                importance: Importance.high,
                priority: Priority.high,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            title: entry.key,
            body: body(entry.key),
          );
        }
      }
    } catch (e) {
      debugPrint('Scheduling reminders failed: $e');
    }
  }
}
