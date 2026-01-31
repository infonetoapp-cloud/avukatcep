import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// PIN Güvenlik Servisi
/// Uygulama kilidi için PIN yönetimi
class SecurityService {
  static const String _pinKey = 'app_pin';
  static const String _pinEnabledKey = 'pin_enabled';
  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _lastUnlockKey = 'last_unlock';
  static const String _failedAttemptsKey = 'failed_attempts';

  final FlutterSecureStorage _storage;

  SecurityService() : _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // ============ PIN YÖNETİMİ ============

  /// PIN ayarlandı mı?
  Future<bool> isPinSet() async {
    try {
      final pin = await _storage.read(key: _pinKey);
      return pin != null && pin.isNotEmpty;
    } catch (e) {
      debugPrint('PIN kontrol hatası: $e');
      return false;
    }
  }

  /// PIN kilidi aktif mi?
  Future<bool> isPinEnabled() async {
    try {
      final enabled = await _storage.read(key: _pinEnabledKey);
      return enabled == 'true';
    } catch (e) {
      return false;
    }
  }

  /// PIN ayarla
  Future<bool> setPin(String pin) async {
    if (pin.length < 4 || pin.length > 6) {
      return false;
    }

    try {
      // PIN'i hash'le (basit güvenlik)
      final hashedPin = _hashPin(pin);
      await _storage.write(key: _pinKey, value: hashedPin);
      await _storage.write(key: _pinEnabledKey, value: 'true');
      await _resetFailedAttempts();
      return true;
    } catch (e) {
      debugPrint('PIN kaydetme hatası: $e');
      return false;
    }
  }

  /// PIN doğrula
  Future<bool> verifyPin(String pin) async {
    try {
      final storedPin = await _storage.read(key: _pinKey);
      if (storedPin == null) return false;

      final hashedPin = _hashPin(pin);
      final isValid = storedPin == hashedPin;

      if (isValid) {
        await _resetFailedAttempts();
        await _updateLastUnlock();
      } else {
        await _incrementFailedAttempts();
      }

      return isValid;
    } catch (e) {
      debugPrint('PIN doğrulama hatası: $e');
      return false;
    }
  }

  /// PIN'i kaldır
  Future<bool> removePin() async {
    try {
      await _storage.delete(key: _pinKey);
      await _storage.write(key: _pinEnabledKey, value: 'false');
      await _resetFailedAttempts();
      return true;
    } catch (e) {
      debugPrint('PIN silme hatası: $e');
      return false;
    }
  }

  /// PIN'i değiştir
  Future<bool> changePin(String oldPin, String newPin) async {
    final isValid = await verifyPin(oldPin);
    if (!isValid) return false;

    return await setPin(newPin);
  }

  // ============ KİLİT DURUMU ============

  /// Uygulama kilitli mi?
  Future<bool> isLocked() async {
    final enabled = await isPinEnabled();
    if (!enabled) return false;

    final pinSet = await isPinSet();
    if (!pinSet) return false;

    // Son unlock zamanını kontrol et (5 dakika sonra tekrar kitlene)
    final lastUnlock = await _getLastUnlock();
    if (lastUnlock == null) return true;

    final now = DateTime.now();
    final difference = now.difference(lastUnlock);
    
    // 5 dakika sonra tekrar kilitle
    return difference.inMinutes >= 5;
  }

  /// Kilidi aç
  Future<void> unlock() async {
    await _updateLastUnlock();
  }

  // ============ BAŞARISIZ DENEMELER ============

  /// Başarısız deneme sayısı
  Future<int> getFailedAttempts() async {
    try {
      final attempts = await _storage.read(key: _failedAttemptsKey);
      return int.tryParse(attempts ?? '0') ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Çok fazla başarısız deneme var mı? (5 deneme sonrası kilitle)
  Future<bool> isTooManyAttempts() async {
    final attempts = await getFailedAttempts();
    return attempts >= 5;
  }

  /// Kalan deneme sayısı
  Future<int> getRemainingAttempts() async {
    final attempts = await getFailedAttempts();
    return (5 - attempts).clamp(0, 5);
  }

  // ============ BİYOMETRİK ============

  /// Biyometrik aktif mi?
  Future<bool> isBiometricEnabled() async {
    try {
      final enabled = await _storage.read(key: _biometricEnabledKey);
      return enabled == 'true';
    } catch (e) {
      return false;
    }
  }

  /// Biyometrik durumu değiştir
  Future<void> setBiometricEnabled(bool enabled) async {
    try {
      await _storage.write(key: _biometricEnabledKey, value: enabled.toString());
    } catch (e) {
      debugPrint('Biyometrik ayar hatası: $e');
    }
  }

  // ============ PRIVATE HELPERS ============

  /// Basit PIN hash (production'da daha güçlü hash kullanılmalı)
  String _hashPin(String pin) {
    // Basit XOR hash - production'da bcrypt veya argon2 kullanılmalı
    int hash = 0;
    for (int i = 0; i < pin.length; i++) {
      hash = ((hash << 5) - hash) + pin.codeUnitAt(i);
      hash = hash & 0xFFFFFFFF; // 32-bit integer
    }
    return hash.toRadixString(16);
  }

  Future<void> _incrementFailedAttempts() async {
    final current = await getFailedAttempts();
    await _storage.write(key: _failedAttemptsKey, value: (current + 1).toString());
  }

  Future<void> _resetFailedAttempts() async {
    await _storage.write(key: _failedAttemptsKey, value: '0');
  }

  Future<DateTime?> _getLastUnlock() async {
    try {
      final timestamp = await _storage.read(key: _lastUnlockKey);
      if (timestamp == null) return null;
      return DateTime.tryParse(timestamp);
    } catch (e) {
      return null;
    }
  }

  Future<void> _updateLastUnlock() async {
    await _storage.write(key: _lastUnlockKey, value: DateTime.now().toIso8601String());
  }

  /// Tüm güvenlik verilerini sil (reset)
  Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      debugPrint('Güvenlik verileri silme hatası: $e');
    }
  }
}

/// SecurityService Provider
final securityServiceProvider = Provider<SecurityService>((ref) {
  return SecurityService();
});

/// PIN durumu
final isPinEnabledProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(securityServiceProvider);
  return service.isPinEnabled();
});

/// Kilit durumu
final isLockedProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(securityServiceProvider);
  return service.isLocked();
});
