import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/database/database.dart';

/// HTML tasarımına uygun dosya kartı widget'ı
class FileCard extends StatelessWidget {
  final File file;
  final VoidCallback? onTap;
  final bool showDeadline;

  const FileCard({
    super.key,
    required this.file,
    this.onTap,
    this.showDeadline = false,
  });

  /// Müvekkil adının baş harflerinden gradient avatar rengi seç
  LinearGradient _getAvatarGradient() {
    final initial = file.clientName.isNotEmpty 
        ? file.clientName[0].toUpperCase() 
        : 'A';
    
    // A-I: Mavi gradient
    // J-R: Mor gradient  
    // S-Z: Yeşil gradient
    if (initial.compareTo('J') < 0) {
      return AppColors.avatarBlue;
    } else if (initial.compareTo('S') < 0) {
      return AppColors.avatarPurple;
    } else {
      return AppColors.avatarGreen;
    }
  }

  String _getInitials() {
    final parts = file.clientName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return file.clientName.isNotEmpty 
        ? file.clientName[0].toUpperCase() 
        : 'D';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadowSm,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar with gradient
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: _getAvatarGradient(),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: _getAvatarGradient().colors.first.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _getInitials(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                
                // Info section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // File title (client name)
                      Text(
                        file.clientName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          height: 1.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      
                      // File number and court
                      Row(
                        children: [
                          Text(
                            file.fileNumber,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary.withValues(alpha: 0.8),
                            ),
                          ),
                          if (file.courtName != null && file.courtName!.isNotEmpty) ...[
                            Text(
                              ' • ',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary.withValues(alpha: 0.5),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                file.courtName!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary.withValues(alpha: 0.7),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                      
                      // Opposing party
                      if (file.opposingParty != null && file.opposingParty!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Karşı Taraf: ${file.opposingParty}',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary.withValues(alpha: 0.6),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Right section - status badge and arrow
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildStatusBadge(),
                    const SizedBox(height: 8),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary.withValues(alpha: 0.3),
                      size: 24,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color bgColor;
    Color textColor;
    String label;

    switch (file.status) {
      case FileStatus.active:
        bgColor = AppColors.success.withValues(alpha: 0.15);
        textColor = AppColors.success;
        label = 'Aktif';
        break;
      case FileStatus.closed:
        bgColor = AppColors.warning.withValues(alpha: 0.15);
        textColor = AppColors.warning;
        label = 'Kapalı';
        break;
      case FileStatus.archived:
        bgColor = AppColors.textSecondary.withValues(alpha: 0.15);
        textColor = AppColors.textSecondary;
        label = 'Arşiv';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

/// Compact file card for home screen
class FileCardCompact extends StatelessWidget {
  final File file;
  final VoidCallback? onTap;
  final int? taskCount;
  final DateTime? nextDeadline;

  const FileCardCompact({
    super.key,
    required this.file,
    this.onTap,
    this.taskCount,
    this.nextDeadline,
  });

  LinearGradient _getAvatarGradient() {
    final initial = file.clientName.isNotEmpty 
        ? file.clientName[0].toUpperCase() 
        : 'A';
    
    if (initial.compareTo('J') < 0) {
      return AppColors.avatarBlue;
    } else if (initial.compareTo('S') < 0) {
      return AppColors.avatarPurple;
    } else {
      return AppColors.avatarGreen;
    }
  }

  String _getInitials() {
    final parts = file.clientName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return file.clientName.isNotEmpty 
        ? file.clientName[0].toUpperCase() 
        : 'D';
  }

  String _formatDeadline(DateTime date) {
    final now = DateTime.now();
    final diff = date.difference(now).inDays;
    
    if (diff == 0) return 'Bugün';
    if (diff == 1) return 'Yarın';
    if (diff < 7) return '$diff gün';
    return '${date.day}/${date.month}';
  }

  Color _getDeadlineColor() {
    if (nextDeadline == null) return AppColors.textSecondary;
    
    final diff = nextDeadline!.difference(DateTime.now()).inDays;
    if (diff < 0) return AppColors.danger;
    if (diff == 0) return AppColors.danger;
    if (diff <= 2) return AppColors.warning;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.shadowSm,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Avatar
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: _getAvatarGradient(),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      _getInitials(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        file.clientName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        file.courtName ?? file.fileNumber,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary.withValues(alpha: 0.7),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                
                // Right info
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Deadline badge
                    if (nextDeadline != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getDeadlineColor().withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _formatDeadline(nextDeadline!),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: _getDeadlineColor(),
                          ),
                        ),
                      ),
                    
                    // Task count
                    if (taskCount != null && taskCount! > 0) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.task_alt_rounded,
                            size: 12,
                            color: AppColors.textSecondary.withValues(alpha: 0.5),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$taskCount görev',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
