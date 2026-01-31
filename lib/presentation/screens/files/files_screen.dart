import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/database/database.dart';
import '../../../data/repositories/file_repository.dart';
import '../../providers/file_providers.dart';
import '../../widgets/file_card.dart';

class FilesScreen extends ConsumerStatefulWidget {
  const FilesScreen({super.key});

  @override
  ConsumerState<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends ConsumerState<FilesScreen> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(fileFilterProvider);
    final filesAsync = ref.watch(filteredFilesProvider);
    final statsAsync = ref.watch(fileStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? _buildSearchField()
            : Text(
                'Dosyalar',
                style: AppTypography.heading2.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  ref.read(fileSearchQueryProvider.notifier).state = '';
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.sort_rounded),
            onPressed: () => _showSortOptions(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats row
          statsAsync.when(
            data: (stats) => _buildStatsRow(context, stats),
            loading: () => const SizedBox(height: 60),
            error: (_, _) => const SizedBox.shrink(),
          ),
          
          // Filter chips
          _buildFilterChips(context, filter),
          
          // File list
          Expanded(
            child: filesAsync.when(
              data: (files) => _buildFileList(context, files),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Text('Hata: $error'),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.fileForm),
        backgroundColor: AppColors.accent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Yeni Dosya',
          style: AppTypography.button.copyWith(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      autofocus: true,
      style: AppTypography.bodyMedium,
      decoration: InputDecoration(
        hintText: 'Dosya no, müvekkil veya karşı taraf ara...',
        hintStyle: AppTypography.bodyMedium.copyWith(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
        ),
        border: InputBorder.none,
      ),
      onChanged: (value) {
        ref.read(fileSearchQueryProvider.notifier).state = value;
      },
    );
  }

  Widget _buildStatsRow(BuildContext context, FileStats stats) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _buildStatItem(context, 'Toplam', stats.total, AppColors.accent),
          _buildStatItem(context, 'Aktif', stats.active, AppColors.success),
          _buildStatItem(context, 'Kapalı', stats.closed, AppColors.warning),
          _buildStatItem(context, 'Arşiv', stats.archived, AppColors.textSecondary),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, int count, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: AppTypography.heading3.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, FileFilter currentFilter) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: FileFilter.values.map((filter) {
          final isSelected = currentFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(_getFilterLabel(filter)),
              selected: isSelected,
              onSelected: (_) {
                ref.read(fileFilterProvider.notifier).state = filter;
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

  String _getFilterLabel(FileFilter filter) {
    switch (filter) {
      case FileFilter.all:
        return 'Tümü';
      case FileFilter.active:
        return 'Aktif';
      case FileFilter.closed:
        return 'Kapatılmış';
      case FileFilter.archived:
        return 'Arşivlenmiş';
    }
  }

  Widget _buildFileList(BuildContext context, List<File> files) {
    if (files.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: files.length + 1, // +1 for bottom padding
      itemBuilder: (context, index) {
        if (index == files.length) {
          return const SizedBox(height: 100); // FAB için boşluk
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: FileCard(
            file: files[index],
            onTap: () => context.push('${AppRoutes.fileDetail}/${files[index].id}'),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final filter = ref.watch(fileFilterProvider);
    
    String message;
    IconData icon;
    
    switch (filter) {
      case FileFilter.active:
        message = 'Aktif dosya bulunmuyor.\nYeni dosya ekleyin!';
        icon = Icons.folder_open_rounded;
        break;
      case FileFilter.closed:
        message = 'Kapatılmış dosya bulunmuyor.';
        icon = Icons.folder_off_rounded;
        break;
      case FileFilter.archived:
        message = 'Arşivlenmiş dosya bulunmuyor.';
        icon = Icons.archive_rounded;
        break;
      case FileFilter.all:
        message = 'Henüz dosya eklenmemiş.\nİlk dosyanızı ekleyin!';
        icon = Icons.folder_rounded;
        break;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          if (filter == FileFilter.active || filter == FileFilter.all) ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.push(AppRoutes.fileForm),
              icon: const Icon(Icons.add),
              label: const Text('Yeni Dosya Ekle'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showSortOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Tarihe Göre (Yeni → Eski)'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement sorting
              },
            ),
            ListTile(
              leading: const Icon(Icons.sort_by_alpha),
              title: const Text('Dosya Numarasına Göre'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement sorting
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Müvekkil Adına Göre'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement sorting
              },
            ),
          ],
        ),
      ),
    );
  }
}
