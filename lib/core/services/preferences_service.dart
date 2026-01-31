import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Uygulama Tercihleri Servisi
/// Kullanıcı ayarlarını SharedPreferences'ta saklar
class PreferencesService {
  static const String _themeModeKey = 'theme_mode';
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _dailyReminderTimeKey = 'daily_reminder_time';
  static const String _urgentDaysKey = 'urgent_days';
  static const String _lastBackupKey = 'last_backup';
  static const String _autoBackupKey = 'auto_backup';
  static const String _firstLaunchKey = 'first_launch';
  static const String _onboardingCompletedKey = 'onboarding_completed';

  SharedPreferences? _prefs;

  /// SharedPreferences'ı başlat
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Tercihler yüklendi mi?
  bool get isInitialized => _prefs != null;

  // ============ TEMA AYARLARI ============

  /// Tema modu: 'light', 'dark', 'system'
  Future<String> getThemeMode() async {
    await init();
    return _prefs?.getString(_themeModeKey) ?? 'system';
  }

  Future<void> setThemeMode(String mode) async {
    await init();
    await _prefs?.setString(_themeModeKey, mode);
  }

  // ============ BİLDİRİM AYARLARI ============

  /// Bildirimler aktif mi?
  Future<bool> getNotificationsEnabled() async {
    await init();
    return _prefs?.getBool(_notificationsEnabledKey) ?? true;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await init();
    await _prefs?.setBool(_notificationsEnabledKey, enabled);
  }

  /// Günlük hatırlatma saati (dakika olarak, örn: 540 = 09:00)
  Future<int> getDailyReminderTime() async {
    await init();
    return _prefs?.getInt(_dailyReminderTimeKey) ?? 540; // 09:00
  }

  Future<void> setDailyReminderTime(int minutes) async {
    await init();
    await _prefs?.setInt(_dailyReminderTimeKey, minutes);
  }

  /// Acil görev günü (kaç gün kala acil sayılsın)
  Future<int> getUrgentDays() async {
    await init();
    return _prefs?.getInt(_urgentDaysKey) ?? 3;
  }

  Future<void> setUrgentDays(int days) async {
    await init();
    await _prefs?.setInt(_urgentDaysKey, days);
  }

  // ============ YEDEKLEME AYARLARI ============

  /// Son yedekleme tarihi
  Future<DateTime?> getLastBackup() async {
    await init();
    final timestamp = _prefs?.getString(_lastBackupKey);
    return timestamp != null ? DateTime.tryParse(timestamp) : null;
  }

  Future<void> setLastBackup(DateTime date) async {
    await init();
    await _prefs?.setString(_lastBackupKey, date.toIso8601String());
  }

  /// Otomatik yedekleme aktif mi?
  Future<bool> getAutoBackup() async {
    await init();
    return _prefs?.getBool(_autoBackupKey) ?? false;
  }

  Future<void> setAutoBackup(bool enabled) async {
    await init();
    await _prefs?.setBool(_autoBackupKey, enabled);
  }

  // ============ İLK KULLANIM ============

  /// İlk açılış mı?
  Future<bool> isFirstLaunch() async {
    await init();
    return _prefs?.getBool(_firstLaunchKey) ?? true;
  }

  Future<void> setFirstLaunchCompleted() async {
    await init();
    await _prefs?.setBool(_firstLaunchKey, false);
  }

  /// Onboarding tamamlandı mı?
  Future<bool> isOnboardingCompleted() async {
    await init();
    return _prefs?.getBool(_onboardingCompletedKey) ?? false;
  }

  Future<void> setOnboardingCompleted() async {
    await init();
    await _prefs?.setBool(_onboardingCompletedKey, true);
  }

  // ============ YARDIMCI METODLAR ============

  /// Tüm tercihleri sıfırla
  Future<void> clearAll() async {
    await init();
    await _prefs?.clear();
  }

  /// Belirli bir anahtarı sil
  Future<void> remove(String key) async {
    await init();
    await _prefs?.remove(key);
  }
}

/// PreferencesService Provider
final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  return PreferencesService();
});

/// Tema modu state
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, String>((ref) {
  final prefs = ref.watch(preferencesServiceProvider);
  return ThemeModeNotifier(prefs);
});

class ThemeModeNotifier extends StateNotifier<String> {
  final PreferencesService _prefs;

  ThemeModeNotifier(this._prefs) : super('system') {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      state = await _prefs.getThemeMode();
    } catch (e) {
      debugPrint('Tema yükleme hatası: $e');
    }
  }

  Future<void> setTheme(String mode) async {
    await _prefs.setThemeMode(mode);
    state = mode;
  }
}

/// Bildirim durumu
final notificationsEnabledProvider = FutureProvider<bool>((ref) async {
  final prefs = ref.watch(preferencesServiceProvider);
  return prefs.getNotificationsEnabled();
});
