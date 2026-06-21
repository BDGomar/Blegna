import 'package:consultation_medicale/models/rendez_vous.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    _initialized = true;
  }

  Future<void> programmerRappelRdv(RendezVous rdv) async {
    if (rdv.dateHeure.isBefore(DateTime.now())) return;

    final rappel = rdv.dateHeure.subtract(const Duration(minutes: 30));
    if (rappel.isBefore(DateTime.now())) return;

    await _plugin.zonedSchedule(
      rdv.id.hashCode,
      'Rappel consultation',
      '${rdv.patientNom} — ${rdv.motif} dans 30 min',
      tz.TZDateTime.from(rappel, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'rdv_channel',
          'Rendez-vous médicaux',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
