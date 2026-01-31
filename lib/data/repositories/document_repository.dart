import 'dart:io' as io;
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import '../database/database.dart';

/// Document Repository - Belge CRUD işlemleri
class DocumentRepository {
  final AppDatabase _db;

  DocumentRepository(this._db);

  // ============ CREATE ============

  /// Yeni belge oluştur
  Future<int> createDocument({
    required int fileId,
    required String name,
    required String filePath,
    String? thumbnailPath,
    String? ocrText,
    int? fileSize,
    String? mimeType,
  }) async {
    return await _db.createDocument(DocumentsCompanion(
      fileId: Value(fileId),
      name: Value(name),
      filePath: Value(filePath),
      thumbnailPath: Value(thumbnailPath),
      ocrText: Value(ocrText),
      ocrCompleted: Value(ocrText != null && ocrText.isNotEmpty),
      fileSize: Value(fileSize),
      mimeType: Value(mimeType),
      createdAt: Value(DateTime.now()),
    ));
  }

  // ============ READ ============

  /// Dosyaya ait belgeleri getir
  Future<List<Document>> getDocumentsForFile(int fileId) {
    return _db.getDocumentsForFile(fileId);
  }

  /// Tek belge getir
  Future<Document?> getDocumentById(int id) async {
    final query = _db.select(_db.documents)..where((d) => d.id.equals(id));
    final results = await query.get();
    return results.isNotEmpty ? results.first : null;
  }

  /// OCR metni ile belge ara
  Future<List<Document>> searchByOcrText(String query) {
    return _db.searchDocuments(query);
  }

  /// Tüm belgeleri getir
  Future<List<Document>> getAllDocuments() async {
    final query = _db.select(_db.documents)
      ..orderBy([(d) => OrderingTerm.desc(d.createdAt)]);
    return query.get();
  }

  /// OCR tamamlanmamış belgeleri getir
  Future<List<Document>> getPendingOcrDocuments() async {
    final query = _db.select(_db.documents)
      ..where((d) => d.ocrCompleted.equals(false))
      ..orderBy([(d) => OrderingTerm.asc(d.createdAt)]);
    return query.get();
  }

  // ============ UPDATE ============

  /// OCR sonucunu güncelle
  Future<int> updateOcrResult(int documentId, String ocrText) {
    return _db.updateDocumentOcr(documentId, ocrText);
  }

  /// Belge adını güncelle
  Future<bool> updateDocumentName(int documentId, String name) async {
    final query = _db.update(_db.documents)..where((d) => d.id.equals(documentId));
    final rowsAffected = await query.write(DocumentsCompanion(
      name: Value(name),
    ));
    return rowsAffected > 0;
  }

  // ============ DELETE ============

  /// Belgeyi sil (dosyayı da sil)
  Future<bool> deleteDocument(int documentId) async {
    final document = await getDocumentById(documentId);
    if (document == null) return false;

    // Dosyayı sil
    try {
      final file = io.File(document.filePath);
      if (await file.exists()) {
        await file.delete();
      }
      
      // Thumbnail varsa onu da sil
      if (document.thumbnailPath != null) {
        final thumbnail = io.File(document.thumbnailPath!);
        if (await thumbnail.exists()) {
          await thumbnail.delete();
        }
      }
    } catch (e) {
      // Dosya silme hatası - devam et
    }

    // Veritabanından sil
    final query = _db.delete(_db.documents)..where((d) => d.id.equals(documentId));
    final rowsAffected = await query.go();
    return rowsAffected > 0;
  }

  /// Dosyaya ait tüm belgeleri sil
  Future<int> deleteDocumentsForFile(int fileId) async {
    final documents = await getDocumentsForFile(fileId);
    
    for (final doc in documents) {
      await deleteDocument(doc.id);
    }
    
    return documents.length;
  }

  // ============ STATISTICS ============

  /// Belge istatistikleri
  Future<DocumentStats> getDocumentStats() async {
    final allDocs = await getAllDocuments();
    
    int totalSize = 0;
    int ocrCompleted = 0;
    
    for (final doc in allDocs) {
      totalSize += doc.fileSize ?? 0;
      if (doc.ocrCompleted) ocrCompleted++;
    }
    
    return DocumentStats(
      total: allDocs.length,
      ocrCompleted: ocrCompleted,
      ocrPending: allDocs.length - ocrCompleted,
      totalSizeBytes: totalSize,
    );
  }

  // ============ STREAMS ============

  /// Dosyaya ait belgeleri dinle
  Stream<List<Document>> watchDocumentsForFile(int fileId) {
    final query = _db.select(_db.documents)
      ..where((d) => d.fileId.equals(fileId))
      ..orderBy([(d) => OrderingTerm.desc(d.createdAt)]);
    return query.watch();
  }

  // ============ HELPERS ============

  /// Dosya uzantısından MIME type belirle
  static String getMimeType(String filePath) {
    final ext = p.extension(filePath).toLowerCase();
    switch (ext) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.gif':
        return 'image/gif';
      case '.pdf':
        return 'application/pdf';
      case '.doc':
        return 'application/msword';
      case '.docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      default:
        return 'application/octet-stream';
    }
  }
}

/// Belge istatistikleri
class DocumentStats {
  final int total;
  final int ocrCompleted;
  final int ocrPending;
  final int totalSizeBytes;

  DocumentStats({
    required this.total,
    required this.ocrCompleted,
    required this.ocrPending,
    required this.totalSizeBytes,
  });

  /// Toplam boyut (formatlanmış)
  String get totalSizeFormatted {
    if (totalSizeBytes < 1024) {
      return '$totalSizeBytes B';
    } else if (totalSizeBytes < 1024 * 1024) {
      return '${(totalSizeBytes / 1024).toStringAsFixed(1)} KB';
    } else if (totalSizeBytes < 1024 * 1024 * 1024) {
      return '${(totalSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(totalSizeBytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }
}

/// DocumentRepository Provider
final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return DocumentRepository(AppDatabase.instance);
});
