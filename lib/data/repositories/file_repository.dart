import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database.dart';

/// File Repository - Dosya (Dava) CRUD işlemleri
class FileRepository {
  final AppDatabase _db;

  FileRepository(this._db);

  // ============ CREATE ============

  /// Yeni dosya oluştur
  Future<int> createFile({
    required String fileNumber,
    required String clientName,
    String? courtName,
    String? opposingParty,
    String? description,
    String? colorTag,
  }) async {
    return await _db.createFile(FilesCompanion(
      fileNumber: Value(fileNumber),
      clientName: Value(clientName),
      courtName: Value(courtName),
      opposingParty: Value(opposingParty),
      description: Value(description),
      colorTag: Value(colorTag),
      status: const Value(FileStatus.active),
      createdAt: Value(DateTime.now()),
    ));
  }

  // ============ READ ============

  /// Tüm aktif dosyaları getir
  Future<List<File>> getActiveFiles() => _db.getActiveFiles();

  /// Tek dosya getir
  Future<File?> getFileById(int id) async {
    final query = _db.select(_db.files)..where((f) => f.id.equals(id));
    final results = await query.get();
    return results.isNotEmpty ? results.first : null;
  }

  /// Dosya numarasına göre ara
  Future<List<File>> searchByFileNumber(String query) async {
    final searchQuery = _db.select(_db.files)
      ..where((f) => f.fileNumber.contains(query))
      ..orderBy([(f) => OrderingTerm.desc(f.createdAt)]);
    return searchQuery.get();
  }

  /// Müvekkil adına göre ara
  Future<List<File>> searchByClientName(String query) async {
    final searchQuery = _db.select(_db.files)
      ..where((f) => f.clientName.contains(query))
      ..orderBy([(f) => OrderingTerm.desc(f.createdAt)]);
    return searchQuery.get();
  }

  /// Genel arama (dosya no, müvekkil, karşı taraf)
  Future<List<File>> search(String query) async {
    final searchQuery = _db.select(_db.files)
      ..where((f) => 
        f.fileNumber.contains(query) |
        f.clientName.contains(query) |
        f.opposingParty.contains(query))
      ..orderBy([(f) => OrderingTerm.desc(f.createdAt)]);
    return searchQuery.get();
  }

  /// Kapatılmış dosyaları getir
  Future<List<File>> getClosedFiles() async {
    final query = _db.select(_db.files)
      ..where((f) => f.status.equalsValue(FileStatus.closed))
      ..orderBy([(f) => OrderingTerm.desc(f.updatedAt)]);
    return query.get();
  }

  /// Arşivlenmiş dosyaları getir
  Future<List<File>> getArchivedFiles() async {
    final query = _db.select(_db.files)
      ..where((f) => f.status.equalsValue(FileStatus.archived))
      ..orderBy([(f) => OrderingTerm.desc(f.updatedAt)]);
    return query.get();
  }

  /// Dosyaya ait aktif görev sayısını getir
  Future<int> getActiveTaskCount(int fileId) async {
    final query = _db.select(_db.tasks)
      ..where((t) => 
        t.fileId.equals(fileId) & 
        t.status.equalsValue(TaskStatus.active));
    final tasks = await query.get();
    return tasks.length;
  }

  // ============ UPDATE ============

  /// Dosyayı güncelle
  Future<bool> updateFile({
    required int id,
    String? fileNumber,
    String? clientName,
    String? courtName,
    String? opposingParty,
    String? description,
    String? colorTag,
  }) async {
    final query = _db.update(_db.files)..where((f) => f.id.equals(id));
    
    final companion = FilesCompanion(
      fileNumber: fileNumber != null ? Value(fileNumber) : const Value.absent(),
      clientName: clientName != null ? Value(clientName) : const Value.absent(),
      courtName: courtName != null ? Value(courtName) : const Value.absent(),
      opposingParty: opposingParty != null ? Value(opposingParty) : const Value.absent(),
      description: description != null ? Value(description) : const Value.absent(),
      colorTag: colorTag != null ? Value(colorTag) : const Value.absent(),
      updatedAt: Value(DateTime.now()),
    );
    
    final rowsAffected = await query.write(companion);
    return rowsAffected > 0;
  }

