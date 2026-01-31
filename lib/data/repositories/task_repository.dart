import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database.dart';

/// Task Repository - Görev CRUD işlemleri
class TaskRepository {
  final AppDatabase _db;

  TaskRepository(this._db);

  // ============ CREATE ============

  /// Yeni görev oluştur
  Future<int> createTask({
    required String description,
    required DateTime startDate,
    required DateTime dueDate,
    required int durationDays,
    required bool strictDeadline,
    required NotificationType notificationType,
    int? fileId,
    int reminderTime = 540, // 09:00
    bool dailyReminder = true,
  }) async {
    return await _db.createTask(TasksCompanion(
      description: Value(description),
      startDate: Value(startDate),
      dueDate: Value(dueDate),
      durationDays: Value(durationDays),
      strictDeadline: Value(strictDeadline),
      notificationType: Value(notificationType),
      fileId: Value(fileId),
      reminderTime: Value(reminderTime),
      dailyReminder: Value(dailyReminder),
      status: const Value(TaskStatus.active),
      createdAt: Value(DateTime.now()),
    ));
  }

  // ============ READ ============

  /// Tüm aktif görevleri getir
  Future<List<Task>> getActiveTasks() => _db.getActiveTasks();

  /// Gecikmiş görevleri getir
  Future<List<Task>> getOverdueTasks() => _db.getOverdueTasks();

  /// Bugün biten görevleri getir
  Future<List<Task>> getTodayTasks() => _db.getTodayTasks();

  /// Acil görevleri getir (3 gün içinde)
  Future<List<Task>> getUrgentTasks() => _db.getUrgentTasks();

  /// Tek görev getir
  Future<Task?> getTaskById(int id) async {
    final query = _db.select(_db.tasks)..where((t) => t.id.equals(id));
    final results = await query.get();
    return results.isNotEmpty ? results.first : null;
  }

