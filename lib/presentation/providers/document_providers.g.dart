// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$documentsForFileHash() => r'19069d9f52490f10d6be8f09037f0f3278c69e59';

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

/// Dosyaya ait belgeler
///
/// Copied from [documentsForFile].
@ProviderFor(documentsForFile)
const documentsForFileProvider = DocumentsForFileFamily();

/// Dosyaya ait belgeler
///
/// Copied from [documentsForFile].
class DocumentsForFileFamily extends Family<AsyncValue<List<Document>>> {
  /// Dosyaya ait belgeler
  ///
  /// Copied from [documentsForFile].
  const DocumentsForFileFamily();

  /// Dosyaya ait belgeler
  ///
  /// Copied from [documentsForFile].
  DocumentsForFileProvider call(int fileId) {
    return DocumentsForFileProvider(fileId);
  }

  @override
  DocumentsForFileProvider getProviderOverride(
    covariant DocumentsForFileProvider provider,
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
  String? get name => r'documentsForFileProvider';
}

/// Dosyaya ait belgeler
///
/// Copied from [documentsForFile].
class DocumentsForFileProvider
    extends AutoDisposeFutureProvider<List<Document>> {
  /// Dosyaya ait belgeler
  ///
  /// Copied from [documentsForFile].
  DocumentsForFileProvider(int fileId)
    : this._internal(
        (ref) => documentsForFile(ref as DocumentsForFileRef, fileId),
        from: documentsForFileProvider,
        name: r'documentsForFileProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$documentsForFileHash,
        dependencies: DocumentsForFileFamily._dependencies,
        allTransitiveDependencies:
            DocumentsForFileFamily._allTransitiveDependencies,
        fileId: fileId,
      );

  DocumentsForFileProvider._internal(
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
    FutureOr<List<Document>> Function(DocumentsForFileRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: DocumentsForFileProvider._internal(
        (ref) => create(ref as DocumentsForFileRef),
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
  AutoDisposeFutureProviderElement<List<Document>> createElement() {
    return _DocumentsForFileProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is DocumentsForFileProvider && other.fileId == fileId;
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
mixin DocumentsForFileRef on AutoDisposeFutureProviderRef<List<Document>> {
  /// The parameter `fileId` of this provider.
  int get fileId;
}

class _DocumentsForFileProviderElement
    extends AutoDisposeFutureProviderElement<List<Document>>
    with DocumentsForFileRef {
  _DocumentsForFileProviderElement(super.provider);

  @override
  int get fileId => (origin as DocumentsForFileProvider).fileId;
}

String _$documentsForFileStreamHash() =>
    r'2cc4fe57fb78a57209f464ed805f6b1b6aa0bcd2';

/// Dosyaya ait belgeleri dinle (stream)
///
/// Copied from [documentsForFileStream].
@ProviderFor(documentsForFileStream)
const documentsForFileStreamProvider = DocumentsForFileStreamFamily();

/// Dosyaya ait belgeleri dinle (stream)
///
/// Copied from [documentsForFileStream].
class DocumentsForFileStreamFamily extends Family<AsyncValue<List<Document>>> {
  /// Dosyaya ait belgeleri dinle (stream)
  ///
  /// Copied from [documentsForFileStream].
  const DocumentsForFileStreamFamily();

  /// Dosyaya ait belgeleri dinle (stream)
  ///
  /// Copied from [documentsForFileStream].
  DocumentsForFileStreamProvider call(int fileId) {
    return DocumentsForFileStreamProvider(fileId);
  }

  @override
  DocumentsForFileStreamProvider getProviderOverride(
    covariant DocumentsForFileStreamProvider provider,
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
  String? get name => r'documentsForFileStreamProvider';
}

/// Dosyaya ait belgeleri dinle (stream)
///
/// Copied from [documentsForFileStream].
class DocumentsForFileStreamProvider
    extends AutoDisposeStreamProvider<List<Document>> {
  /// Dosyaya ait belgeleri dinle (stream)
  ///
  /// Copied from [documentsForFileStream].
  DocumentsForFileStreamProvider(int fileId)
    : this._internal(
        (ref) =>
            documentsForFileStream(ref as DocumentsForFileStreamRef, fileId),
        from: documentsForFileStreamProvider,
        name: r'documentsForFileStreamProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$documentsForFileStreamHash,
        dependencies: DocumentsForFileStreamFamily._dependencies,
        allTransitiveDependencies:
            DocumentsForFileStreamFamily._allTransitiveDependencies,
        fileId: fileId,
      );

  DocumentsForFileStreamProvider._internal(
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
    Stream<List<Document>> Function(DocumentsForFileStreamRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: DocumentsForFileStreamProvider._internal(
        (ref) => create(ref as DocumentsForFileStreamRef),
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
  AutoDisposeStreamProviderElement<List<Document>> createElement() {
    return _DocumentsForFileStreamProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is DocumentsForFileStreamProvider && other.fileId == fileId;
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
mixin DocumentsForFileStreamRef
    on AutoDisposeStreamProviderRef<List<Document>> {
  /// The parameter `fileId` of this provider.
  int get fileId;
}

class _DocumentsForFileStreamProviderElement
    extends AutoDisposeStreamProviderElement<List<Document>>
    with DocumentsForFileStreamRef {
  _DocumentsForFileStreamProviderElement(super.provider);

  @override
  int get fileId => (origin as DocumentsForFileStreamProvider).fileId;
}

String _$allDocumentsHash() => r'7e7aae049ffa77f47edbfd8a046dcfd29707fb4f';

/// Tüm belgeler
///
/// Copied from [allDocuments].
@ProviderFor(allDocuments)
final allDocumentsProvider = AutoDisposeFutureProvider<List<Document>>.internal(
  allDocuments,
  name: r'allDocumentsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$allDocumentsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AllDocumentsRef = AutoDisposeFutureProviderRef<List<Document>>;
String _$pendingOcrDocumentsHash() =>
    r'68dd2484e8538a51bbb11bf7a7985c4448714602';

/// OCR bekleyen belgeler
///
/// Copied from [pendingOcrDocuments].
@ProviderFor(pendingOcrDocuments)
final pendingOcrDocumentsProvider =
    AutoDisposeFutureProvider<List<Document>>.internal(
      pendingOcrDocuments,
      name: r'pendingOcrDocumentsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$pendingOcrDocumentsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PendingOcrDocumentsRef = AutoDisposeFutureProviderRef<List<Document>>;
String _$documentStatsHash() => r'373502c38e9b4d0d6159c932b406ec2c83e8ce49';

/// Belge istatistikleri
///
/// Copied from [documentStats].
@ProviderFor(documentStats)
final documentStatsProvider = AutoDisposeFutureProvider<DocumentStats>.internal(
  documentStats,
  name: r'documentStatsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$documentStatsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DocumentStatsRef = AutoDisposeFutureProviderRef<DocumentStats>;
String _$documentByIdHash() => r'7940b93b8054b6bf6e679b1efe4ebb0383260f16';

/// Tek belge getir
///
/// Copied from [documentById].
@ProviderFor(documentById)
const documentByIdProvider = DocumentByIdFamily();

/// Tek belge getir
///
/// Copied from [documentById].
class DocumentByIdFamily extends Family<AsyncValue<Document?>> {
  /// Tek belge getir
  ///
  /// Copied from [documentById].
  const DocumentByIdFamily();

  /// Tek belge getir
  ///
  /// Copied from [documentById].
  DocumentByIdProvider call(int id) {
    return DocumentByIdProvider(id);
  }

  @override
  DocumentByIdProvider getProviderOverride(
    covariant DocumentByIdProvider provider,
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
  String? get name => r'documentByIdProvider';
}

/// Tek belge getir
///
/// Copied from [documentById].
class DocumentByIdProvider extends AutoDisposeFutureProvider<Document?> {
  /// Tek belge getir
  ///
  /// Copied from [documentById].
  DocumentByIdProvider(int id)
    : this._internal(
        (ref) => documentById(ref as DocumentByIdRef, id),
        from: documentByIdProvider,
        name: r'documentByIdProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$documentByIdHash,
        dependencies: DocumentByIdFamily._dependencies,
        allTransitiveDependencies:
            DocumentByIdFamily._allTransitiveDependencies,
        id: id,
      );

  DocumentByIdProvider._internal(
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
  Override overrideWith(
    FutureOr<Document?> Function(DocumentByIdRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: DocumentByIdProvider._internal(
        (ref) => create(ref as DocumentByIdRef),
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
  AutoDisposeFutureProviderElement<Document?> createElement() {
    return _DocumentByIdProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is DocumentByIdProvider && other.id == id;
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
mixin DocumentByIdRef on AutoDisposeFutureProviderRef<Document?> {
  /// The parameter `id` of this provider.
  int get id;
}

class _DocumentByIdProviderElement
    extends AutoDisposeFutureProviderElement<Document?>
    with DocumentByIdRef {
  _DocumentByIdProviderElement(super.provider);

  @override
  int get id => (origin as DocumentByIdProvider).id;
}

String _$deleteDocumentHash() => r'a4c9b4f41a379dbd9503a951cd5d7fb6c4eb0424';

/// Belge sil
///
/// Copied from [deleteDocument].
@ProviderFor(deleteDocument)
const deleteDocumentProvider = DeleteDocumentFamily();

/// Belge sil
///
/// Copied from [deleteDocument].
class DeleteDocumentFamily extends Family<AsyncValue<bool>> {
  /// Belge sil
  ///
  /// Copied from [deleteDocument].
  const DeleteDocumentFamily();

  /// Belge sil
  ///
  /// Copied from [deleteDocument].
  DeleteDocumentProvider call(int documentId) {
    return DeleteDocumentProvider(documentId);
  }

  @override
  DeleteDocumentProvider getProviderOverride(
    covariant DeleteDocumentProvider provider,
  ) {
    return call(provider.documentId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'deleteDocumentProvider';
}

/// Belge sil
///
/// Copied from [deleteDocument].
class DeleteDocumentProvider extends AutoDisposeFutureProvider<bool> {
  /// Belge sil
  ///
  /// Copied from [deleteDocument].
  DeleteDocumentProvider(int documentId)
    : this._internal(
        (ref) => deleteDocument(ref as DeleteDocumentRef, documentId),
        from: deleteDocumentProvider,
        name: r'deleteDocumentProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$deleteDocumentHash,
        dependencies: DeleteDocumentFamily._dependencies,
        allTransitiveDependencies:
            DeleteDocumentFamily._allTransitiveDependencies,
        documentId: documentId,
      );

  DeleteDocumentProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.documentId,
  }) : super.internal();

  final int documentId;

  @override
  Override overrideWith(
    FutureOr<bool> Function(DeleteDocumentRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: DeleteDocumentProvider._internal(
        (ref) => create(ref as DeleteDocumentRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        documentId: documentId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _DeleteDocumentProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is DeleteDocumentProvider && other.documentId == documentId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, documentId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin DeleteDocumentRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `documentId` of this provider.
  int get documentId;
}

class _DeleteDocumentProviderElement
    extends AutoDisposeFutureProviderElement<bool>
    with DeleteDocumentRef {
  _DeleteDocumentProviderElement(super.provider);

  @override
  int get documentId => (origin as DeleteDocumentProvider).documentId;
}

String _$globalSearchHash() => r'7febfa9664a2d4399fc331605ae789abbef7f12c';

/// Arama sonuçları
///
/// Copied from [globalSearch].
@ProviderFor(globalSearch)
final globalSearchProvider = AutoDisposeFutureProvider<SearchResults>.internal(
  globalSearch,
  name: r'globalSearchProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$globalSearchHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GlobalSearchRef = AutoDisposeFutureProviderRef<SearchResults>;
String _$ocrControllerHash() => r'164ee4cfc565ad7363a658debbc679a8073c124c';

/// OCR Controller
///
/// Copied from [OcrController].
@ProviderFor(OcrController)
final ocrControllerProvider =
    AutoDisposeNotifierProvider<OcrController, OcrScanResult>.internal(
      OcrController.new,
      name: r'ocrControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$ocrControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$OcrController = AutoDisposeNotifier<OcrScanResult>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
