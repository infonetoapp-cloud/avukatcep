import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/database/database.dart';
import '../../data/repositories/task_repository.dart';

part 'task_providers.g.dart';

// ============ DASHBOARD STATS ============

/// Dashboard istatistikleri - Reaktif
@riverpod
Stream<DashboardStats> dashboardStats(Ref ref) {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.watchDashboardStats();
}

// ============ TASK LISTS ============

/// Tüm aktif görevler - Reaktif
@riverpod
Stream<List<Task>> activeTasks(Ref ref) {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.watchActiveTasks();
}

/// Gecikmiş görevler - Reaktif
@riverpod
Stream<List<Task>> overdueTasks(Ref ref) {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.watchOverdueTasks();
}

/// Tamamlanmış görevler
@riverpod
Future<List<Task>> completedTasks(Ref ref) async {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.getCompletedTasks();
}

/// Bugün biten görevler
@riverpod
Future<List<Task>> todayTasks(Ref ref) async {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.getTodayTasks();
}

/// Acil görevler (3 gün içinde)
@riverpod
Future<List<Task>> urgentTasks(Ref ref) async {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.getUrgentTasks();
}

// ============ SINGLE TASK ============

/// Tek görev getir
@riverpod
Future<Task?> taskById(Ref ref, int id) async {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.getTaskById(id);
}

// ============ TASK FORM STATE ============

/// Görev form state'i
class TaskFormState {
  final String description;
  final DateTime? startDate;
  final DateTime? dueDate;
  final int durationDays;
  final bool strictDeadline;
  final NotificationType notificationType;
  final int? fileId;
  final bool isSubmitting;
  final String? error;

  const TaskFormState({
    this.description = '',
    this.startDate,
    this.dueDate,
    this.durationDays = 15,
    this.strictDeadline = true,
    this.notificationType = NotificationType.uets,
    this.fileId,
    this.isSubmitting = false,
    this.error,
  });

  TaskFormState copyWith({
    String? description,
    DateTime? startDate,
    DateTime? dueDate,
    int? durationDays,
    bool? strictDeadline,
    NotificationType? notificationType,
    int? fileId,
    bool? isSubmitting,
    String? error,
  }) {
    return TaskFormState(
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      durationDays: durationDays ?? this.durationDays,
      strictDeadline: strictDeadline ?? this.strictDeadline,
      notificationType: notificationType ?? this.notificationType,
      fileId: fileId ?? this.fileId,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
    );
  }

  /// Form geçerli mi?
  bool get isValid => description.isNotEmpty && startDate != null && dueDate != null;

  /// Varsayılan süre (bildirim türüne göre)
  static int getDefaultDuration(NotificationType type) {
    switch (type) {
      case NotificationType.uets:
        return 15; // UETS: 15 gün
      case NotificationType.physical:
        return 7; // Fiziki: 7 gün
      case NotificationType.manual:
        return 15; // Manuel: 15 gün varsayılan
    }
  }
}

/// Görev form controller
@riverpod
class TaskFormController extends _$TaskFormController {
  @override
  TaskFormState build() {
    return const TaskFormState();
  }

  /// Mevcut görevi yükle (düzenleme modu)
  Future<void> loadTask(int taskId) async {
    final repository = ref.read(taskRepositoryProvider);
    final task = await repository.getTaskById(taskId);
    
    if (task != null) {
      state = TaskFormState(
        description: task.description,
        startDate: task.startDate,
        dueDate: task.dueDate,
        durationDays: task.durationDays,
        strictDeadline: task.strictDeadline,
        notificationType: NotificationType.values[task.notificationType.index],
        fileId: task.fileId,
      );
    }
  }

  /// Açıklama güncelle
  void setDescription(String value) {
    state = state.copyWith(description: value);
  }

  /// Başlangıç tarihi güncelle
  void setStartDate(DateTime value) {
    state = state.copyWith(startDate: value);
    // Son tarihi otomatik hesapla
    _recalculateDueDate();
  }

  /// Süre güncelle
  void setDurationDays(int value) {
    state = state.copyWith(durationDays: value);
    _recalculateDueDate();
  }

  /// Kesin süre toggle
  void setStrictDeadline(bool value) {
    state = state.copyWith(strictDeadline: value);
    _recalculateDueDate();
  }

  /// Bildirim türü güncelle
  void setNotificationType(NotificationType value) {
    final defaultDuration = TaskFormState.getDefaultDuration(value);
    state = state.copyWith(
      notificationType: value,
      durationDays: defaultDuration,
    );
    _recalculateDueDate();
  }

  /// Dosya ID güncelle
  void setFileId(int? value) {
    state = state.copyWith(fileId: value);
  }

  /// Son tarihi yeniden hesapla
  void _recalculateDueDate() {
    if (state.startDate == null) return;
    
    final dueDateCalculator = ref.read(dueDateCalculatorProvider);
    final dueDate = dueDateCalculator.calculate(
      startDate: state.startDate!,
      durationDays: state.durationDays,
      strictDeadline: state.strictDeadline,
    );
    
    state = state.copyWith(dueDate: dueDate);
  }

