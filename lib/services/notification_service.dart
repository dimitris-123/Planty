import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sqflite/sqflite.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _android = AndroidFlutterLocalNotificationsPlugin();
  static const _details = AndroidNotificationDetails(
    'watering',
    'Watering reminders',
    importance: Importance.high,
  );
  bool _initialized = false;
  Future<void>? _pending;

  Future<void> sync(Database db, {bool requestPermission = false}) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return Future.value();
    }
    // Read committed state in order, even when settings and Diary write together.
    final next = (_pending ?? Future<void>.value()).then((_) async {
      try {
        await _sync(db, requestPermission);
      } catch (error) {
        // A platform failure must never roll back or hide a saved Diary entry.
        debugPrint('Watering notifications unavailable: $error');
      }
    });
    _pending = next;
    return next.whenComplete(() {
      if (identical(_pending, next)) _pending = null;
    });
  }

  Future<void> _sync(Database db, bool requestPermission) async {
    if (!_initialized) {
      _initialized = await _android.initialize(
        settings: const AndroidInitializationSettings('ic_watering'),
      );
      if (!_initialized) return;
      await _android.createNotificationChannel(
        const AndroidNotificationChannel(
          'watering',
          'Watering reminders',
          importance: Importance.high,
        ),
      );
    }
    final rows = await db.rawQuery(
      '''
      SELECT t.id, t.scheduled_at, p.name
      FROM care_tasks t JOIN plants p ON p.id = t.plant_id
      WHERE t.type = 'watering' AND t.completed_at IS NULL AND t.scheduled_at > ?
        AND p.reminder_enabled = 1
        AND COALESCE((SELECT watering_reminders FROM settings WHERE id = 1), 1) = 1
    ''',
      [DateTime.now().microsecondsSinceEpoch],
    );
    final desired = {for (final row in rows) row['id'] as int: row};
    var allowed = false;
    if (desired.isNotEmpty) {
      allowed =
          await _android.areNotificationsEnabled() == true ||
          (requestPermission &&
              await _android.requestNotificationsPermission() == true);
      if (allowed) {
        allowed =
            await _android.canScheduleExactNotifications() == true ||
            (requestPermission &&
                await _android.requestExactAlarmsPermission() == true);
      }
    }
    for (final old in await _android.pendingNotificationRequests()) {
      if (old.payload?.startsWith('watering:') != true) continue;
      final row = desired[old.id];
      if (allowed &&
          row != null &&
          old.payload == 'watering:${row['scheduled_at']}' &&
          old.body == 'Water ${row['name']}') {
        desired.remove(old.id);
      } else {
        await _android.cancel(id: old.id);
      }
    }
    if (!allowed) return;
    for (final entry in desired.entries) {
      final stamp = entry.value['scheduled_at'] as int;
      final date = DateTime.fromMicrosecondsSinceEpoch(stamp, isUtc: true);
      if (!date.isAfter(DateTime.now())) continue;
      await _android.zonedSchedule(
        id: entry.key,
        title: 'Watering reminder',
        body: 'Water ${entry.value['name']}',
        scheduledDate: tz.TZDateTime.from(date, tz.UTC),
        payload: 'watering:$stamp',
        notificationDetails: _details,
        scheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }
}
