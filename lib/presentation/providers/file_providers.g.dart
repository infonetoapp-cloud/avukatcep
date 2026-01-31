// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'file_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$recentFilesHash() => r'e6a2b20be4c2115dfdcd9c47238c1a1b34065c94';

/// Son eklenen dosyalar (ana sayfa için)
///
/// Copied from [recentFiles].
@ProviderFor(recentFiles)
final recentFilesProvider = AutoDisposeFutureProvider<List<File>>.internal(
  recentFiles,
  name: r'recentFilesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$recentFilesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RecentFilesRef = AutoDisposeFutureProviderRef<List<File>>;
String _$activeFilesHash() => r'8220cf3f4e2d7f022c49bc31eaf136dce78846dc';

/// Aktif dosyalar provider
///
/// Copied from [activeFiles].
@ProviderFor(activeFiles)
final activeFilesProvider = AutoDisposeFutureProvider<List<File>>.internal(
  activeFiles,
  name: r'activeFilesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$activeFilesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ActiveFilesRef = AutoDisposeFutureProviderRef<List<File>>;
String _$activeFilesStreamHash() => r'968798d32a0aba4d7f2f8c772eb325bee50bbdda';

/// Aktif dosyaları dinle (stream)
///
/// Copied from [activeFilesStream].
@ProviderFor(activeFilesStream)
final activeFilesStreamProvider =
    AutoDisposeStreamProvider<List<File>>.internal(
      activeFilesStream,
      name: r'activeFilesStreamProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$activeFilesStreamHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ActiveFilesStreamRef = AutoDisposeStreamProviderRef<List<File>>;
String _$closedFilesHash() => r'cd6a5dd4dda9244ee0a54f89bc9687a895405d82';

/// Kapatılmış dosyalar
///
/// Copied from [closedFiles].
@ProviderFor(closedFiles)
final closedFilesProvider = AutoDisposeFutureProvider<List<File>>.internal(
  closedFiles,
  name: r'closedFilesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$closedFilesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ClosedFilesRef = AutoDisposeFutureProviderRef<List<File>>;
String _$archivedFilesHash() => r'2d03e67925d7630f4f0918d3e97d87e1278cadec';

/// Arşivlenmiş dosyalar
///
/// Copied from [archivedFiles].
@ProviderFor(archivedFiles)
final archivedFilesProvider = AutoDisposeFutureProvider<List<File>>.internal(
  archivedFiles,
  name: r'archivedFilesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$archivedFilesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ArchivedFilesRef = AutoDisposeFutureProviderRef<List<File>>;
String _$fileStatsHash() => r'bb12beb8351dd0e33006fc00aff67f3905239aa8';

/// Dosya istatistikleri
///
/// Copied from [fileStats].
@ProviderFor(fileStats)
final fileStatsProvider = AutoDisposeStreamProvider<FileStats>.internal(
  fileStats,
  name: r'fileStatsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$fileStatsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FileStatsRef = AutoDisposeStreamProviderRef<FileStats>;
String _$fileByIdHash() => r'46abe4ac4a6f7c1c07f6ce6980ab83d784cfd157';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Tek dosya getir
///
/// Copied from [fileById].
@ProviderFor(fileById)
const fileByIdProvider = FileByIdFamily();

/// Tek dosya getir
///
/// Copied from [fileById].
class FileByIdFamily extends Family<AsyncValue<File?>> {
  /// Tek dosya getir
  ///
  /// Copied from [fileById].
  const FileByIdFamily();

  /// Tek dosya getir
  ///
  /// Copied from [fileById].
  FileByIdProvider call(int id) {
    return FileByIdProvider(id);
  }

  @override
  FileByIdProvider getProviderOverride(covariant FileByIdProvider provider) {
    return call(provider.id);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'fileByIdProvider';
}

/// Tek dosya getir
///
/// Copied from [fileById].
class FileByIdProvider extends AutoDisposeFutureProvider<File?> {
  /// Tek dosya getir
  ///
  /// Copied from [fileById].
  FileByIdProvider(int id)
    : this._internal(
        (ref) => fileById(ref as FileByIdRef, id),
        from: fileByIdProvider,
        name: r'fileByIdProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$fileByIdHash,
        dependencies: FileByIdFamily._dependencies,
        allTransitiveDependencies: FileByIdFamily._allTransitiveDependencies,
        id: id,
      );

  FileByIdProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final int id;

  @override
  Override overrideWith(FutureOr<File?> Function(FileByIdRef provider) create) {
    return ProviderOverride(
      origin: this,
      override: FileByIdProvider._internal(
        (ref) => create(ref as FileByIdRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<File?> createElement() {
    return _FileByIdProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FileByIdProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin FileByIdRef on AutoDisposeFutureProviderRef<File?> {
  /// The parameter `id` of this provider.
  int get id;
}

class _FileByIdProviderElement extends AutoDisposeFutureProviderElement<File?>
    with FileByIdRef {
  _FileByIdProviderElement(super.provider);

  @override
  int get id => (origin as FileByIdProvider).id;
}

String _$fileStreamHash() => r'4e0b7189297758e6212d8db5fa7745ffd1d10b22';

/// Tek dosyayı dinle (stream)
///
/// Copied from [fileStream].
@ProviderFor(fileStream)
const fileStreamProvider = FileStreamFamily();

/// Tek dosyayı dinle (stream)
///
/// Copied from [fileStream].
class FileStreamFamily extends Family<AsyncValue<File?>> {
  /// Tek dosyayı dinle (stream)
  ///
  /// Copied from [fileStream].
  const FileStreamFamily();

  /// Tek dosyayı dinle (stream)
  ///
  /// Copied from [fileStream].
  FileStreamProvider call(int id) {
    return FileStreamProvider(id);
  }

  @override
  FileStreamProvider getProviderOverride(
    covariant FileStreamProvider provider,
  ) {
    return call(provider.id);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'fileStreamProvider';
}

/// Tek dosyayı dinle (stream)
///
/// Copied from [fileStream].
class FileStreamProvider extends AutoDisposeStreamProvider<File?> {
  /// Tek dosyayı dinle (stream)
  ///
  /// Copied from [fileStream].
  FileStreamProvider(int id)
    : this._internal(
        (ref) => fileStream(ref as FileStreamRef, id),
        from: fileStreamProvider,
        name: r'fileStreamProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$fileStreamHash,
        dependencies: FileStreamFamily._dependencies,
        allTransitiveDependencies: FileStreamFamily._allTransitiveDependencies,
        id: id,
      );

  FileStreamProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.id,
  }) : super.internal();

  final int id;

  @override
  Override overrideWith(Stream<File?> Function(FileStreamRef provider) create) {
    return ProviderOverride(
      origin: this,
      override: FileStreamProvider._internal(
        (ref) => create(ref as FileStreamRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        id: id,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<File?> createElement() {
    return _FileStreamProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FileStreamProvider && other.id == id;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, id.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin FileStreamRef on AutoDisposeStreamProviderRef<File?> {
  /// The parameter `id` of this provider.
  int get id;
}

class _FileStreamProviderElement extends AutoDisposeStreamProviderElement<File?>
    with FileStreamRef {
  _FileStreamProviderElement(super.provider);

  @override
  int get id => (origin as FileStreamProvider).id;
}

String _$fileTasksProviderHash() => r'22fc0addc1187d9e724e6281188201b8c2f34515';

/// Dosyaya ait görevleri getir
///
/// Copied from [fileTasksProvider].
@ProviderFor(fileTasksProvider)
const fileTasksProviderProvider = FileTasksProviderFamily();

/// Dosyaya ait görevleri getir
///
/// Copied from [fileTasksProvider].
class FileTasksProviderFamily extends Family<AsyncValue<List<Task>>> {
  /// Dosyaya ait görevleri getir
  ///
  /// Copied from [fileTasksProvider].
  const FileTasksProviderFamily();

  /// Dosyaya ait görevleri getir
  ///
  /// Copied from [fileTasksProvider].
  FileTasksProviderProvider call(int fileId) {
    return FileTasksProviderProvider(fileId);
  }

  @override
  FileTasksProviderProvider getProviderOverride(
    covariant FileTasksProviderProvider provider,
  ) {
    return call(provider.fileId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'fileTasksProviderProvider';
}

/// Dosyaya ait görevleri getir
///
/// Copied from [fileTasksProvider].
class FileTasksProviderProvider extends AutoDisposeFutureProvider<List<Task>> {
  /// Dosyaya ait görevleri getir
  ///
  /// Copied from [fileTasksProvider].
  FileTasksProviderProvider(int fileId)
    : this._internal(
        (ref) => fileTasksProvider(ref as FileTasksProviderRef, fileId),
        from: fileTasksProviderProvider,
        name: r'fileTasksProviderProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$fileTasksProviderHash,
        dependencies: FileTasksProviderFamily._dependencies,
        allTransitiveDependencies:
            FileTasksProviderFamily._allTransitiveDependencies,
        fileId: fileId,
      );

  FileTasksProviderProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.fileId,
  }) : super.internal();

  final int fileId;

  @override
  Override overrideWith(
    FutureOr<List<Task>> Function(FileTasksProviderRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: FileTasksProviderProvider._internal(
        (ref) => create(ref as FileTasksProviderRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        fileId: fileId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Task>> createElement() {
    return _FileTasksProviderProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FileTasksProviderProvider && other.fileId == fileId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, fileId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin FileTasksProviderRef on AutoDisposeFutureProviderRef<List<Task>> {
  /// The parameter `fileId` of this provider.
  int get fileId;
}

class _FileTasksProviderProviderElement
    extends AutoDisposeFutureProviderElement<List<Task>>
    with FileTasksProviderRef {
  _FileTasksProviderProviderElement(super.provider);

  @override
  int get fileId => (origin as FileTasksProviderProvider).fileId;
}

String _$fileActiveTaskCountHash() =>
    r'c2dad5c59bec25b8977c79071a3e907b29dbc1f8';

/// Dosyanın aktif görev sayısı
///
/// Copied from [fileActiveTaskCount].
@ProviderFor(fileActiveTaskCount)
const fileActiveTaskCountProvider = FileActiveTaskCountFamily();

/// Dosyanın aktif görev sayısı
///
/// Copied from [fileActiveTaskCount].
class FileActiveTaskCountFamily extends Family<AsyncValue<int>> {
  /// Dosyanın aktif görev sayısı
  ///
  /// Copied from [fileActiveTaskCount].
  const FileActiveTaskCountFamily();

  /// Dosyanın aktif görev sayısı
  ///
  /// Copied from [fileActiveTaskCount].
  FileActiveTaskCountProvider call(int fileId) {
    return FileActiveTaskCountProvider(fileId);
  }

  @override
  FileActiveTaskCountProvider getProviderOverride(
    covariant FileActiveTaskCountProvider provider,
  ) {
    return call(provider.fileId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'fileActiveTaskCountProvider';
}

/// Dosyanın aktif görev sayısı
///
/// Copied from [fileActiveTaskCount].
class FileActiveTaskCountProvider extends AutoDisposeFutureProvider<int> {
  /// Dosyanın aktif görev sayısı
  ///
  /// Copied from [fileActiveTaskCount].
  FileActiveTaskCountProvider(int fileId)
    : this._internal(
        (ref) => fileActiveTaskCount(ref as FileActiveTaskCountRef, fileId),
        from: fileActiveTaskCountProvider,
        name: r'fileActiveTaskCountProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$fileActiveTaskCountHash,
        dependencies: FileActiveTaskCountFamily._dependencies,
        allTransitiveDependencies:
            FileActiveTaskCountFamily._allTransitiveDependencies,
        fileId: fileId,
      );

  FileActiveTaskCountProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.fileId,
  }) : super.internal();

  final int fileId;

  @override
  Override overrideWith(
    FutureOr<int> Function(FileActiveTaskCountRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: FileActiveTaskCountProvider._internal(
        (ref) => create(ref as FileActiveTaskCountRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        fileId: fileId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<int> createElement() {
    return _FileActiveTaskCountProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FileActiveTaskCountProvider && other.fileId == fileId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, fileId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin FileActiveTaskCountRef on AutoDisposeFutureProviderRef<int> {
  /// The parameter `fileId` of this provider.
  int get fileId;
}

class _FileActiveTaskCountProviderElement
    extends AutoDisposeFutureProviderElement<int>
    with FileActiveTaskCountRef {
  _FileActiveTaskCountProviderElement(super.provider);

  @override
  int get fileId => (origin as FileActiveTaskCountProvider).fileId;
}

String _$fileSearchResultsHash() => r'9143b3d52e2daf857ab721b0372af02d43c6c662';

/// Dosya arama sonuçları
///
/// Copied from [fileSearchResults].
@ProviderFor(fileSearchResults)
final fileSearchResultsProvider =
    AutoDisposeFutureProvider<List<File>>.internal(
      fileSearchResults,
      name: r'fileSearchResultsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$fileSearchResultsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FileSearchResultsRef = AutoDisposeFutureProviderRef<List<File>>;
String _$filteredFilesHash() => r'a2c90860f41531ac49b069a2f980f9c6d77bf368';

/// Filtrelenmiş dosyalar
///
/// Copied from [filteredFiles].
@ProviderFor(filteredFiles)
final filteredFilesProvider = AutoDisposeFutureProvider<List<File>>.internal(
  filteredFiles,
  name: r'filteredFilesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$filteredFilesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FilteredFilesRef = AutoDisposeFutureProviderRef<List<File>>;
String _$closeFileHash() => r'6aad12820b6bc00468ed1536d6bf787df5678ede';

/// Dosya kapat
///
/// Copied from [closeFile].
@ProviderFor(closeFile)
const closeFileProvider = CloseFileFamily();

/// Dosya kapat
///
/// Copied from [closeFile].
class CloseFileFamily extends Family<AsyncValue<bool>> {
  /// Dosya kapat
  ///
  /// Copied from [closeFile].
  const CloseFileFamily();

  /// Dosya kapat
  ///
  /// Copied from [closeFile].
  CloseFileProvider call(int fileId) {
    return CloseFileProvider(fileId);
  }

  @override
  CloseFileProvider getProviderOverride(covariant CloseFileProvider provider) {
    return call(provider.fileId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'closeFileProvider';
}

/// Dosya kapat
///
/// Copied from [closeFile].
class CloseFileProvider extends AutoDisposeFutureProvider<bool> {
  /// Dosya kapat
  ///
  /// Copied from [closeFile].
  CloseFileProvider(int fileId)
    : this._internal(
        (ref) => closeFile(ref as CloseFileRef, fileId),
        from: closeFileProvider,
        name: r'closeFileProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$closeFileHash,
        dependencies: CloseFileFamily._dependencies,
        allTransitiveDependencies: CloseFileFamily._allTransitiveDependencies,
        fileId: fileId,
      );

  CloseFileProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.fileId,
  }) : super.internal();

  final int fileId;

  @override
  Override overrideWith(FutureOr<bool> Function(CloseFileRef provider) create) {
    return ProviderOverride(
      origin: this,
      override: CloseFileProvider._internal(
        (ref) => create(ref as CloseFileRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        fileId: fileId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _CloseFileProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CloseFileProvider && other.fileId == fileId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, fileId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CloseFileRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `fileId` of this provider.
  int get fileId;
}

class _CloseFileProviderElement extends AutoDisposeFutureProviderElement<bool>
    with CloseFileRef {
  _CloseFileProviderElement(super.provider);

  @override
  int get fileId => (origin as CloseFileProvider).fileId;
}

String _$archiveFileHash() => r'71ea7557ed46d751d59fc7ae511283aaefc9ea1f';

/// Dosya arşivle
///
/// Copied from [archiveFile].
@ProviderFor(archiveFile)
const archiveFileProvider = ArchiveFileFamily();

/// Dosya arşivle
///
/// Copied from [archiveFile].
class ArchiveFileFamily extends Family<AsyncValue<bool>> {
  /// Dosya arşivle
  ///
  /// Copied from [archiveFile].
  const ArchiveFileFamily();

  /// Dosya arşivle
  ///
  /// Copied from [archiveFile].
  ArchiveFileProvider call(int fileId) {
    return ArchiveFileProvider(fileId);
  }

  @override
  ArchiveFileProvider getProviderOverride(
    covariant ArchiveFileProvider provider,
  ) {
    return call(provider.fileId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'archiveFileProvider';
}

/// Dosya arşivle
///
/// Copied from [archiveFile].
class ArchiveFileProvider extends AutoDisposeFutureProvider<bool> {
  /// Dosya arşivle
  ///
  /// Copied from [archiveFile].
  ArchiveFileProvider(int fileId)
    : this._internal(
        (ref) => archiveFile(ref as ArchiveFileRef, fileId),
        from: archiveFileProvider,
        name: r'archiveFileProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$archiveFileHash,
        dependencies: ArchiveFileFamily._dependencies,
        allTransitiveDependencies: ArchiveFileFamily._allTransitiveDependencies,
        fileId: fileId,
      );

  ArchiveFileProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.fileId,
  }) : super.internal();

  final int fileId;

  @override
  Override overrideWith(
    FutureOr<bool> Function(ArchiveFileRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ArchiveFileProvider._internal(
        (ref) => create(ref as ArchiveFileRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        fileId: fileId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _ArchiveFileProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ArchiveFileProvider && other.fileId == fileId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, fileId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ArchiveFileRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `fileId` of this provider.
  int get fileId;
}

class _ArchiveFileProviderElement extends AutoDisposeFutureProviderElement<bool>
    with ArchiveFileRef {
  _ArchiveFileProviderElement(super.provider);

  @override
  int get fileId => (origin as ArchiveFileProvider).fileId;
}

String _$reactivateFileHash() => r'7be06d2da0ee6cd262e28ee15b6e697cd4d89c17';

/// Dosya tekrar aktif yap
///
/// Copied from [reactivateFile].
@ProviderFor(reactivateFile)
const reactivateFileProvider = ReactivateFileFamily();

/// Dosya tekrar aktif yap
///
/// Copied from [reactivateFile].
class ReactivateFileFamily extends Family<AsyncValue<bool>> {
  /// Dosya tekrar aktif yap
  ///
  /// Copied from [reactivateFile].
  const ReactivateFileFamily();

  /// Dosya tekrar aktif yap
  ///
  /// Copied from [reactivateFile].
  ReactivateFileProvider call(int fileId) {
    return ReactivateFileProvider(fileId);
  }

  @override
  ReactivateFileProvider getProviderOverride(
    covariant ReactivateFileProvider provider,
  ) {
    return call(provider.fileId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'reactivateFileProvider';
}

/// Dosya tekrar aktif yap
///
/// Copied from [reactivateFile].
class ReactivateFileProvider extends AutoDisposeFutureProvider<bool> {
  /// Dosya tekrar aktif yap
  ///
  /// Copied from [reactivateFile].
  ReactivateFileProvider(int fileId)
    : this._internal(
        (ref) => reactivateFile(ref as ReactivateFileRef, fileId),
        from: reactivateFileProvider,
        name: r'reactivateFileProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$reactivateFileHash,
        dependencies: ReactivateFileFamily._dependencies,
        allTransitiveDependencies:
            ReactivateFileFamily._allTransitiveDependencies,
        fileId: fileId,
      );

  ReactivateFileProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.fileId,
  }) : super.internal();

  final int fileId;

  @override
  Override overrideWith(
    FutureOr<bool> Function(ReactivateFileRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ReactivateFileProvider._internal(
        (ref) => create(ref as ReactivateFileRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        fileId: fileId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _ReactivateFileProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ReactivateFileProvider && other.fileId == fileId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, fileId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ReactivateFileRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `fileId` of this provider.
  int get fileId;
}

class _ReactivateFileProviderElement
    extends AutoDisposeFutureProviderElement<bool>
    with ReactivateFileRef {
  _ReactivateFileProviderElement(super.provider);

  @override
  int get fileId => (origin as ReactivateFileProvider).fileId;
}

String _$deleteFileHash() => r'a1a5476085c822b5562fe5f2dc88f0112478844c';

/// Dosya sil
///
/// Copied from [deleteFile].
@ProviderFor(deleteFile)
const deleteFileProvider = DeleteFileFamily();

/// Dosya sil
///
/// Copied from [deleteFile].
class DeleteFileFamily extends Family<AsyncValue<bool>> {
  /// Dosya sil
  ///
  /// Copied from [deleteFile].
  const DeleteFileFamily();

  /// Dosya sil
  ///
  /// Copied from [deleteFile].
  DeleteFileProvider call(int fileId) {
    return DeleteFileProvider(fileId);
  }

  @override
  DeleteFileProvider getProviderOverride(
    covariant DeleteFileProvider provider,
  ) {
    return call(provider.fileId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'deleteFileProvider';
}

/// Dosya sil
///
/// Copied from [deleteFile].
class DeleteFileProvider extends AutoDisposeFutureProvider<bool> {
  /// Dosya sil
  ///
  /// Copied from [deleteFile].
  DeleteFileProvider(int fileId)
    : this._internal(
        (ref) => deleteFile(ref as DeleteFileRef, fileId),
        from: deleteFileProvider,
        name: r'deleteFileProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$deleteFileHash,
        dependencies: DeleteFileFamily._dependencies,
        allTransitiveDependencies: DeleteFileFamily._allTransitiveDependencies,
        fileId: fileId,
      );

  DeleteFileProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.fileId,
  }) : super.internal();

  final int fileId;

  @override
  Override overrideWith(
    FutureOr<bool> Function(DeleteFileRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: DeleteFileProvider._internal(
        (ref) => create(ref as DeleteFileRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        fileId: fileId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _DeleteFileProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is DeleteFileProvider && other.fileId == fileId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, fileId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin DeleteFileRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `fileId` of this provider.
  int get fileId;
}

class _DeleteFileProviderElement extends AutoDisposeFutureProviderElement<bool>
    with DeleteFileRef {
  _DeleteFileProviderElement(super.provider);

  @override
  int get fileId => (origin as DeleteFileProvider).fileId;
}

String _$fileFormControllerHash() =>
    r'8a3f553f196b9bf31376b947a734346676a5d228';

/// Dosya form controller
///
/// Copied from [FileFormController].
@ProviderFor(FileFormController)
final fileFormControllerProvider =
    AutoDisposeNotifierProvider<FileFormController, FileFormState>.internal(
      FileFormController.new,
      name: r'fileFormControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$fileFormControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$FileFormController = AutoDisposeNotifier<FileFormState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
