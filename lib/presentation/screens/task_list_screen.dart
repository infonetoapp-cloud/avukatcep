import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/constants/app_routes.dart';
import '../../data/database/database.dart';
import '../providers/task_providers.dart';
import '../widgets/task_card.dart';

/// Görev filtresi
enum TaskFilter {
  all,      // Tümü
  overdue,  // Gecikmiş
  today,    // Bugün
  upcoming, // Yaklaşan
  completed,// Tamamlanan
}

/// Aktif filtre provider
final taskFilterProvider = StateProvider<TaskFilter>((ref) => TaskFilter.all);

class TaskListScreen extends ConsumerWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    final activeTasksAsync = ref.watch(activeTasksProvider);
    final completedTasksAsync = ref.watch(completedTasksProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Görevler',
          style: AppTypography.heading2.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort_rounded),
            onPressed: () => _showSortOptions(context, ref),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton(
          onPressed: () => context.push(AppRoutes.taskForm),
          backgroundColor: AppColors.accent,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ),
      ),
      body: Column(
        children: [
          // Filter chips
          _buildFilterChips(context, ref, filter),
          
          // Task list
          Expanded(
            child: filter == TaskFilter.completed
                ? _buildCompletedList(completedTasksAsync, ref, context)
                : _buildActiveList(activeTasksAsync, ref, context, filter),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, WidgetRef ref, TaskFilter currentFilter) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: TaskFilter.values.map((filter) {
          final isSelected = currentFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(_getFilterLabel(filter)),
              selected: isSelected,
              onSelected: (_) {
                ref.read(taskFilterProvider.notifier).state = filter;
              },
              backgroundColor: Theme.of(context).colorScheme.surface,
              selectedColor: AppColors.accent.withValues(alpha: 0.2),
              checkmarkColor: AppColors.accent,
              labelStyle: AppTypography.labelMedium.copyWith(
                color: isSelected
                    ? AppColors.accent
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActiveList(
    AsyncValue<List<Task>> tasksAsync,
    WidgetRef ref,
    BuildContext context,
    TaskFilter filter,
  ) {
    return tasksAsync.when(
      data: (allTasks) {
        final tasks = _filterTasks(allTasks, filter);
        
        if (tasks.isEmpty) {
          return _buildEmptyState(context, filter);
        }

        // Görevleri kategorilere ayır
        final now = DateTime.now();
        final overdue = <Task>[];
        final today = <Task>[];
        final upcoming = <Task>[];

        for (final task in tasks) {
          final isToday = task.dueDate.year == now.year &&
              task.dueDate.month == now.month &&
              task.dueDate.day == now.day;
          final isOverdue = task.dueDate.isBefore(DateTime(now.year, now.month, now.day));

          if (isOverdue) {
            overdue.add(task);
          } else if (isToday) {
            today.add(task);
          } else {
            upcoming.add(task);
          }
        }

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            if (overdue.isNotEmpty) ...[
              _buildSectionHeader(context, 'Gecikmiş', overdue.length, AppColors.danger),
              ...overdue.map((task) => _buildTaskItem(context, ref, task, isOverdue: true)),
            ],
            if (today.isNotEmpty) ...[
              _buildSectionHeader(context, 'Bugün', today.length, AppColors.warning),
              ...today.map((task) => _buildTaskItem(context, ref, task)),
            ],
            if (upcoming.isNotEmpty) ...[
              _buildSectionHeader(context, 'Yaklaşan', upcoming.length, AppColors.accent),
              ...upcoming.map((task) => _buildTaskItem(context, ref, task)),
            ],
            const SizedBox(height: 100),
          ],
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (e, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppColors.danger),
            const SizedBox(height: 16),
            Text('Görevler yüklenemedi', style: AppTypography.bodyMedium),
            const SizedBox(height: 8),
            Text(e.toString(), style: AppTypography.caption),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedList(
    AsyncValue<List<Task>> tasksAsync,
    WidgetRef ref,
    BuildContext context,
  ) {
    return tasksAsync.when(
      data: (tasks) {
        if (tasks.isEmpty) {
          return _buildEmptyState(context, TaskFilter.completed);
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: tasks.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return _buildSectionHeader(
                context,
                'Tamamlanan Görevler',
                tasks.length,
                AppColors.success,
              );
            }
            
            final task = tasks[index - 1];
            return _buildCompletedTaskItem(context, ref, task);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Hata: $e')),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: AppTypography.labelLarge.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              count.toString(),
              style: AppTypography.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskItem(BuildContext context, WidgetRef ref, Task task, {bool isOverdue = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TaskCard(
        task: task,
        isOverdue: isOverdue,
        onTap: () => _showTaskDetails(context, ref, task),
        onComplete: () async {
          await ref.read(completeTaskProvider(task.id).future);
        },
      ),
    );
  }

  Widget _buildCompletedTaskItem(BuildContext context, WidgetRef ref, Task task) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Opacity(
        opacity: 0.7,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.success,
                ),
                child: const Icon(Icons.check, size: 16, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.description,
                      style: AppTypography.bodyMedium.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    if (task.completedAt != null)
                      Text(
                        'Tamamlandı: ${_formatDate(task.completedAt!)}',
                        style: AppTypography.caption,
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 20),
                onPressed: () async {
                  await ref.read(reactivateTaskProvider(task.id).future);
                },
                tooltip: 'Tekrar aktif yap',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, TaskFilter filter) {
    String message;
    IconData icon;
    Color color;

    switch (filter) {
      case TaskFilter.overdue:
        message = 'Gecikmiş görev yok! 🎉';
        icon = Icons.celebration_rounded;
        color = AppColors.success;
        break;
      case TaskFilter.today:
        message = 'Bugün için görev yok';
        icon = Icons.today_rounded;
        color = AppColors.accent;
        break;
      case TaskFilter.completed:
        message = 'Henüz tamamlanan görev yok';
        icon = Icons.task_alt_rounded;
        color = AppColors.textTertiary;
        break;
      default:
        message = 'Henüz görev yok';
        icon = Icons.add_task_rounded;
        color = AppColors.accent;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: color.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(
            message,
            style: AppTypography.heading3.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          if (filter == TaskFilter.all) ...[
            const SizedBox(height: 8),
            Text(
              'Yeni görev eklemek için + butonuna basın',
              style: AppTypography.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  List<Task> _filterTasks(List<Task> tasks, TaskFilter filter) {
    final now = DateTime.now();
    
    switch (filter) {
      case TaskFilter.all:
        return tasks;
      case TaskFilter.overdue:
        return tasks.where((t) => 
          t.dueDate.isBefore(DateTime(now.year, now.month, now.day))
        ).toList();
      case TaskFilter.today:
        return tasks.where((t) =>
          t.dueDate.year == now.year &&
          t.dueDate.month == now.month &&
          t.dueDate.day == now.day
        ).toList();
      case TaskFilter.upcoming:
        return tasks.where((t) =>
          t.dueDate.isAfter(DateTime(now.year, now.month, now.day))
        ).toList();
      case TaskFilter.completed:
        return tasks; // Bu durumda farklı provider kullanılıyor
    }
  }

  String _getFilterLabel(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return 'Tümü';
      case TaskFilter.overdue:
        return 'Gecikmiş';
      case TaskFilter.today:
        return 'Bugün';
      case TaskFilter.upcoming:
        return 'Yaklaşan';
      case TaskFilter.completed:
        return 'Tamamlanan';
    }
  }

  void _showTaskDetails(BuildContext context, WidgetRef ref, Task task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TaskDetailSheet(task: task),
    );
  }

  void _showSortOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sıralama', style: AppTypography.heading3),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.arrow_upward),
              title: const Text('Son tarihe göre (yakın)'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.arrow_downward),
              title: const Text('Son tarihe göre (uzak)'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Oluşturulma tarihine göre'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}

/// Task Detail Bottom Sheet
class TaskDetailSheet extends ConsumerWidget {
  final Task task;

  const TaskDetailSheet({super.key, required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final daysLeft = task.dueDate.difference(now).inDays;
    final isOverdue = task.dueDate.isBefore(DateTime(now.year, now.month, now.day));
    final isToday = task.dueDate.year == now.year && 
                    task.dueDate.month == now.month && 
                    task.dueDate.day == now.day;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isOverdue
                  ? AppColors.danger
                  : isToday
                      ? AppColors.warning
                      : daysLeft <= 3
                          ? AppColors.accent
                          : AppColors.success,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isOverdue
                  ? '${-daysLeft} GÜN GECİKMİŞ'
                  : isToday
                      ? 'BUGÜN SON GÜN'
                      : '$daysLeft GÜN KALDI',
              style: AppTypography.badge,
            ),
          ),
          const SizedBox(height: 16),

          // Description
          Text(
            task.description,
            style: AppTypography.heading2.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),

          // Details
          _buildDetailRow(
            context,
            Icons.calendar_today_rounded,
            'Başlangıç',
            _formatDate(task.startDate),
          ),
          _buildDetailRow(
            context,
            Icons.event_rounded,
            'Son Tarih',
            _formatDate(task.dueDate),
          ),
          _buildDetailRow(
            context,
            task.notificationType == NotificationType.uets
                ? Icons.email_rounded
                : Icons.local_post_office_rounded,
            'Tebliğ Türü',
            task.notificationType == NotificationType.uets
                ? 'UETS (Elektronik)'
                : task.notificationType == NotificationType.physical
                    ? 'Fiziki Tebligat'
                    : 'Manuel',
          ),
          _buildDetailRow(
            context,
            Icons.timer_rounded,
            'Süre Tipi',
            task.strictDeadline ? 'Kesin Süre (Tatil dahil)' : 'Normal Süre (İş günü)',
          ),
          const SizedBox(height: 24),

          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    context.push('${AppRoutes.taskForm}?id=${task.id}');
                  },
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Düzenle'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    await ref.read(completeTaskProvider(task.id).future);
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Tamamla'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.success,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.accent),
          const SizedBox(width: 12),
          Text(
            label,
            style: AppTypography.bodySmall,
          ),
          const Spacer(),
          Text(
            value,
            style: AppTypography.labelMedium.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }
}
