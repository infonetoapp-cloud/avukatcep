import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../data/database/database.dart';
import '../../data/repositories/task_repository.dart';
import '../providers/task_providers.dart';
import '../providers/file_providers.dart';
import '../widgets/stat_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final overdueTasksAsync = ref.watch(overdueTasksProvider);
    final activeTasksAsync = ref.watch(activeTasksProvider);
    final recentFilesAsync = ref.watch(recentFilesProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgPrimaryDark : AppColors.bgPrimary,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton(
          onPressed: () => context.push(AppRoutes.taskForm),
          backgroundColor: AppColors.accent,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // Greeting Section - HTML: .greeting
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: _buildGreeting(context),
              ),
            ),

            // Stats Row - HTML: .stats-row (3 kart: Bugün Biten, Bu Hafta, Aktif Dosya)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: statsAsync.when(
                  data: (stats) => _buildStatsRow(context, stats),
                  loading: () => _buildStatsRowLoading(),
                  error: (e, _) => _buildStatsRowError(e.toString()),
                ),
              ),
            ),

            // Overdue Section - HTML: .overdue-card (süresi geçmiş)
            overdueTasksAsync.when(
              data: (overdueTasks) {
                if (overdueTasks.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    child: _buildOverdueSection(context, ref, overdueTasks),
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
              error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
            ),

            // Urgent Section - HTML: .urgent-card (bugün son gün)
            activeTasksAsync.when(
              data: (tasks) {
                final now = DateTime.now();
                final todayTasks = tasks.where((t) => 
                  t.dueDate.year == now.year && 
                  t.dueDate.month == now.month && 
                  t.dueDate.day == now.day
                ).toList();
                
                if (todayTasks.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
                
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: _buildUrgentSection(context, ref, todayTasks.first),
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
              error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
            ),

            // Recent Files Header - HTML: .section-header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: _buildSectionHeader(
                  context, 
                  'Son Dosyalar', 
                  onTap: () => context.go('/files'),
                ),
              ),
            ),

            // Recent Files List - HTML: .file-card
            recentFilesAsync.when(
              data: (files) {
                if (files.isEmpty) {
                  return SliverToBoxAdapter(
                    child: _buildEmptyFilesState(context),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final file = files[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _FileCardHome(
                            file: file,
                            onTap: () => context.push('${AppRoutes.fileDetail}/${file.id}'),
                          ),
                        );
                      },
                      childCount: files.take(3).length,
                    ),
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Center(child: Text('Hata: $e')),
              ),
            ),

            // Bottom padding for bottom nav
            SliverToBoxAdapter(
              child: SizedBox(height: 100 + bottomPadding),
            ),
          ],
        ),
      ),
    );
  }

  /// HTML: .greeting section
  Widget _buildGreeting(BuildContext context) {
    final now = DateTime.now();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Tarih formatı: "31 Ocak 2026, Cuma"
    final months = ['Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
                    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'];
    final days = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];
    
    final dateStr = '${now.day} ${months[now.month - 1]} ${now.year}, ${days[now.weekday - 1]}';
    
    // Selamlama
    String greeting;
    if (now.hour < 12) {
      greeting = 'Günaydın';
    } else if (now.hour < 18) {
      greeting = 'İyi günler';
    } else {
      greeting = 'İyi akşamlar';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // HTML: .greeting-date
        Text(
          dateStr,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiary,
          ),
        ),
        const SizedBox(height: 4),
        // HTML: .greeting-text with gradient span
        Row(
          children: [
            Text(
              '$greeting, ',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
              ),
            ),
            ShaderMask(
              shaderCallback: (bounds) => AppColors.accentGradient.createShader(bounds),
              child: const Text(
                'Avukat',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// HTML: .stats-row - 3 kutucuk
  Widget _buildStatsRow(BuildContext context, DashboardStats stats) {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'Bugün Biten',
            value: stats.today,
            color: AppColors.danger,
            isUrgent: stats.today > 0,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            title: 'Bu Hafta',
            value: stats.urgent,
            color: AppColors.warning,
            isUrgent: stats.urgent > 0,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            title: 'Aktif Dosya',
            value: stats.total,
            color: AppColors.textSecondary,
            isUrgent: false,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRowLoading() {
    return Row(
      children: List.generate(3, (index) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(left: index > 0 ? 12 : 0),
          child: const StatCardLoading(),
        ),
      )),
    );
  }

  Widget _buildStatsRowError(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dangerLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text('Hata: $error'),
    );
  }

  /// HTML: .section-header
  Widget _buildSectionHeader(BuildContext context, String title, {VoidCallback? onTap}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        if (onTap != null)
          GestureDetector(
            onTap: onTap,
            child: Text(
              'Tümü →',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.accent,
              ),
            ),
          ),
      ],
    );
  }

  /// HTML: .overdue-card - süresi geçmiş (kırmızı gradient, shake animasyonu)
  Widget _buildOverdueSection(BuildContext context, WidgetRef ref, List<Task> overdueTasks) {
    final task = overdueTasks.first;
    final now = DateTime.now();
    final daysOverdue = now.difference(task.dueDate).inDays;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        Row(
          children: [
            Text(
              '⚠️',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(width: 6),
            Text(
              'SÜRESİ GEÇTİ',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.danger,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Overdue Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppColors.dangerGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.description,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.fileId != null ? 'Dosya bağlı' : 'Bağımsız görev',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        '$daysOverdue GÜN GEÇTİ - ACİL TAMAMLA',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// HTML: .urgent-card - bugün son gün (pembe gradient)
  Widget _buildUrgentSection(BuildContext context, WidgetRef ref, Task task) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final remaining = endOfDay.difference(now);
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section title
        Row(
          children: [
            Text(
              '🔴',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(width: 6),
            Text(
              'BUGÜN SON GÜN',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.danger,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Urgent Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: isDark
                ? LinearGradient(
                    colors: [AppColors.danger.withValues(alpha: 0.2), AppColors.danger.withValues(alpha: 0.1)],
                  )
                : AppColors.urgentCardGradient,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppColors.danger.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.alarm, color: Colors.white, size: 14),
                    const SizedBox(width: 6),
                    const Text(
                      'KESİN SÜRE',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Title
              Text(
                task.description,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              // Subtitle
              Text(
                task.notificationType == NotificationType.uets
                    ? 'Tebligat: UETS'
                    : 'Tebligat: Fiziki',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              // Timer
              Row(
                children: [
                  Icon(Icons.access_time, color: AppColors.danger, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Kalan: $hours saat $minutes dakika',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.danger,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyFilesState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.folder_outlined,
            size: 64,
            color: (isDark ? AppColors.textTertiaryDark : AppColors.textTertiary).withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Henüz dosya yok',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Yeni dosya eklemek için + butonuna basın',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// HTML: .file-card - dosya kartı
class _FileCardHome extends StatelessWidget {
  final File file;
  final VoidCallback? onTap;

  const _FileCardHome({
    required this.file,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Avatar rengi - ismin ilk harfine göre gradient
    final initial = file.clientName.isNotEmpty ? file.clientName[0].toUpperCase() : '?';
    final avatarGradient = _getAvatarGradient(initial);
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.bgSecondaryDark : AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: avatarGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  _getInitials(file.clientName),
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.clientName,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    file.courtName ?? file.fileNumber,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // Meta - deadline badge ve items
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Deadline badge - bu örnekte statik
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.successLightDark : AppColors.successLight,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    'Aktif',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  file.fileNumber,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    color: isDark ? AppColors.textTertiaryDark : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  LinearGradient _getAvatarGradient(String initial) {
    final code = initial.codeUnitAt(0);
    if (code % 3 == 0) return AppColors.avatarBlue;
    if (code % 3 == 1) return AppColors.avatarPurple;
    return AppColors.avatarGreen;
  }

  String _getInitials(String name) {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}