  /// Dosyayı kapat
  Future<bool> closeFile(int id) async {
    final query = _db.update(_db.files)..where((f) => f.id.equals(id));
    final rowsAffected = await query.write(FilesCompanion(
      status: const Value(FileStatus.closed),
      updatedAt: Value(DateTime.now()),
    ));
    return rowsAffected > 0;
  }

  /// Dosyayı arşivle
  Future<bool> archiveFile(int id) async {
    final query = _db.update(_db.files)..where((f) => f.id.equals(id));
    final rowsAffected = await query.write(FilesCompanion(
      status: const Value(FileStatus.archived),
      updatedAt: Value(DateTime.now()),
    ));
    return rowsAffected > 0;
  }

  /// Dosyayı tekrar aktif yap
  Future<bool> reactivateFile(int id) async {
    final query = _db.update(_db.files)..where((f) => f.id.equals(id));
    final rowsAffected = await query.write(FilesCompanion(
      status: const Value(FileStatus.active),
      updatedAt: Value(DateTime.now()),
    ));
    return rowsAffected > 0;
  }

  // ============ DELETE ============

  /// Dosyayı kalıcı olarak sil
  Future<bool> deleteFile(int id) async {
    // Önce ilişkili görevleri kontrol et
    final taskCount = await getActiveTaskCount(id);
    if (taskCount > 0) {
      throw Exception('Dosyaya bağlı $taskCount aktif görev var. Önce görevleri tamamlayın veya silin.');
    }
    
    final query = _db.delete(_db.files)..where((f) => f.id.equals(id));
    final rowsAffected = await query.go();
    return rowsAffected > 0;
  }

  // ============ STATISTICS ============

  /// Dosya istatistikleri
  Future<FileStats> getFileStats() async {
    final allFiles = await _db.select(_db.files).get();
    
    int active = 0;
    int closed = 0;
    int archived = 0;
    
    for (final file in allFiles) {
      switch (file.status) {
        case FileStatus.active:
          active++;
          break;
        case FileStatus.closed:
          closed++;
          break;
        case FileStatus.archived:
          archived++;
          break;
      }
    }
    
    return FileStats(
      total: allFiles.length,
      active: active,
      closed: closed,
      archived: archived,
    );
  }

  // ============ STREAMS ============

  /// Aktif dosyaları dinle (reaktif)
  Stream<List<File>> watchActiveFiles() {
    final query = _db.select(_db.files)
      ..where((f) => f.status.equalsValue(FileStatus.active))
      ..orderBy([(f) => OrderingTerm.desc(f.createdAt)]);
    return query.watch();
  }

  /// Tek dosyayı dinle
  Stream<File?> watchFile(int id) {
    final query = _db.select(_db.files)..where((f) => f.id.equals(id));
    return query.watchSingleOrNull();
  }

  /// Dosya istatistiklerini dinle
  Stream<FileStats> watchFileStats() {
    return _db.select(_db.files).watch().map((files) {
      int active = 0;
      int closed = 0;
      int archived = 0;
      
      for (final file in files) {
        switch (file.status) {
          case FileStatus.active:
            active++;
            break;
          case FileStatus.closed:
            closed++;
            break;
          case FileStatus.archived:
            archived++;
            break;
        }
      }
      
      return FileStats(
        total: files.length,
        active: active,
        closed: closed,
        archived: archived,
      );
    });
  }
}

/// Dosya istatistikleri
class FileStats {
  final int total;
  final int active;
  final int closed;
  final int archived;

  FileStats({
    required this.total,
    required this.active,
    required this.closed,
    required this.archived,
  });
}

/// FileRepository Provider
final fileRepositoryProvider = Provider<FileRepository>((ref) {
  return FileRepository(AppDatabase.instance);
});
