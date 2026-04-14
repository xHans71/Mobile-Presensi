import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:workmanager/workmanager.dart';
import 'dart:io';

// ─── WorkManager Callback (Top-level, wajib di luar class) ──────────────────
/// Dipanggil oleh WorkManager dari background/terminated state.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName == NotificationService.taskRescheduleNotif) {
      // Re-schedule notifikasi saat WorkManager bangunkan app
      await NotificationService.init();
      // Tugas ini hanya memastikan channel & timezone siap;
      // scheduling ulang dilakukan oleh NotificationProvider saat app dibuka.
    }
    return Future.value(true);
  });
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String taskRescheduleNotif = 'reschedule_notifications';

  // Nama channel Android yang digunakan
  static const String _reminderChannelId = 'attendance_reminder_channel';
  static const String _instantChannelId = 'attendance_instant_channel';

  /// Inisialisasi plugin + WorkManager. Dipanggil sekali dari main().
  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings =
        InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notif ditekan (navigasi, dll.)
      },
    );

    // Buat channel notifikasi secara eksplisit
    if (Platform.isAndroid) {
      final androidPlugin =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      // Channel untuk reminder terjadwal (prioritas tinggi)
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          _reminderChannelId,
          'Pengingat Absensi',
          description: 'Pengingat Check-in dan Check-out harian',
          importance: Importance.high,
          enableVibration: true,
          playSound: true,
        ),
      );

      // Channel untuk notifikasi instant/info
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          _instantChannelId,
          'Info Absensi',
          description: 'Informasi dan konfirmasi tindakan absensi',
          importance: Importance.defaultImportance,
        ),
      );
    }
  }

  /// Inisialisasi WorkManager — panggil sekali dari main().
  static Future<void> initWorkManager() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );

    // Daftarkan periodic task sebagai "rescue scheduler" tiap 15 menit
    // (interval minimum WorkManager di Android)
    await Workmanager().registerPeriodicTask(
      'attendance_rescue_scheduler',
      taskRescheduleNotif,
      frequency: const Duration(hours: 1),
      constraints: Constraints(
        networkType: NetworkType.notRequired,
        requiresBatteryNotLow: false,
      ),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  }

  /// Meminta izin notifikasi dan alarm (Dipanggil saat dibutuhkan/di setting)
  static Future<bool> requestFullPermissions() async {
    final notifStatus = await Permission.notification.request();

    if (Platform.isAndroid) {
      final androidPlugin =
          _notificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestExactAlarmsPermission();
    }

    return notifStatus.isGranted;
  }

  /// Cek apakah optimasi baterai diabaikan (untuk background task stabil)
  static Future<bool> isBatteryOptimizationIgnored() async {
    if (Platform.isAndroid) {
      return await Permission.ignoreBatteryOptimizations.isGranted;
    }
    return true;
  }

  /// Buka pengaturan optimasi baterai agar user bisa menonaktifkannya
  static Future<void> requestIgnoreBatteryOptimization() async {
    if (Platform.isAndroid) {
      await Permission.ignoreBatteryOptimizations.request();
    }
  }

  /// Tampilkan notifikasi instan (tidak terjadwal)
  static Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        _instantChannelId,
        'Info Absensi',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    );
    await _notificationsPlugin.show(id, title, body, details);
  }

  /// Jadwalkan notifikasi harian berulang pada jam & menit tertentu
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    try {
      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        _nextInstanceOfTime(hour, minute),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _reminderChannelId,
            'Pengingat Absensi',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      // Fallback: inexact alarm jika exact alarm permission belum diberikan
      try {
        await _notificationsPlugin.zonedSchedule(
          id,
          title,
          body,
          _nextInstanceOfTime(hour, minute),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              _reminderChannelId,
              'Pengingat Absensi',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } catch (e2) {
        // Log saja jika benar-benar gagal
        // ignore: avoid_print
        print('Schedule notification failed: $e2');
      }
    }
  }

  static Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  static tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
