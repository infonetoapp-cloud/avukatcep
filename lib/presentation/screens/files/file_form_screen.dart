import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../providers/file_providers.dart';

class FileFormScreen extends ConsumerStatefulWidget {
  final int? fileId;

  const FileFormScreen({super.key, this.fileId});

  @override
  ConsumerState<FileFormScreen> createState() => _FileFormScreenState();
}

class _FileFormScreenState extends ConsumerState<FileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fileNumberController = TextEditingController();
  final _clientNameController = TextEditingController();
  final _courtNameController = TextEditingController();
  final _opposingPartyController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.fileId != null;

    if (_isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(fileFormControllerProvider.notifier).loadFile(widget.fileId!);
      });
    }
  }

  @override
  void dispose() {
    _fileNumberController.dispose();
    _clientNameController.dispose();
    _courtNameController.dispose();
    _opposingPartyController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(fileFormControllerProvider);
    final formController = ref.read(fileFormControllerProvider.notifier);

    // Sync controllers with form state
    _syncControllers(formState);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Dosyayı Düzenle' : 'Yeni Dosya'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            formController.reset();
            context.pop();
          },
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Color Tag
            Text(
              'Renk Etiketi',
              style: AppTypography.labelMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            _buildColorTagSelector(formState, formController),
            const SizedBox(height: 24),

            // File Number
            _buildTextField(
              controller: _fileNumberController,
              label: 'Dosya Numarası *',
              hint: 'Örn: 2024/123 E.',
              icon: Icons.folder_rounded,
              onChanged: formController.setFileNumber,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Dosya numarası zorunludur';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Client Name
            _buildTextField(
              controller: _clientNameController,
              label: 'Müvekkil Adı *',
              hint: 'Örn: Ahmet Yılmaz',
              icon: Icons.person_rounded,
              onChanged: formController.setClientName,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Müvekkil adı zorunludur';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Opposing Party
            _buildTextField(
              controller: _opposingPartyController,
              label: 'Karşı Taraf',
              hint: 'Örn: XYZ Ltd. Şti.',
              icon: Icons.person_outline_rounded,
              onChanged: formController.setOpposingParty,
            ),
            const SizedBox(height: 16),

            // Court Name
            _buildTextField(
              controller: _courtNameController,
              label: 'Mahkeme / Kurum',
              hint: 'Örn: İstanbul 1. Asliye Hukuk Mahkemesi',
              icon: Icons.account_balance_rounded,
              onChanged: formController.setCourtName,
            ),
            const SizedBox(height: 16),

            // Description
            _buildTextField(
              controller: _descriptionController,
              label: 'Açıklama',
              hint: 'Dosya hakkında notlar...',
              icon: Icons.notes_rounded,
              maxLines: 3,
              onChanged: formController.setDescription,
            ),
            const SizedBox(height: 24),

            // Error message
            if (formState.error != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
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

  void _syncControllers(FileFormState formState) {
    if (formState.fileNumber.isNotEmpty && 
        _fileNumberController.text != formState.fileNumber) {
      _fileNumberController.text = formState.fileNumber;
    }
    if (formState.clientName.isNotEmpty && 
        _clientNameController.text != formState.clientName) {
      _clientNameController.text = formState.clientName;
    }
    if (formState.courtName.isNotEmpty && 
        _courtNameController.text != formState.courtName) {
      _courtNameController.text = formState.courtName;
    }
    if (formState.opposingParty.isNotEmpty && 
        _opposingPartyController.text != formState.opposingParty) {
      _opposingPartyController.text = formState.opposingParty;
    }
    if (formState.description.isNotEmpty && 
        _descriptionController.text != formState.description) {
      _descriptionController.text = formState.description;
    }
  }

  Widget _buildColorTagSelector(FileFormState state, FileFormController controller) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        // No color option
        GestureDetector(
          onTap: () => controller.setColorTag(null),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: state.colorTag == null
                    ? AppColors.accent
                    : Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                width: state.colorTag == null ? 2 : 1,
              ),
            ),
            child: Icon(
              Icons.block,
              size: 18,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ),
        ...ColorTagPresets.colors.map((color) {
          final isSelected = state.colorTag == color;
          return GestureDetector(
            onTap: () => controller.setColorTag(color),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Color(int.parse(color.replaceFirst('#', '0xFF'))),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.transparent,
                  width: 2,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Color(int.parse(color.replaceFirst('#', '0xFF')))
                              .withValues(alpha: 0.5),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : null,
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Function(String) onChanged,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.accent,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: AppColors.danger,
              ),
            ),
          ),
          validator: validator,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final formController = ref.read(fileFormControllerProvider.notifier);
    
    if (_isEditing) {
      final success = await formController.update(widget.fileId!);
      if (success && mounted) {
        formController.reset();
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dosya güncellendi')),
        );
      }
    } else {
      final fileId = await formController.submit();
      if (fileId != null && mounted) {
        formController.reset();
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dosya oluşturuldu')),
        );
      }
    }
  }
}
