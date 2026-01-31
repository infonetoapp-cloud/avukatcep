// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$dashboardStatsHash() => r'e912f47309a4ab69c597c8bd6208a04a5242617f';

/// Dashboard istatistikleri - Reaktif
///
/// Copied from [dashboardStats].
@ProviderFor(dashboardStats)
final dashboardStatsProvider =
    AutoDisposeStreamProvider<DashboardStats>.internal(
      dashboardStats,
      name: r'dashboardStatsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$dashboardStatsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DashboardStatsRef = AutoDisposeStreamProviderRef<DashboardStats>;
String _$activeTasksHash() => r'08913766e5b2d85c680ef14867d675e13f4d4933';

/// Tüm aktif görevler - Reaktif
///
/// Copied from [activeTasks].
@ProviderFor(activeTasks)
final activeTasksProvider = AutoDisposeStreamProvider<List<Task>>.internal(
  activeTasks,
  name: r'activeTasksProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$activeTasksHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ActiveTasksRef = AutoDisposeStreamProviderRef<List<Task>>;
String _$overdueTasksHash() => r'02521738026f944f6925747faa0db61fe12907e9';

/// Gecikmiş görevler - Reaktif
///
/// Copied from [overdueTasks].
@ProviderFor(overdueTasks)
final overdueTasksProvider = AutoDisposeStreamProvider<List<Task>>.internal(
  overdueTasks,
  name: r'overdueTasksProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$overdueTasksHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef OverdueTasksRef = AutoDisposeStreamProviderRef<List<Task>>;
String _$completedTasksHash() => r'b754f1a95dd7170471459f4d40b98089a4b69619';

/// Tamamlanmış görevler
///
/// Copied from [completedTasks].
@ProviderFor(completedTasks)
final completedTasksProvider = AutoDisposeFutureProvider<List<Task>>.internal(
  completedTasks,
  name: r'completedTasksProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$completedTasksHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CompletedTasksRef = AutoDisposeFutureProviderRef<List<Task>>;
String _$todayTasksHash() => r'eaa31b243a3cd95643df0f5f010b249afd49df01';

/// Bugün biten görevler
///
/// Copied from [todayTasks].
@ProviderFor(todayTasks)
final todayTasksProvider = AutoDisposeFutureProvider<List<Task>>.internal(
  todayTasks,
  name: r'todayTasksProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$todayTasksHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TodayTasksRef = AutoDisposeFutureProviderRef<List<Task>>;
String _$urgentTasksHash() => r'15e647a89595bffe77ee2bbbe1a578917ce7c965';

/// Acil görevler (3 gün içinde)
///
/// Copied from [urgentTasks].
@ProviderFor(urgentTasks)
final urgentTasksProvider = AutoDisposeFutureProvider<List<Task>>.internal(
  urgentTasks,
  name: r'urgentTasksProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$urgentTasksHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UrgentTasksRef = AutoDisposeFutureProviderRef<List<Task>>;
String _$taskByIdHash() => r'10f1d2ffd9aa6827a9d5032146b1a8e60565d8e1';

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

/// Tek görev getir
///
/// Copied from [taskById].
@ProviderFor(taskById)
const taskByIdProvider = TaskByIdFamily();

/// Tek görev getir
///
/// Copied from [taskById].
class TaskByIdFamily extends Family<AsyncValue<Task?>> {
  /// Tek görev getir
  ///
  /// Copied from [taskById].
  const TaskByIdFamily();

  /// Tek görev getir
  ///
  /// Copied from [taskById].
  TaskByIdProvider call(int id) {
    return TaskByIdProvider(id);
  }

  @override
  TaskByIdProvider getProviderOverride(covariant TaskByIdProvider provider) {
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
  String? get name => r'taskByIdProvider';
}

/// Tek görev getir
///
/// Copied from [taskById].
class TaskByIdProvider extends AutoDisposeFutureProvider<Task?> {
  /// Tek görev getir
  ///
  /// Copied from [taskById].
  TaskByIdProvider(int id)
    : this._internal(
        (ref) => taskById(ref as TaskByIdRef, id),
        from: taskByIdProvider,
        name: r'taskByIdProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$taskByIdHash,
        dependencies: TaskByIdFamily._dependencies,
        allTransitiveDependencies: TaskByIdFamily._allTransitiveDependencies,
        id: id,
      );

  TaskByIdProvider._internal(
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
  Override overrideWith(FutureOr<Task?> Function(TaskByIdRef provider) create) {
    return ProviderOverride(
      origin: this,
      override: TaskByIdProvider._internal(
        (ref) => create(ref as TaskByIdRef),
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
  AutoDisposeFutureProviderElement<Task?> createElement() {
    return _TaskByIdProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskByIdProvider && other.id == id;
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
mixin TaskByIdRef on AutoDisposeFutureProviderRef<Task?> {
  /// The parameter `id` of this provider.
  int get id;
}

class _TaskByIdProviderElement extends AutoDisposeFutureProviderElement<Task?>
    with TaskByIdRef {
  _TaskByIdProviderElement(super.provider);

  @override
  int get id => (origin as TaskByIdProvider).id;
}

String _$completeTaskHash() => r'379f1dd05744a18059a0864a4292a1686ad51d48';

/// Görev tamamla
///
/// Copied from [completeTask].
@ProviderFor(completeTask)
const completeTaskProvider = CompleteTaskFamily();

/// Görev tamamla
///
/// Copied from [completeTask].
class CompleteTaskFamily extends Family<AsyncValue<bool>> {
  /// Görev tamamla
  ///
  /// Copied from [completeTask].
  const CompleteTaskFamily();

  /// Görev tamamla
  ///
  /// Copied from [completeTask].
  CompleteTaskProvider call(int taskId) {
    return CompleteTaskProvider(taskId);
  }

  @override
  CompleteTaskProvider getProviderOverride(
    covariant CompleteTaskProvider provider,
  ) {
    return call(provider.taskId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'completeTaskProvider';
}

/// Görev tamamla
///
/// Copied from [completeTask].
class CompleteTaskProvider extends AutoDisposeFutureProvider<bool> {
  /// Görev tamamla
  ///
  /// Copied from [completeTask].
  CompleteTaskProvider(int taskId)
    : this._internal(
        (ref) => completeTask(ref as CompleteTaskRef, taskId),
        from: completeTaskProvider,
        name: r'completeTaskProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$completeTaskHash,
        dependencies: CompleteTaskFamily._dependencies,
        allTransitiveDependencies:
            CompleteTaskFamily._allTransitiveDependencies,
        taskId: taskId,
      );

  CompleteTaskProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.taskId,
  }) : super.internal();

  final int taskId;

  @override
  Override overrideWith(
    FutureOr<bool> Function(CompleteTaskRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CompleteTaskProvider._internal(
        (ref) => create(ref as CompleteTaskRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        taskId: taskId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _CompleteTaskProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CompleteTaskProvider && other.taskId == taskId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, taskId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CompleteTaskRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `taskId` of this provider.
  int get taskId;
}

class _CompleteTaskProviderElement
    extends AutoDisposeFutureProviderElement<bool>
    with CompleteTaskRef {
  _CompleteTaskProviderElement(super.provider);

  @override
  int get taskId => (origin as CompleteTaskProvider).taskId;
}

String _$reactivateTaskHash() => r'78c56f12bb8f4467a5c22ec643a8b6e517e046a8';

/// Görevi tekrar aktif yap
///
/// Copied from [reactivateTask].
@ProviderFor(reactivateTask)
const reactivateTaskProvider = ReactivateTaskFamily();

/// Görevi tekrar aktif yap
///
/// Copied from [reactivateTask].
class ReactivateTaskFamily extends Family<AsyncValue<bool>> {
  /// Görevi tekrar aktif yap
  ///
  /// Copied from [reactivateTask].
  const ReactivateTaskFamily();

  /// Görevi tekrar aktif yap
  ///
  /// Copied from [reactivateTask].
  ReactivateTaskProvider call(int taskId) {
    return ReactivateTaskProvider(taskId);
  }

  @override
  ReactivateTaskProvider getProviderOverride(
    covariant ReactivateTaskProvider provider,
  ) {
    return call(provider.taskId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'reactivateTaskProvider';
}

/// Görevi tekrar aktif yap
///
/// Copied from [reactivateTask].
class ReactivateTaskProvider extends AutoDisposeFutureProvider<bool> {
  /// Görevi tekrar aktif yap
  ///
  /// Copied from [reactivateTask].
  ReactivateTaskProvider(int taskId)
    : this._internal(
        (ref) => reactivateTask(ref as ReactivateTaskRef, taskId),
        from: reactivateTaskProvider,
        name: r'reactivateTaskProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$reactivateTaskHash,
        dependencies: ReactivateTaskFamily._dependencies,
        allTransitiveDependencies:
            ReactivateTaskFamily._allTransitiveDependencies,
        taskId: taskId,
      );

  ReactivateTaskProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.taskId,
  }) : super.internal();

  final int taskId;

  @override
  Override overrideWith(
    FutureOr<bool> Function(ReactivateTaskRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ReactivateTaskProvider._internal(
        (ref) => create(ref as ReactivateTaskRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        taskId: taskId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _ReactivateTaskProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ReactivateTaskProvider && other.taskId == taskId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, taskId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ReactivateTaskRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `taskId` of this provider.
  int get taskId;
}

class _ReactivateTaskProviderElement
    extends AutoDisposeFutureProviderElement<bool>
    with ReactivateTaskRef {
  _ReactivateTaskProviderElement(super.provider);

  @override
  int get taskId => (origin as ReactivateTaskProvider).taskId;
}

String _$deleteTaskHash() => r'1c712724a4057d89029cf25e7f3f44024ef87d9c';

/// Görevi sil
///
/// Copied from [deleteTask].
@ProviderFor(deleteTask)
const deleteTaskProvider = DeleteTaskFamily();

/// Görevi sil
///
/// Copied from [deleteTask].
class DeleteTaskFamily extends Family<AsyncValue<bool>> {
  /// Görevi sil
  ///
  /// Copied from [deleteTask].
  const DeleteTaskFamily();

  /// Görevi sil
  ///
  /// Copied from [deleteTask].
  DeleteTaskProvider call(int taskId) {
    return DeleteTaskProvider(taskId);
  }

  @override
  DeleteTaskProvider getProviderOverride(
    covariant DeleteTaskProvider provider,
  ) {
    return call(provider.taskId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'deleteTaskProvider';
}

/// Görevi sil
///
/// Copied from [deleteTask].
class DeleteTaskProvider extends AutoDisposeFutureProvider<bool> {
  /// Görevi sil
  ///
  /// Copied from [deleteTask].
  DeleteTaskProvider(int taskId)
    : this._internal(
        (ref) => deleteTask(ref as DeleteTaskRef, taskId),
        from: deleteTaskProvider,
        name: r'deleteTaskProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$deleteTaskHash,
        dependencies: DeleteTaskFamily._dependencies,
        allTransitiveDependencies: DeleteTaskFamily._allTransitiveDependencies,
        taskId: taskId,
      );

  DeleteTaskProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.taskId,
  }) : super.internal();

  final int taskId;

  @override
  Override overrideWith(
    FutureOr<bool> Function(DeleteTaskRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: DeleteTaskProvider._internal(
        (ref) => create(ref as DeleteTaskRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        taskId: taskId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _DeleteTaskProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is DeleteTaskProvider && other.taskId == taskId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, taskId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin DeleteTaskRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `taskId` of this provider.
  int get taskId;
}

class _DeleteTaskProviderElement extends AutoDisposeFutureProviderElement<bool>
    with DeleteTaskRef {
  _DeleteTaskProviderElement(super.provider);

  @override
  int get taskId => (origin as DeleteTaskProvider).taskId;
}

String _$taskFormControllerHash() =>
    r'f58d1a566b3a1fc0bd90e0921b26ebc2f692c1a7';

/// Görev form controller
///
/// Copied from [TaskFormController].
@ProviderFor(TaskFormController)
final taskFormControllerProvider =
    AutoDisposeNotifierProvider<TaskFormController, TaskFormState>.internal(
      TaskFormController.new,
      name: r'taskFormControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$taskFormControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$TaskFormController = AutoDisposeNotifier<TaskFormState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