  /// Dosyaya ait görevleri getir
  Future<List<Task>> getTasksForFile(int fileId) async {
    final query = _db.select(_db.tasks)
      ..where((t) => t.fileId.equals(fileId))
      ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]);
    return query.get();
  }

  /// Tamamlanmış görevleri getir
  Future<List<Task>> getCompletedTasks({int limit = 50}) async {
    final query = _db.select(_db.tasks)
      ..where((t) => t.status.equalsValue(TaskStatus.completed))
      ..orderBy([(t) => OrderingTerm.desc(t.completedAt)])
      ..limit(limit);
    return query.get();
  }

  /// Genel arama (açıklama)
  Future<List<Task>> search(String query) async {
    final searchQuery = _db.select(_db.tasks)
      ..where((t) => t.description.contains(query))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return searchQuery.get();
  }

  // ============ UPDATE ============

  /// Görevi güncelle
  Future<bool> updateTask({
    required int id,
    String? description,
    DateTime? startDate,
    DateTime? dueDate,
    int? durationDays,
    bool? strictDeadline,
    NotificationType? notificationType,
    int? fileId,
    int? reminderTime,
    bool? dailyReminder,
  }) async {
    final query = _db.update(_db.tasks)..where((t) => t.id.equals(id));
    
    final companion = TasksCompanion(
      description: description != null ? Value(description) : const Value.absent(),
      startDate: startDate != null ? Value(startDate) : const Value.absent(),
      dueDate: dueDate != null ? Value(dueDate) : const Value.absent(),
      durationDays: durationDays != null ? Value(durationDays) : const Value.absent(),
      strictDeadline: strictDeadline != null ? Value(strictDeadline) : const Value.absent(),
      notificationType: notificationType != null ? Value(notificationType) : const Value.absent(),
      fileId: fileId != null ? Value(fileId) : const Value.absent(),
      reminderTime: reminderTime != null ? Value(reminderTime) : const Value.absent(),
      dailyReminder: dailyReminder != null ? Value(dailyReminder) : const Value.absent(),
      updatedAt: Value(DateTime.now()),
    );
    
    final rowsAffected = await query.write(companion);
    return rowsAffected > 0;
  }

  /// Görevi tamamla
  Future<bool> completeTask(int id) async {
    final result = await _db.completeTask(id);
    return result > 0;
  }

  /// Görevi tekrar aktif yap
  Future<bool> reactivateTask(int id) async {
    final query = _db.update(_db.tasks)..where((t) => t.id.equals(id));
    final rowsAffected = await query.write(TasksCompanion(
      status: const Value(TaskStatus.active),
      completedAt: const Value(null),
      updatedAt: Value(DateTime.now()),
    ));
    return rowsAffected > 0;
  }

  // ============ DELETE ============

  /// Görevi sil (iptal et)
  Future<bool> cancelTask(int id) async {
    final query = _db.update(_db.tasks)..where((t) => t.id.equals(id));
    final rowsAffected = await query.write(TasksCompanion(
      status: const Value(TaskStatus.cancelled),
      updatedAt: Value(DateTime.now()),
    ));
    return rowsAffected > 0;
  }

  /// Görevi kalıcı olarak sil
  Future<bool> deleteTask(int id) async {
    final query = _db.delete(_db.tasks)..where((t) => t.id.equals(id));
    final rowsAffected = await query.go();
    return rowsAffected > 0;
  }

  // ============ STATISTICS ============

  /// Dashboard istatistikleri
  Future<DashboardStats> getDashboardStats() async {
    final stats = await _db.getDashboardStats();
    return DashboardStats(
      total: stats['total'] ?? 0,
      overdue: stats['overdue'] ?? 0,
      today: stats['today'] ?? 0,
      urgent: stats['urgent'] ?? 0,
    );
  }

  // ============ STREAMS ============

  /// Aktif görevleri dinle (reaktif)
  Stream<List<Task>> watchActiveTasks() {
    final query = _db.select(_db.tasks)
      ..where((t) => t.status.equalsValue(TaskStatus.active))
      ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]);
    return query.watch();
  }

  /// Gecikmiş görevleri dinle
  Stream<List<Task>> watchOverdueTasks() {
    final now = DateTime.now();
    final query = _db.select(_db.tasks)
      ..where((t) => 
        t.status.equalsValue(TaskStatus.active) & 
        t.dueDate.isSmallerThanValue(now))
      ..orderBy([(t) => OrderingTerm.asc(t.dueDate)]);
    return query.watch();
  }

  /// Dashboard istatistiklerini dinle
  Stream<DashboardStats> watchDashboardStats() {
    // Tüm aktif görevleri dinle ve istatistikleri hesapla
    final query = _db.select(_db.tasks)
      ..where((t) => t.status.equalsValue(TaskStatus.active));
    
    return query.watch().map((tasks) {
      final now = DateTime.now();
      int overdue = 0;
      int today = 0;
      int urgent = 0;

      for (final task in tasks) {
        final dueDate = task.dueDate;
        final daysLeft = dueDate.difference(now).inDays;
        final isToday = dueDate.year == now.year && 
                        dueDate.month == now.month && 
                        dueDate.day == now.day;

        if (dueDate.isBefore(now) && !isToday) {
          overdue++;
        } else if (isToday) {
          today++;
        } else if (daysLeft <= 3) {
          urgent++;
        }
      }

      return DashboardStats(
        total: tasks.length,
        overdue: overdue,
        today: today,
        urgent: urgent,
      );
    });
  }
}

/// Dashboard istatistikleri
class DashboardStats {
  final int total;
  final int overdue;
  final int today;
  final int urgent;

  DashboardStats({
    required this.total,
    required this.overdue,
    required this.today,
    required this.urgent,
  });

  /// Normal görevler (acil olmayan)
  int get normal => total - overdue - today - urgent;

  /// Kritik görev sayısı (gecikmiş + bugün)
  int get critical => overdue + today;
}

/// TaskRepository Provider
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository(AppDatabase.instance);
});
