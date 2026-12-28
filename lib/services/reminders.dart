// تنبيهات الهاتف: ثلاثة على الأكثر في اليوم، حتى والتطبيق مغلق.
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class Reminder {
  const Reminder(this.at, this.title, this.body);
  final DateTime at;
  final String title;
  final String body;
}

abstract class Reminders {
  /// يطلب الإذن ويرجع هل وافق الشخص.
  Future<bool> askPermission();

  /// يستبدل كل التنبيهات المجدولة بهذه القائمة.
  Future<void> replaceAll(List<Reminder> list);
}

class PhoneReminders implements Reminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _start() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_rope'),
    ),
  );

  @override
  Future<bool> askPermission() async {
    await _start();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> replaceAll(List<Reminder> list) async {
    await _start();
    await _plugin.cancelAllPendingNotifications();
    for (final (i, r) in list.indexed) {
      await _plugin.zonedSchedule(
        id: i,
        title: r.title,
        body: r.body,
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        // توقيت تقريبي يكفي، ولا يحتاج إذن المنبّه الدقيق.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'day',
            'متابعة اليوم',
            channelDescription: 'ثلاثة تنبيهات على الأكثر في اليوم',
          ),
        ),
      );
    }
  }
}
