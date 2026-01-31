import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/database/database.dart';
import '../../data/repositories/file_repository.dart';
import '../../data/repositories/task_repository.dart';

part 'file_providers.g.dart';

// ============ FILE LIST PROVIDERS ============

/// Son eklenen dosyalar (ana sayfa için)
@riverpod
Future<List<File>> recentFiles(Ref ref) async {
  final repository = ref.watch(fileRepositoryProvider);
  final files = await repository.getActiveFiles();
  // En son eklenen 5 dosya
  files.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return files.take(5).toList();
}

/// Aktif dosyalar provider
@riverpod
Future<List<File>> activeFiles(Ref ref) async {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.getActiveFiles();
}

/// Aktif dosyaları dinle (stream)
@riverpod
Stream<List<File>> activeFilesStream(Ref ref) {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.watchActiveFiles();
}

/// Kapatılmış dosyalar
@riverpod
Future<List<File>> closedFiles(Ref ref) async {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.getClosedFiles();
}

/// Arşivlenmiş dosyalar
@riverpod
Future<List<File>> archivedFiles(Ref ref) async {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.getArchivedFiles();
}

/// Dosya istatistikleri
@riverpod
Stream<FileStats> fileStats(Ref ref) {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.watchFileStats();
}

// ============ SINGLE FILE PROVIDERS ============

/// Tek dosya getir
@riverpod
Future<File?> fileById(Ref ref, int id) async {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.getFileById(id);
}

/// Tek dosyayı dinle (stream)
@riverpod
Stream<File?> fileStream(Ref ref, int id) {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.watchFile(id);
}

/// Dosyaya ait görevleri getir
@riverpod
Future<List<Task>> fileTasksProvider(Ref ref, int fileId) async {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.getTasksForFile(fileId);
}

/// Dosyanın aktif görev sayısı
@riverpod
Future<int> fileActiveTaskCount(Ref ref, int fileId) async {
  final repository = ref.watch(fileRepositoryProvider);
  return repository.getActiveTaskCount(fileId);
}

// ============ SEARCH PROVIDERS ============

/// Arama sorgusu state
final fileSearchQueryProvider = StateProvider<String>((ref) => '');

/// Dosya arama sonuçları
@riverpod
Future<List<File>> fileSearchResults(Ref ref) async {
  final query = ref.watch(fileSearchQueryProvider);
  if (query.isEmpty) {
    return ref.watch(fileRepositoryProvider).getActiveFiles();
  }
  return ref.watch(fileRepositoryProvider).search(query);
}

// ============ FILE FILTER ============

/// Dosya filtresi
enum FileFilter {
  all,      // Tümü
  active,   // Aktif
  closed,   // Kapatılmış
  archived, // Arşivlenmiş
}

/// Aktif filtre provider
final fileFilterProvider = StateProvider<FileFilter>((ref) => FileFilter.active);

/// Filtrelenmiş dosyalar
@riverpod
Future<List<File>> filteredFiles(Ref ref) async {
  final filter = ref.watch(fileFilterProvider);
  final repository = ref.watch(fileRepositoryProvider);
  
  switch (filter) {
    case FileFilter.all:
      final active = await repository.getActiveFiles();
      final closed = await repository.getClosedFiles();
      final archived = await repository.getArchivedFiles();
      return [...active, ...closed, ...archived];
    case FileFilter.active:
      return repository.getActiveFiles();
    case FileFilter.closed:
      return repository.getClosedFiles();
    case FileFilter.archived:
      return repository.getArchivedFiles();
  }
}

// ============ FILE ACTIONS ============

/// Dosya kapat
@riverpod
Future<bool> closeFile(Ref ref, int fileId) async {
  final repository = ref.read(fileRepositoryProvider);
  final result = await repository.closeFile(fileId);
  if (result) {
    ref.invalidate(activeFilesProvider);
    ref.invalidate(closedFilesProvider);
    ref.invalidate(fileStatsProvider);
  }
  return result;
}

/// Dosya arşivle
@riverpod
Future<bool> archiveFile(Ref ref, int fileId) async {
  final repository = ref.read(fileRepositoryProvider);
  final result = await repository.archiveFile(fileId);
  if (result) {
    ref.invalidate(activeFilesProvider);
    ref.invalidate(closedFilesProvider);
    ref.invalidate(archivedFilesProvider);
    ref.invalidate(fileStatsProvider);
  }
  return result;
}

/// Dosya tekrar aktif yap
@riverpod
Future<bool> reactivateFile(Ref ref, int fileId) async {
  final repository = ref.read(fileRepositoryProvider);
  final result = await repository.reactivateFile(fileId);
  if (result) {
    ref.invalidate(activeFilesProvider);
    ref.invalidate(closedFilesProvider);
    ref.invalidate(archivedFilesProvider);
    ref.invalidate(fileStatsProvider);
  }
  return result;
}

/// Dosya sil
@riverpod
Future<bool> deleteFile(Ref ref, int fileId) async {
  final repository = ref.read(fileRepositoryProvider);
  final result = await repository.deleteFile(fileId);
  if (result) {
    ref.invalidate(activeFilesProvider);
    ref.invalidate(closedFilesProvider);
    ref.invalidate(archivedFilesProvider);
    ref.invalidate(fileStatsProvider);
  }
  return result;
}

// ============ FILE FORM STATE ============

/// Dosya form state'i
class FileFormState {
  final String fileNumber;
  final String clientName;
  final String courtName;
  final String opposingParty;
  final String description;
  final String? colorTag;
  final bool isSubmitting;
  final String? error;

  const FileFormState({
    this.fileNumber = '',
    this.clientName = '',
    this.courtName = '',
    this.opposingParty = '',
    this.description = '',
    this.colorTag,
    this.isSubmitting = false,
    this.error,
  });

