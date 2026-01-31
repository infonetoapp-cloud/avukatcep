import 'dart:io' as io;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/services/ocr_service.dart';
import '../../data/database/database.dart';
import '../../data/repositories/document_repository.dart';

part 'document_providers.g.dart';

// ============ DOCUMENT LIST PROVIDERS ============

/// Dosyaya ait belgeler
@riverpod
Future<List<Document>> documentsForFile(Ref ref, int fileId) async {
  final repository = ref.watch(documentRepositoryProvider);
  return repository.getDocumentsForFile(fileId);
}

/// Dosyaya ait belgeleri dinle (stream)
@riverpod
Stream<List<Document>> documentsForFileStream(Ref ref, int fileId) {
  final repository = ref.watch(documentRepositoryProvider);
  return repository.watchDocumentsForFile(fileId);
}

/// Tüm belgeler
@riverpod
Future<List<Document>> allDocuments(Ref ref) async {
  final repository = ref.watch(documentRepositoryProvider);
  return repository.getAllDocuments();
}

/// OCR bekleyen belgeler
@riverpod
Future<List<Document>> pendingOcrDocuments(Ref ref) async {
  final repository = ref.watch(documentRepositoryProvider);
  return repository.getPendingOcrDocuments();
}

/// Belge istatistikleri
@riverpod
Future<DocumentStats> documentStats(Ref ref) async {
  final repository = ref.watch(documentRepositoryProvider);
  return repository.getDocumentStats();
}

// ============ SINGLE DOCUMENT PROVIDERS ============

/// Tek belge getir
@riverpod
Future<Document?> documentById(Ref ref, int id) async {
  final repository = ref.watch(documentRepositoryProvider);
  return repository.getDocumentById(id);
}

// ============ DOCUMENT ACTIONS ============

/// Belge sil
@riverpod
Future<bool> deleteDocument(Ref ref, int documentId) async {
  final repository = ref.read(documentRepositoryProvider);
  final result = await repository.deleteDocument(documentId);
  if (result) {
    ref.invalidate(allDocumentsProvider);
    ref.invalidate(documentStatsProvider);
  }
  return result;
}

// ============ OCR STATE ============

/// OCR tarama durumu
enum OcrScanState {
  idle,
  scanning,
  processing,
  success,
  error,
}

/// OCR tarama sonucu state
class OcrScanResult {
  final OcrScanState state;
  final OcrResult? result;
  final String? error;
  final double progress;

  const OcrScanResult({
    this.state = OcrScanState.idle,
    this.result,
    this.error,
    this.progress = 0.0,
  });

  OcrScanResult copyWith({
    OcrScanState? state,
    OcrResult? result,
    String? error,
    double? progress,
  }) {
    return OcrScanResult(
      state: state ?? this.state,
      result: result ?? this.result,
      error: error,
      progress: progress ?? this.progress,
    );
  }

  bool get isIdle => state == OcrScanState.idle;
  bool get isScanning => state == OcrScanState.scanning;
  bool get isProcessing => state == OcrScanState.processing;
  bool get isSuccess => state == OcrScanState.success;
  bool get isError => state == OcrScanState.error;
  bool get isBusy => isScanning || isProcessing;
}

/// OCR Controller
@riverpod
class OcrController extends _$OcrController {
  @override
  OcrScanResult build() {
    return const OcrScanResult();
  }

  /// Kameradan tara
  Future<OcrResult?> scanFromCamera() async {
    state = state.copyWith(state: OcrScanState.scanning);
    
    try {
      final ocrService = ref.read(ocrServiceProvider);
      final result = await ocrService.scanFromCamera();
      
      if (result == null) {
        state = state.copyWith(state: OcrScanState.idle);
        return null;
      }
      
      state = state.copyWith(
        state: OcrScanState.processing,
        progress: 0.5,
      );
      
      if (result.isSuccess) {
        state = state.copyWith(
          state: OcrScanState.success,
          result: result,
          progress: 1.0,
        );
      } else {
        state = state.copyWith(
          state: OcrScanState.error,
          error: result.error,
        );
      }
      
      return result;
    } catch (e) {
      state = state.copyWith(
        state: OcrScanState.error,
        error: e.toString(),
      );
      return null;
    }
  }

