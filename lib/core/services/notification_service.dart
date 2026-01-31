import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../../data/database/database.dart';
import '../../data/repositories/task_repository.dart';

/// Agresif hatırlatma servisi
/// "Tamamlamadan susmaz" konseptine göre çalışır
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  
  bool _isInitialized = false;
  Timer? _aggressiveReminderTimer;

  /// Servisi başlat
  Future<void> init() async {
    if (_isInitialized) return;

    // Timezone verilerini yükle
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Android için bildirim izni iste
    await _requestPermissions();

    _isInitialized = true;
  }

  /// Bildirim izinlerini iste
  Future<void> _requestPermissions() async {
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    if (android != null) {
      await android.requestNotificationsPermission();
    }
  }

  /// Bildirime tıklandığında
  void _onNotificationTapped(NotificationResponse response) {
    // TODO: Göreve yönlendir
    debugPrint('Notification tapped: ${response.payload}');
  }

  // ============ AGGRESSIVE REMINDER SYSTEM ============

  /// Agresif hatırlatma sistemini başlat
  /// Gecikmiş ve bugün biten görevler için sürekli hatırlatma yapar
  Future<void> startAggressiveReminders(TaskRepository repository) async {
    // Her 30 dakikada bir kontrol et
    _aggressiveReminderTimer?.cancel();
    _aggressiveReminderTimer = Timer.periodic(
      const Duration(minutes: 30),
      (_) => _checkAndNotify(repository),
    );

    // İlk kontrolü hemen yap
    await _checkAndNotify(repository);
  }

  /// Kontrol et ve bildir
  Future<void> _checkAndNotify(TaskRepository repository) async {
    final overdueTasks = await repository.getOverdueTasks();
    final todayTasks = await repository.getTodayTasks();

    // Gecikmiş görevler için agresif bildirim
    for (final task in overdueTasks) {
      await _showOverdueNotification(task);
    }

    // Bugün biten görevler için uyarı
    for (final task in todayTasks) {
      await _showTodayNotification(task);
    }
  }

  /// Gecikmiş görev bildirimi - Agresif mod
  Future<void> _showOverdueNotification(Task task) async {
    final daysOverdue = DateTime.now().difference(task.dueDate).inDays;
    
    // Aciliyet seviyesine göre bildirim tonu
    final urgencyLevel = _getUrgencyLevel(daysOverdue);
    
    await _notifications.show(
      task.id * 1000, // Unique ID
      '🚨 GECİKMİŞ SÜRE! ($daysOverdue gün)',
      task.description,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'overdue_tasks',
          'Gecikmiş Görevler',
          channelDescription: 'Süresi geçmiş görevler için agresif hatırlatmalar',
          importance: Importance.max,
          priority: Priority.max,
          ticker: 'Gecikmiş süre!',
          color: const Color(0xFFEF4444),
          colorized: true,
          ongoing: urgencyLevel >= 2, // Ciddi gecikmede kalıcı bildirim
          autoCancel: false,
          playSound: true,
          enableVibration: true,
          vibrationPattern: _getVibrationPattern(urgencyLevel),
          styleInformation: BigTextStyleInformation(
            '${task.description}\n\n⚠️ Bu görev $daysOverdue gündür gecikmiş!\nHemen tamamlayın!',
            contentTitle: '🚨 GECİKMİŞ SÜRE!',
            summaryText: '$daysOverdue gün gecikmiş',
          ),
          actions: [
            const AndroidNotificationAction(
              'complete',
              'Tamamla',
              showsUserInterface: true,
            ),
            const AndroidNotificationAction(
              'snooze',
              '1 saat ertele',
            ),
          ],
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.timeSensitive,
          threadIdentifier: 'overdue_tasks',
        ),
      ),
      payload: 'task:${task.id}',
    );
  }

  /// Bugün biten görev bildirimi
  Future<void> _showTodayNotification(Task task) async {
    final now = DateTime.now();
    final hoursLeft = task.dueDate.difference(now).inHours;
    
    await _notifications.show(
      task.id * 1000 + 1,
      '⏰ BUGÜN SON GÜN!',
      task.description,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'today_tasks',
          'Bugün Biten Görevler',
          channelDescription: 'Bugün süresi dolan görevler',
          importance: Importance.high,
          priority: Priority.high,
          color: const Color(0xFFF59E0B),
          colorized: true,
          styleInformation: BigTextStyleInformation(
            '${task.description}\n\n${hoursLeft > 0 ? '⏳ $hoursLeft saat kaldı!' : '⚠️ Süre doldu!'}',
            contentTitle: '⏰ BUGÜN SON GÜN!',
          ),
          actions: [
            const AndroidNotificationAction(
              'complete',
              'Tamamla',
              showsUserInterface: true,
            ),
          ],
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          interruptionLevel: InterruptionLevel.active,
        ),
      ),
      payload: 'task:${task.id}',
    );
  }

  // ============ SCHEDULED NOTIFICATIONS ============

  /// Görev için hatırlatma planla
  Future<void> scheduleTaskReminder(Task task) async {
    if (!_isInitialized) await init();

    // Mevcut bildirimleri iptal et
    await cancelTaskNotifications(task.id);

    // Sabah hatırlatması (günlük)
    if (task.dailyReminder) {
      await _scheduleDailyReminder(task);
    }

    // Son gün hatırlatması
    await _scheduleDueDateReminder(task);

    // Son gün öncesi hatırlatmalar
    await _schedulePreDueDateReminders(task);
  }

  /// Günlük sabah hatırlatması
  Future<void> _scheduleDailyReminder(Task task) async {
    final reminderHour = task.reminderTime ~/ 60;
    final reminderMinute = task.reminderTime % 60;

    // Yarından başlayarak son güne kadar
    DateTime scheduleDate = DateTime.now().add(const Duration(days: 1));
    scheduleDate = DateTime(
      scheduleDate.year,
      scheduleDate.month,
      scheduleDate.day,
      reminderHour,
      reminderMinute,
    );

    final daysUntilDue = task.dueDate.difference(DateTime.now()).inDays;
    
    for (int i = 0; i < daysUntilDue && i < 30; i++) { // Max 30 gün
      final notifyDate = scheduleDate.add(Duration(days: i));
      
      if (notifyDate.isBefore(task.dueDate)) {
        await _notifications.zonedSchedule(
          task.id * 100 + i,
          _getDailyReminderTitle(task, daysUntilDue - i),
          task.description,
          tz.TZDateTime.from(notifyDate, tz.local),
          NotificationDetails(
            android: AndroidNotificationDetails(
              'daily_reminders',
              'Günlük Hatırlatmalar',
              channelDescription: 'Her gün sabah yapılan hatırlatmalar',
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
            ),
            iOS: const DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
          payload: 'task:${task.id}',
        );
      }
    }
  }

  /// Son gün hatırlatması
  Future<void> _scheduleDueDateReminder(Task task) async {
    final dueDate = DateTime(
      task.dueDate.year,
      task.dueDate.month,
      task.dueDate.day,
      9, 0, // Sabah 9:00
    );

    if (dueDate.isAfter(DateTime.now())) {
      await _notifications.zonedSchedule(
        task.id * 10 + 1,
        '🚨 BUGÜN SON GÜN!',
        '${task.description}\n\nBu görevi bugün tamamlamalısınız!',
        tz.TZDateTime.from(dueDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'due_date',
            'Son Gün Hatırlatmaları',
            channelDescription: 'Süresi dolan görevler için hatırlatmalar',
            importance: Importance.max,
            priority: Priority.max,
          ),
          iOS: DarwinNotificationDetails(
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'task:${task.id}',
      );
    }
  }

  /// Son gün öncesi hatırlatmalar
  Future<void> _schedulePreDueDateReminders(Task task) async {
    final daysUntilDue = task.dueDate.difference(DateTime.now()).inDays;

    // 3 gün kala
    if (daysUntilDue > 3) {
      final threeDay = task.dueDate.subtract(const Duration(days: 3));
      await _scheduleReminder(
        task,
        threeDay,
        '3 gün kaldı!',
        task.id * 10 + 2,
      );
    }

    // 1 gün kala
    if (daysUntilDue > 1) {
      final oneDay = task.dueDate.subtract(const Duration(days: 1));
      await _scheduleReminder(
        task,
        oneDay,
        '⚠️ YARIN SON GÜN!',
        task.id * 10 + 3,
      );
    }
  }

  Future<void> _scheduleReminder(Task task, DateTime date, String title, int id) async {
    final scheduleDate = DateTime(date.year, date.month, date.day, 9, 0);
    
    if (scheduleDate.isAfter(DateTime.now())) {
      await _notifications.zonedSchedule(
        id,
        title,
        task.description,
        tz.TZDateTime.from(scheduleDate, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'task_reminders',
            'Görev Hatırlatmaları',
            channelDescription: 'Yaklaşan görevler için hatırlatmalar',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        payload: 'task:${task.id}',
      );
    }
  }

  /// Görev bildirimlerini iptal et
  Future<void> cancelTaskNotifications(int taskId) async {
    // Tüm olası bildirimleri iptal et
    for (int i = 0; i < 50; i++) {
      await _notifications.cancel(taskId * 100 + i);
    }
    await _notifications.cancel(taskId * 10 + 1);
    await _notifications.cancel(taskId * 10 + 2);
    await _notifications.cancel(taskId * 10 + 3);
    await _notifications.cancel(taskId * 1000);
    await _notifications.cancel(taskId * 1000 + 1);
  }

  /// Tüm bildirimleri iptal et
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // ============ HELPERS ============

  /// Gecikme gününe göre aciliyet seviyesi
  int _getUrgencyLevel(int daysOverdue) {
    if (daysOverdue >= 7) return 3; // Kritik
    if (daysOverdue >= 3) return 2; // Ciddi
    if (daysOverdue >= 1) return 1; // Uyarı
    return 0; // Normal
  }

  /// Aciliyet seviyesine göre titreşim paterni
  Int64List _getVibrationPattern(int level) {
    switch (level) {
      case 3: // Kritik - uzun ve yoğun
        return Int64List.fromList([0, 500, 200, 500, 200, 500]);
      case 2: // Ciddi
        return Int64List.fromList([0, 400, 200, 400]);
      case 1: // Uyarı
        return Int64List.fromList([0, 300, 200, 300]);
      default:
        return Int64List.fromList([0, 200]);
    }
  }

  /// Kalan güne göre günlük hatırlatma başlığı
  String _getDailyReminderTitle(Task task, int daysLeft) {
    if (daysLeft <= 0) return '🚨 GECİKMİŞ SÜRE!';
    if (daysLeft == 1) return '⚠️ YARIN SON GÜN!';
    if (daysLeft <= 3) return '⏰ $daysLeft gün kaldı!';
    return '📅 $daysLeft gün kaldı';
  }

  /// Servisi kapat
  void dispose() {
    _aggressiveReminderTimer?.cancel();
  }
}

/// NotificationService Provider
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// Bildirim servisini başlat
final initNotificationServiceProvider = FutureProvider<void>((ref) async {
  final service = ref.watch(notificationServiceProvider);
  await service.init();
  
  final repository = ref.watch(taskRepositoryProvider);
  await service.startAggressiveReminders(repository);
});
