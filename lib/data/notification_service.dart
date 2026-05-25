import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../data/prayer_service.dart';

class NotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    if (kIsWeb) return;
    try {
      tz.initializeTimeZones();
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      final String timeZoneName = timezoneInfo.identifier;
      tz.setLocalLocation(tz.getLocation(timeZoneName));

      const initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initializationSettingsDarwin = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );
      
      // initialize() uses the named parameter 'settings' in flutter_local_notifications v21.x
      await _notifications.initialize(
        settings: initializationSettings,
      );

      await checkAndRequestPermission();
    } catch (e) {
      debugPrint('Notification scheduling failed: $e');
    }
  }

  static Future<bool> checkAndRequestPermission() async {
    if (kIsWeb) return false;
    try {
      // Direct permission check via permission_handler
      final status = await Permission.notification.status;
      if (status.isGranted) {
        return true;
      }
      
      final result = await Permission.notification.request();
      if (result.isGranted) {
        await _notifications
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.requestExactAlarmsPermission();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error checking notification permissions: $e");
      return false;
    }
  }

  static Future<void> schedulePrayerNotifications(
    PrayerData data, 
    Position position, 
    Map<String, bool> settings, 
    int offsetMinutes,
  ) async {
    if (kIsWeb) return;
    try {
      await _notifications.cancelAll();

      final coordinates = Coordinates(position.latitude, position.longitude);
      final params = CalculationMethod.muslim_world_league.getParameters();
      params.madhab = Madhab.shafi;

      int id = 0;
      // Loop over the next 7 days to schedule daily recurring prayer times completely offline!
      for (int i = 0; i < 7; i++) {
        final targetDate = DateTime.now().add(Duration(days: i));
        final dateComponents = DateComponents.from(targetDate);
        final prayerTimes = PrayerTimes(coordinates, dateComponents, params);

        final prayers = {
          'Subhi': prayerTimes.fajr,
          'Dhuhr': prayerTimes.dhuhr,
          'Asr': prayerTimes.asr,
          'Maghrib': prayerTimes.maghrib,
          'Isha': prayerTimes.isha,
        };

        for (var entry in prayers.entries) {
          if (settings[entry.key] == true) {
            // Apply the custom alarm reminder offset in minutes!
            final scheduledDate = entry.value.subtract(Duration(minutes: offsetMinutes));
            
            // Schedule only if the calculated reminder time is in the future
            if (scheduledDate.isAfter(DateTime.now())) {
              String prayerNameMalayalam = "";
              switch (entry.key) {
                case 'Subhi':
                  prayerNameMalayalam = "സുബ്ഹി";
                  break;
                case 'Dhuhr':
                  prayerNameMalayalam = scheduledDate.weekday == DateTime.friday ? "ജുമുഅ" : "ളുഹർ";
                  break;
                case 'Asr':
                  prayerNameMalayalam = "അസർ";
                  break;
                case 'Maghrib':
                  prayerNameMalayalam = "മഗ്‌രിബ്";
                  break;
                case 'Isha':
                  prayerNameMalayalam = "ഇശാ";
                  break;
                default:
                  prayerNameMalayalam = entry.key;
              }

              // Custom notification wording depending on if we are alerting at exact time or pre-alarm offset!
              final String title = offsetMinutes == 0 ? 'നിസ്കാര സമയം' : 'അലാറം ഓർമ്മപ്പെടുത്തൽ';
              final String body = offsetMinutes == 0
                  ? '$prayerNameMalayalam നിസ്കാരത്തിനുള്ള സമയമായിരിക്കുന്നു.'
                  : '$prayerNameMalayalam നിസ്കാരത്തിന് $offsetMinutes മിനിറ്റ് ബാക്കിയുണ്ട്.';

              // Attempt exact scheduling (exactAllowWhileIdle), with a graceful fallback to
              // inexact scheduling (inexactAllowWhileIdle) if the OS restricts exact alarm permissions.
              try {
                await _notifications.zonedSchedule(
                  id: id,
                  title: title,
                  body: body,
                  scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
                  notificationDetails: const NotificationDetails(
                    android: AndroidNotificationDetails(
                      'prayer_reminders',
                      'Prayer Reminders',
                      importance: Importance.max,
                      priority: Priority.high,
                    ),
                    iOS: DarwinNotificationDetails(),
                  ),
                  androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
                );
              } catch (e) {
                debugPrint("Exact alarm permission not granted, falling back to inexact scheduling: $e");
                await _notifications.zonedSchedule(
                  id: id,
                  title: title,
                  body: body,
                  scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
                  notificationDetails: const NotificationDetails(
                    android: AndroidNotificationDetails(
                      'prayer_reminders',
                      'Prayer Reminders',
                      importance: Importance.max,
                      priority: Priority.high,
                    ),
                    iOS: DarwinNotificationDetails(),
                  ),
                  androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
                );
              }
            }
          }
          id++;
        }
      }
    } catch (e) {
      debugPrint('Failed to schedule notifications: $e');
    }
  }
}