  FileFormState copyWith({
    String? fileNumber,
    String? clientName,
    String? courtName,
    String? opposingParty,
    String? description,
    String? colorTag,
    bool? isSubmitting,
    String? error,
  }) {
    return FileFormState(
      fileNumber: fileNumber ?? this.fileNumber,
      clientName: clientName ?? this.clientName,
      courtName: courtName ?? this.courtName,
      opposingParty: opposingParty ?? this.opposingParty,
      description: description ?? this.description,
      colorTag: colorTag ?? this.colorTag,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
    );
  }

  /// Form geçerli mi?
  bool get isValid => fileNumber.isNotEmpty && clientName.isNotEmpty;
}

/// Dosya form controller
@riverpod
class FileFormController extends _$FileFormController {
  @override
  FileFormState build() {
    return const FileFormState();
  }

  /// Mevcut dosyayı yükle (düzenleme modu)
  Future<void> loadFile(int fileId) async {
    final repository = ref.read(fileRepositoryProvider);
    final file = await repository.getFileById(fileId);
    
    if (file != null) {
      state = FileFormState(
        fileNumber: file.fileNumber,
        clientName: file.clientName,
        courtName: file.courtName ?? '',
        opposingParty: file.opposingParty ?? '',
        description: file.description ?? '',
        colorTag: file.colorTag,
      );
    }
  }

  /// Dosya numarası güncelle
  void setFileNumber(String value) {
    state = state.copyWith(fileNumber: value);
  }

  /// Müvekkil adı güncelle
  void setClientName(String value) {
    state = state.copyWith(clientName: value);
  }

  /// Mahkeme adı güncelle
  void setCourtName(String value) {
    state = state.copyWith(courtName: value);
  }

  /// Karşı taraf güncelle
  void setOpposingParty(String value) {
    state = state.copyWith(opposingParty: value);
  }

  /// Açıklama güncelle
  void setDescription(String value) {
    state = state.copyWith(description: value);
  }

  /// Renk etiketi güncelle
  void setColorTag(String? value) {
    state = state.copyWith(colorTag: value);
  }

  /// Formu sıfırla
  void reset() {
    state = const FileFormState();
  }

  /// Dosyayı kaydet
  Future<int?> submit() async {
    if (!state.isValid) {
      state = state.copyWith(error: 'Dosya numarası ve müvekkil adı zorunludur');
      return null;
    }

    state = state.copyWith(isSubmitting: true, error: null);

    try {
      final repository = ref.read(fileRepositoryProvider);
      final fileId = await repository.createFile(
        fileNumber: state.fileNumber,
        clientName: state.clientName,
        courtName: state.courtName.isNotEmpty ? state.courtName : null,
        opposingParty: state.opposingParty.isNotEmpty ? state.opposingParty : null,
        description: state.description.isNotEmpty ? state.description : null,
        colorTag: state.colorTag,
      );

      state = state.copyWith(isSubmitting: false);
      
      // Listeleri yenile
      ref.invalidate(activeFilesProvider);
      ref.invalidate(fileStatsProvider);
      
      return fileId;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Dosya kaydedilemedi: $e',
      );
      return null;
    }
  }

  /// Mevcut dosyayı güncelle
  Future<bool> update(int fileId) async {
    if (!state.isValid) {
      state = state.copyWith(error: 'Dosya numarası ve müvekkil adı zorunludur');
      return false;
    }

    state = state.copyWith(isSubmitting: true, error: null);

    try {
      final repository = ref.read(fileRepositoryProvider);
      final result = await repository.updateFile(
        id: fileId,
        fileNumber: state.fileNumber,
        clientName: state.clientName,
        courtName: state.courtName.isNotEmpty ? state.courtName : null,
        opposingParty: state.opposingParty.isNotEmpty ? state.opposingParty : null,
        description: state.description.isNotEmpty ? state.description : null,
        colorTag: state.colorTag,
      );

      state = state.copyWith(isSubmitting: false);
      
      // Listeleri yenile
      ref.invalidate(activeFilesProvider);
      ref.invalidate(fileByIdProvider(fileId));
      
      return result;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Dosya güncellenemedi: $e',
      );
      return false;
    }
  }
}

// ============ COLOR TAG PRESETS ============

/// Renk etiketi seçenekleri
class ColorTagPresets {
  static const List<String> colors = [
    '#EF4444', // Kırmızı
    '#F97316', // Turuncu
    '#F59E0B', // Amber
    '#EAB308', // Sarı
    '#84CC16', // Lime
    '#22C55E', // Yeşil
    '#14B8A6', // Teal
    '#06B6D4', // Cyan
    '#0EA5E9', // Sky
    '#3B82F6', // Mavi
    '#6366F1', // Indigo
    '#8B5CF6', // Mor
    '#A855F7', // Purple
    '#D946EF', // Fuşya
    '#EC4899', // Pembe
    '#78716C', // Gri
  ];
  
  static const Map<String, String> colorNames = {
    '#EF4444': 'Kırmızı',
    '#F97316': 'Turuncu',
    '#F59E0B': 'Amber',
    '#EAB308': 'Sarı',
    '#84CC16': 'Lime',
    '#22C55E': 'Yeşil',
    '#14B8A6': 'Teal',
    '#06B6D4': 'Cyan',
    '#0EA5E9': 'Sky',
    '#3B82F6': 'Mavi',
    '#6366F1': 'Indigo',
    '#8B5CF6': 'Mor',
    '#A855F7': 'Purple',
    '#D946EF': 'Fuşya',
    '#EC4899': 'Pembe',
    '#78716C': 'Gri',
  };
}
