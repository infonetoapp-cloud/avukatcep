/// Uygulama Sabitleri
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Avukat';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String themeKey = 'theme_mode';
  static const String pinKey = 'app_pin';
  static const String biometricKey = 'biometric_enabled';
  static const String notificationKey = 'notifications_enabled';
  static const String firstLaunchKey = 'first_launch';

  // Database
  static const String dbName = 'avukat_db';
  static const int dbVersion = 1;

  // Notification Channels
  static const String taskChannelId = 'task_notifications';
  static const String taskChannelName = 'Görev Bildirimleri';
  static const String taskChannelDesc = 'Süre takip bildirimleri';

  static const String urgentChannelId = 'urgent_notifications';
  static const String urgentChannelName = 'Acil Bildirimler';
  static const String urgentChannelDesc = 'Son gün ve süresi geçen görevler';

  // Default Values
  static const int defaultReminderHour = 9;
  static const int defaultReminderMinute = 0;

  // Süre Türleri (Gün cinsinden)
  static const Map<String, int> durationPresets = {
    'istinaf': 14,        // 2 hafta
    'temyiz': 30,         // 1 ay
    'cevap': 14,          // 2 hafta
    'itiraz': 7,          // 1 hafta
    'bilirkisi': 14,      // 2 hafta
    'arabuluculuk': 21,   // 3 hafta
  };

  // UETS vs Fiziki Tebligat
  static const int uetsStartOffset = 1;     // Ertesi gün
  static const int physicalStartOffset = 7; // 7 gün sonra
}
