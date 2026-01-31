import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'preferences_service.dart';

/// Yedekleme Servisi
/// SQLite veritabanını yerel olarak yedekler ve geri yükler
class BackupService {
  static const String _dbName = 'avukat.sqlite';
  static const String _backupPrefix = 'avukat_backup_';
  static const String _backupExtension = '.db';

  final PreferencesService _prefs;

  BackupService(this._prefs);

  /// Veritabanı dosya yolu
  Future<String> _getDatabasePath() async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, _dbName);
  }

  /// Yedekleme klasörü
  Future<io.Directory> _getBackupDirectory() async {
    final dir = await getApplicationDocumentsDirectory();
    final backupDir = io.Directory(p.join(dir.path, 'backups'));
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    return backupDir;
  }

  /// Yedekleme dosya adı oluştur
  String _generateBackupFileName() {
    final now = DateTime.now();
    final timestamp = '${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}';
    return '$_backupPrefix$timestamp$_backupExtension';
  }

  // ============ YEDEKLEME ============

  /// Veritabanını yedekle
  Future<BackupResult> createBackup() async {
    try {
      final dbPath = await _getDatabasePath();
      final dbFile = io.File(dbPath);

      if (!await dbFile.exists()) {
        return BackupResult.error('Veritabanı bulunamadı');
      }

      final backupDir = await _getBackupDirectory();
      final backupFileName = _generateBackupFileName();
      final backupPath = p.join(backupDir.path, backupFileName);

      // Veritabanını kopyala
      await dbFile.copy(backupPath);

      // Son yedekleme tarihini kaydet
      await _prefs.setLastBackup(DateTime.now());

      final backupFile = io.File(backupPath);
      final size = await backupFile.length();

      return BackupResult.success(
        path: backupPath,
        fileName: backupFileName,
        size: size,
        date: DateTime.now(),
      );
    } catch (e) {
      debugPrint('Yedekleme hatası: $e');
      return BackupResult.error('Yedekleme başarısız: $e');
    }
  }

  /// Yedeklemeyi paylaş
  Future<bool> shareBackup(String backupPath) async {
    try {
      final file = io.File(backupPath);
      if (!await file.exists()) {
        return false;
      }

      await Share.shareXFiles(
        [XFile(backupPath)],
        subject: 'Avukat Uygulama Yedeği',
        text: 'Avukat uygulama veritabanı yedeği',
      );
      return true;
    } catch (e) {
      debugPrint('Yedek paylaşma hatası: $e');
      return false;
    }
  }

  // ============ GERİ YÜKLEME ============

  /// Yedekten geri yükle (dosya seç)
  Future<RestoreResult> restoreFromPicker() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return RestoreResult.cancelled();
      }

      final filePath = result.files.first.path;
      if (filePath == null) {
        return RestoreResult.error('Dosya yolu alınamadı');
      }

      return await restoreFromFile(filePath);
    } catch (e) {
      debugPrint('Geri yükleme hatası: $e');
      return RestoreResult.error('Geri yükleme başarısız: $e');
    }
  }

  /// Belirli bir dosyadan geri yükle
  Future<RestoreResult> restoreFromFile(String backupPath) async {
    try {
      final backupFile = io.File(backupPath);
      if (!await backupFile.exists()) {
        return RestoreResult.error('Yedek dosyası bulunamadı');
      }

      // Yedek dosyasını kontrol et
      final size = await backupFile.length();
      if (size < 100) {
        return RestoreResult.error('Geçersiz yedek dosyası');
      }

      final dbPath = await _getDatabasePath();
      final dbFile = io.File(dbPath);

      // Mevcut veritabanını yedekle (güvenlik için)
      if (await dbFile.exists()) {
        final tempBackup = '$dbPath.temp';
        await dbFile.copy(tempBackup);
      }

      // Yedekten geri yükle
      await backupFile.copy(dbPath);

      return RestoreResult.success(
        date: DateTime.now(),
        size: size,
      );
    } catch (e) {
      debugPrint('Geri yükleme hatası: $e');
      return RestoreResult.error('Geri yükleme başarısız: $e');
    }
  }

  // ============ YEDEK LİSTESİ ============

  /// Mevcut yedekleri listele
  Future<List<BackupInfo>> listBackups() async {
    try {
      final backupDir = await _getBackupDirectory();
      final files = await backupDir.list().toList();
      
      final backups = <BackupInfo>[];
      
      for (final entity in files) {
        if (entity is io.File && entity.path.endsWith(_backupExtension)) {
          final stat = await entity.stat();
          final fileName = p.basename(entity.path);
          
          backups.add(BackupInfo(
            path: entity.path,
            fileName: fileName,
            size: stat.size,
            date: stat.modified,
          ));
        }
      }

      // Tarihe göre sırala (en yeni önce)
      backups.sort((a, b) => b.date.compareTo(a.date));
      
      return backups;
    } catch (e) {
      debugPrint('Yedek listeleme hatası: $e');
      return [];
    }
  }

  /// Yedek sil
  Future<bool> deleteBackup(String backupPath) async {
    try {
      final file = io.File(backupPath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Yedek silme hatası: $e');
      return false;
    }
  }

  /// Eski yedekleri temizle (son 5 yedeği tut)
  Future<int> cleanupOldBackups({int keepCount = 5}) async {
    try {
      final backups = await listBackups();
      if (backups.length <= keepCount) return 0;

      int deletedCount = 0;
      for (int i = keepCount; i < backups.length; i++) {
        if (await deleteBackup(backups[i].path)) {
          deletedCount++;
        }
      }
      return deletedCount;
    } catch (e) {
      debugPrint('Yedek temizleme hatası: $e');
      return 0;
    }
  }

  /// Son yedekleme tarihi
  Future<DateTime?> getLastBackupDate() async {
    return _prefs.getLastBackup();
  }
}