  /// Manuel son tarih ayarla
  void setDueDate(DateTime value) {
    state = state.copyWith(dueDate: value);
  }

  /// Formu sıfırla
  void reset() {
    state = const TaskFormState();
  }

  /// Görevi kaydet
  Future<int?> submit() async {
    if (!state.isValid) {
      state = state.copyWith(error: 'Lütfen tüm alanları doldurun');
      return null;
    }

    state = state.copyWith(isSubmitting: true, error: null);

    try {
      final repository = ref.read(taskRepositoryProvider);
      final taskId = await repository.createTask(
        description: state.description,
        startDate: state.startDate!,
        dueDate: state.dueDate!,
        durationDays: state.durationDays,
        strictDeadline: state.strictDeadline,
        notificationType: state.notificationType,
        fileId: state.fileId,
      );

      state = state.copyWith(isSubmitting: false);
      
      // Listeleri yenile
      ref.invalidate(activeTasksProvider);
      ref.invalidate(dashboardStatsProvider);
      
      return taskId;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Görev kaydedilemedi: $e',
      );
      return null;
    }
  }
}

// ============ DUE DATE CALCULATOR ============

/// Son tarih hesaplayıcı
class DueDateCalculator {
  /// Son tarihi hesapla
  DateTime calculate({
    required DateTime startDate,
    required int durationDays,
    required bool strictDeadline,
  }) {
    if (strictDeadline) {
      // Kesin süre: Tatil günleri dahil (takvim günü)
      return startDate.add(Duration(days: durationDays));
    } else {
      // Normal süre: Hafta sonları ve resmi tatiller hariç (iş günü)
      return _addBusinessDays(startDate, durationDays);
    }
  }

  /// İş günü ekle (hafta sonları ve tatiller hariç)
  DateTime _addBusinessDays(DateTime startDate, int businessDays) {
    DateTime current = startDate;
    int addedDays = 0;

    while (addedDays < businessDays) {
      current = current.add(const Duration(days: 1));
      
      // Hafta sonu kontrolü
      if (current.weekday == DateTime.saturday || 
          current.weekday == DateTime.sunday) {
        continue;
      }
      
      // Resmi tatil kontrolü
      if (_isPublicHoliday(current)) {
        continue;
      }
      
      addedDays++;
    }

    return current;
  }

  /// Resmi tatil kontrolü (Türkiye)
  bool _isPublicHoliday(DateTime date) {
    // Sabit tarihli resmi tatiller
    final fixedHolidays = [
      DateTime(date.year, 1, 1),   // Yılbaşı
      DateTime(date.year, 4, 23),  // Ulusal Egemenlik ve Çocuk Bayramı
      DateTime(date.year, 5, 1),   // Emek ve Dayanışma Günü
      DateTime(date.year, 5, 19),  // Atatürk'ü Anma, Gençlik ve Spor Bayramı
      DateTime(date.year, 7, 15),  // Demokrasi ve Milli Birlik Günü
      DateTime(date.year, 8, 30),  // Zafer Bayramı
      DateTime(date.year, 10, 29), // Cumhuriyet Bayramı
    ];

    for (final holiday in fixedHolidays) {
      if (date.year == holiday.year && 
          date.month == holiday.month && 
          date.day == holiday.day) {
        return true;
      }
    }

    // Dini bayramlar (Hicri takvime göre değişir - yaklaşık tarihler)
    // Bu tarihler her yıl güncellenmeli veya Hicri takvim hesabı yapılmalı
    // Şimdilik basit tutuyoruz, gerçek uygulamada API veya hesaplama kullanılmalı
    
    return false;
  }
}

/// DueDateCalculator Provider
final dueDateCalculatorProvider = Provider<DueDateCalculator>((ref) {
  return DueDateCalculator();
});

// ============ TASK ACTIONS ============

/// Görev tamamla
@riverpod
Future<bool> completeTask(Ref ref, int taskId) async {
  final repository = ref.read(taskRepositoryProvider);
  final result = await repository.completeTask(taskId);
  
  if (result) {
    ref.invalidate(activeTasksProvider);
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(overdueTasksProvider);
  }
  
  return result;
}

/// Görevi tekrar aktif yap
@riverpod
Future<bool> reactivateTask(Ref ref, int taskId) async {
  final repository = ref.read(taskRepositoryProvider);
  final result = await repository.reactivateTask(taskId);
  
  if (result) {
    ref.invalidate(activeTasksProvider);
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(completedTasksProvider);
  }
  
  return result;
}

/// Görevi sil
@riverpod
Future<bool> deleteTask(Ref ref, int taskId) async {
  final repository = ref.read(taskRepositoryProvider);
  final result = await repository.deleteTask(taskId);
  
  if (result) {
    ref.invalidate(activeTasksProvider);
    ref.invalidate(dashboardStatsProvider);
    ref.invalidate(completedTasksProvider);
  }
  
  return result;
}
