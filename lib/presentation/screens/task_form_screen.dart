import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/database/database.dart';
import '../providers/task_providers.dart';

class TaskFormScreen extends ConsumerStatefulWidget {
  final int? taskId;
  final int? fileId;

  const TaskFormScreen({super.key, this.taskId, this.fileId});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.taskId != null;
    
    if (_isEditing) {
      // Mevcut görevi yükle
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(taskFormControllerProvider.notifier).loadTask(widget.taskId!);
      });
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(taskFormControllerProvider);
    final formController = ref.read(taskFormControllerProvider.notifier);

    // Controller'ı form state ile senkronize et
    if (formState.description.isNotEmpty && _descriptionController.text != formState.description) {
      _descriptionController.text = formState.description;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Görevi Düzenle' : 'Yeni Görev'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            formController.reset();
            context.pop();
          },
        ),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _showDeleteConfirmation(),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Açıklama
            Text(
              'Görev Açıklaması',
              style: AppTypography.labelMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Örn: Cevap dilekçesi hazırla',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Açıklama zorunludur';
                }
                return null;
              },
              onChanged: formController.setDescription,
            ),
            const SizedBox(height: 24),

            // Bildirim Türü
            Text(
              'Tebliğ Türü',
              style: AppTypography.labelMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            _buildNotificationTypeSelector(formState, formController),
            const SizedBox(height: 24),

            // Tebliğ Tarihi
            Text(
              'Tebliğ Tarihi',
              style: AppTypography.labelMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            _buildDatePicker(
              context,
              value: formState.startDate,
              hint: 'Tebliğ tarihini seçin',
              onTap: () => _selectDate(
                context,
                initialDate: formState.startDate ?? DateTime.now(),
                onSelected: formController.setStartDate,
              ),
            ),
            const SizedBox(height: 24),

            // Süre Tipi Toggle
            _buildStrictToggle(formState, formController),
            const SizedBox(height: 24),

            // Süre (gün)
            Text(
              'Süre (Gün)',
              style: AppTypography.labelMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            _buildDurationSelector(formState, formController),
            const SizedBox(height: 24),

            // Hesaplanan Son Tarih
            if (formState.dueDate != null) ...[
              _buildCalculatedDueDate(formState),
              const SizedBox(height: 24),
            ],

            // Hata mesajı
            if (formState.error != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: AppColors.danger, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        formState.error!,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: formState.isSubmitting ? null : _submit,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.accent,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: formState.isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    _isEditing ? 'Güncelle' : 'Kaydet',
                    style: AppTypography.button,
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationTypeSelector(TaskFormState state, TaskFormController controller) {
    return Row(
      children: [
        Expanded(
          child: _NotificationTypeOption(
            title: 'UETS',
            subtitle: '15 gün',
            icon: Icons.email_rounded,
            isSelected: state.notificationType == NotificationType.uets,
            onTap: () => controller.setNotificationType(NotificationType.uets),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _NotificationTypeOption(
            title: 'Fiziki',
            subtitle: '7 gün',
            icon: Icons.local_post_office_rounded,
            isSelected: state.notificationType == NotificationType.physical,
            onTap: () => controller.setNotificationType(NotificationType.physical),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _NotificationTypeOption(
            title: 'Manuel',
            subtitle: 'Özel',
            icon: Icons.edit_rounded,
            isSelected: state.notificationType == NotificationType.manual,
            onTap: () => controller.setNotificationType(NotificationType.manual),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker(
    BuildContext context, {
    required DateTime? value,
    required String hint,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              color: AppColors.accent,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              value != null
                  ? '${value.day.toString().padLeft(2, '0')}.${value.month.toString().padLeft(2, '0')}.${value.year}'
                  : hint,
              style: AppTypography.bodyMedium.copyWith(
                color: value != null
                    ? Theme.of(context).colorScheme.onSurface
                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStrictToggle(TaskFormState state, TaskFormController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kesin Süre',
                  style: AppTypography.labelLarge.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  state.strictDeadline
                      ? 'Tatil günleri dahil (takvim günü)'
                      : 'Hafta sonları ve tatiller hariç (iş günü)',
                  style: AppTypography.caption.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: state.strictDeadline,
            onChanged: controller.setStrictDeadline,
            activeTrackColor: AppColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _buildDurationSelector(TaskFormState state, TaskFormController controller) {
    final presets = [7, 10, 15, 30];
    
    return Column(
      children: [
        // Preset butonları
        Row(
          children: presets.map((days) {
            final isSelected = state.durationDays == days;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: days != presets.last ? 8 : 0),
                child: InkWell(
                  onTap: () => controller.setDurationDays(days),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accent
                          : Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$days gün',
                      style: AppTypography.labelMedium.copyWith(
                        color: isSelected
                            ? Colors.white
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        
        // Manuel giriş (sadece manuel modda)
        if (state.notificationType == NotificationType.manual)
          TextFormField(
            initialValue: state.durationDays.toString(),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: 'Özel süre girin',
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              suffixText: 'gün',
            ),
            onChanged: (value) {
              final days = int.tryParse(value);
              if (days != null && days > 0) {
                controller.setDurationDays(days);
              }
            },
          ),
      ],
    );
  }

  Widget _buildCalculatedDueDate(TaskFormState state) {
    final now = DateTime.now();
    final daysLeft = state.dueDate!.difference(now).inDays;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accent.withValues(alpha: 0.1),
            AppColors.accent.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.event_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Son Tarih',
                  style: AppTypography.caption,
                ),
                Text(
                  '${state.dueDate!.day.toString().padLeft(2, '0')}.${state.dueDate!.month.toString().padLeft(2, '0')}.${state.dueDate!.year}',
                  style: AppTypography.heading2.copyWith(
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$daysLeft gün',
              style: AppTypography.labelMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(
    BuildContext context, {
    required DateTime initialDate,
    required Function(DateTime) onSelected,
  }) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.accent,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (date != null) {
      onSelected(date);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    final formController = ref.read(taskFormControllerProvider.notifier);
    final taskId = await formController.submit();
    
    if (taskId != null && mounted) {
      formController.reset();
      context.pop();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? 'Görev güncellendi' : 'Görev oluşturuldu'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Görevi Sil'),
        content: const Text('Bu görevi silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final navigator = Navigator.of(this.context);
              await ref.read(deleteTaskProvider(widget.taskId!).future);
              if (mounted) {
                navigator.pop();
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}

/// Bildirim türü seçim kartı
class _NotificationTypeOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NotificationTypeOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accent
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.accent
                : Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppColors.accent,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: AppTypography.labelMedium.copyWith(
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              subtitle,
              style: AppTypography.caption.copyWith(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.8)
                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