/// Yedekleme sonucu
class BackupResult {
  final bool isSuccess;
  final String? path;
  final String? fileName;
  final int? size;
  final DateTime? date;
  final String? error;

  BackupResult._({
    required this.isSuccess,
    this.path,
    this.fileName,
    this.size,
    this.date,
    this.error,
  });

  factory BackupResult.success({
    required String path,
    required String fileName,
    required int size,
    required DateTime date,
  }) {
    return BackupResult._(
      isSuccess: true,
      path: path,
      fileName: fileName,
      size: size,
      date: date,
    );
  }

  factory BackupResult.error(String error) {
    return BackupResult._(
      isSuccess: false,
      error: error,
    );
  }
}

/// Geri yükleme sonucu
class RestoreResult {
  final bool isSuccess;
  final bool isCancelled;
  final DateTime? date;
  final int? size;
  final String? error;

  RestoreResult._({
    required this.isSuccess,
    this.isCancelled = false,
    this.date,
    this.size,
    this.error,
  });

  factory RestoreResult.success({
    required DateTime date,
    required int size,
  }) {
    return RestoreResult._(
      isSuccess: true,
      date: date,
      size: size,
    );
  }

  factory RestoreResult.error(String error) {
    return RestoreResult._(
      isSuccess: false,
      error: error,
    );
  }

  factory RestoreResult.cancelled() {
    return RestoreResult._(
      isSuccess: false,
      isCancelled: true,
    );
  }
}

/// Yedek bilgisi
class BackupInfo {
  final String path;
  final String fileName;
  final int size;
  final DateTime date;

  BackupInfo({
    required this.path,
    required this.fileName,
    required this.size,
    required this.date,
  });

  String get formattedSize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String get formattedDate {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}

/// BackupService Provider
final backupServiceProvider = Provider<BackupService>((ref) {
  final prefs = ref.watch(preferencesServiceProvider);
  return BackupService(prefs);
});

/// Yedek listesi
final backupListProvider = FutureProvider<List<BackupInfo>>((ref) async {
  final service = ref.watch(backupServiceProvider);
  return service.listBackups();
});

/// Son yedekleme tarihi
final lastBackupDateProvider = FutureProvider<DateTime?>((ref) async {
  final service = ref.watch(backupServiceProvider);
  return service.getLastBackupDate();
});