  /// Galeriden tara
  Future<OcrResult?> scanFromGallery() async {
    state = state.copyWith(state: OcrScanState.scanning);
    
    try {
      final ocrService = ref.read(ocrServiceProvider);
      final result = await ocrService.scanFromGallery();
      
      if (result == null) {
        state = state.copyWith(state: OcrScanState.idle);
        return null;
      }
      
      state = state.copyWith(
        state: OcrScanState.processing,
        progress: 0.5,
      );
      
      if (result.isSuccess) {
        state = state.copyWith(
          state: OcrScanState.success,
          result: result,
          progress: 1.0,
        );
      } else {
        state = state.copyWith(
          state: OcrScanState.error,
          error: result.error,
        );
      }
      
      return result;
    } catch (e) {
      state = state.copyWith(
        state: OcrScanState.error,
        error: e.toString(),
      );
      return null;
    }
  }

  /// Dosyadan tara
  Future<OcrResult?> scanFromFile(io.File file) async {
    state = state.copyWith(state: OcrScanState.processing);
    
    try {
      final ocrService = ref.read(ocrServiceProvider);
      final result = await ocrService.scanFromFile(file);
      
      if (result == null) {
        state = state.copyWith(state: OcrScanState.idle);
        return null;
      }
      
      if (result.isSuccess) {
        state = state.copyWith(
          state: OcrScanState.success,
          result: result,
          progress: 1.0,
        );
      } else {
        state = state.copyWith(
          state: OcrScanState.error,
          error: result.error,
        );
      }
      
      return result;
    } catch (e) {
      state = state.copyWith(
        state: OcrScanState.error,
        error: e.toString(),
      );
      return null;
    }
  }

  /// OCR sonucunu belge olarak kaydet
  Future<int?> saveAsDocument({
    required int fileId,
    required String name,
  }) async {
    if (state.result == null || !state.result!.isSuccess) {
      return null;
    }
    
    try {
      final repository = ref.read(documentRepositoryProvider);
      final result = state.result!;
      
      final file = io.File(result.imagePath!);
      final fileSize = await file.length();
      final mimeType = DocumentRepository.getMimeType(result.imagePath!);
      
      final documentId = await repository.createDocument(
        fileId: fileId,
        name: name,
        filePath: result.imagePath!,
        ocrText: result.text,
        fileSize: fileSize,
        mimeType: mimeType,
      );
      
      // State'i sıfırla
      reset();
      
      // Listeleri yenile
      ref.invalidate(documentsForFileProvider(fileId));
      ref.invalidate(allDocumentsProvider);
      ref.invalidate(documentStatsProvider);
      
      return documentId;
    } catch (e) {
      state = state.copyWith(
        state: OcrScanState.error,
        error: 'Belge kaydedilemedi: $e',
      );
      return null;
    }
  }

  /// State'i sıfırla
  void reset() {
    state = const OcrScanResult();
  }
}

// ============ SEARCH PROVIDERS ============

/// Global arama sorgusu
final globalSearchQueryProvider = StateProvider<String>((ref) => '');

/// Arama sonuçları
@riverpod
Future<SearchResults> globalSearch(Ref ref) async {
  final query = ref.watch(globalSearchQueryProvider);
  
  if (query.isEmpty || query.length < 2) {
    return SearchResults.empty();
  }
  
  final documentRepo = ref.read(documentRepositoryProvider);
  
  // Belgelerde ara
  final documents = await documentRepo.searchByOcrText(query);
  
  return SearchResults(
    query: query,
    documents: documents,
  );
}

/// Arama sonuçları sınıfı
class SearchResults {
  final String query;
  final List<Task> tasks;
  final List<File> files;
  final List<Document> documents;

  SearchResults({
    required this.query,
    this.tasks = const [],
    this.files = const [],
    this.documents = const [],
  });

  factory SearchResults.empty() {
    return SearchResults(query: '');
  }

  bool get isEmpty => tasks.isEmpty && files.isEmpty && documents.isEmpty;
  bool get hasResults => !isEmpty;
  int get totalCount => tasks.length + files.length + documents.length;
}
