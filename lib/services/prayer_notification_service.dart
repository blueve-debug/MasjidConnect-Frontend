import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/masjid_model.dart';

class PrayerNotificationService {
  PrayerNotificationService._();
  static final PrayerNotificationService instance =
      PrayerNotificationService._();

  static const _prefEnabled = 'prayer_adhan_enabled';
  static const _channelId = 'masjidconnect_adhan_v1';
  static const _channelName = 'Namaz Adhan Alerts';
  static const _channelDesc =
      '5-time daily prayer notifications with Allahu Akbar Adhan tune';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _enabled = true;

  bool get enabled => _enabled;

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      _configureLocalTimezone();

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      );

      await _plugin.initialize(settings);

      final androidImpl = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidImpl?.requestNotificationsPermission();
      await androidImpl?.requestExactAlarmsPermission();
      await androidImpl?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDesc,
          importance: Importance.max,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('adhan'),
          enableVibration: true,
        ),
      );

      final prefs = await SharedPreferences.getInstance();
      _enabled = prefs.getBool(_prefEnabled) ?? true;
      _initialized = true;
    } catch (e) {
      debugPrint('PrayerNotificationService init error: $e');
    }
  }

  void _configureLocalTimezone() {
    final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
    for (final loc in tz.timeZoneDatabase.locations.values) {
      if (loc.currentTimeZone.offset == offsetMs) {
        tz.setLocalLocation(loc);
        return;
      }
    }
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
  }

  NotificationDetails _adhanDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('adhan'),
        enableVibration: true,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  Future<void> setEnabled(
    bool value, {
    List<PrayerTimeItem>? prayerTimes,
    String? masjidName,
  }) async {
    _enabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefEnabled, value);
    if (!value) {
      await cancelAllPrayers();
    } else if (prayerTimes != null && prayerTimes.isNotEmpty) {
      await scheduleDailyPrayerNotifications(
        prayerTimes,
        masjidName: masjidName,
      );
    }
  }

  Future<void> cancelAllPrayers() async {
    if (kIsWeb) return;
    for (int id = 1001; id <= 1005; id++) {
      await _plugin.cancel(id);
    }
  }

  Future<void> scheduleDailyPrayerNotifications(
    List<PrayerTimeItem> prayers, {
    String? masjidName,
  }) async {
    if (kIsWeb || !_enabled) return;
    if (!_initialized) await init();
    if (!_initialized) return;

    await cancelAllPrayers();
    final now = tz.TZDateTime.now(tz.local);
    final place = (masjidName != null && masjidName.trim().isNotEmpty)
        ? masjidName.trim()
        : 'your Masjid';

    for (int i = 0; i < prayers.length && i < 5; i++) {
      final p = prayers[i];
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        p.h,
        p.m,
      );
      if (scheduled.isBefore(now)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }

      try {
        await _plugin.zonedSchedule(
          1001 + i,
          'Allahu Akbar — ${p.name} Time',
          'It is time for ${p.name} (${p.time}) at $place. Hayya \'alas-Salah!',
          scheduled,
          _adhanDetails(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (e) {
        debugPrint('Failed to schedule ${p.name}: $e');
      }
    }
  }

  Future<void> testAdhanNotification({String? masjidName}) async {
    if (kIsWeb) return;
    if (!_initialized) await init();
    if (!_initialized) return;
    final place = (masjidName != null && masjidName.trim().isNotEmpty)
        ? masjidName.trim()
        : 'MasjidConnect';
    await _plugin.show(
      1099,
      'Allahu Akbar — Adhan Alert Active',
      '5-time daily Namaz notifications are active for $place.',
      _adhanDetails(),
    );
  }
}
