import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_colors.dart';

/// İstatistik kartı - HTML tasarımına birebir uygun
/// .stat-card stiline uygun
class StatCard extends StatelessWidget {
  final String title;
  final int value;
  final IconData? icon;
  final Color color;
  final bool isUrgent;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    this.icon,
    required this.color,
    this.isUrgent = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // HTML'deki .stat-card tasarımı
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUrgent 
            ? (color == AppColors.danger 
                ? (isDark ? AppColors.dangerLightDark : AppColors.dangerLight)
                : color == AppColors.warning
                    ? (isDark ? AppColors.warningLightDark : AppColors.warningLight)
                    : (isDark ? AppColors.bgSecondaryDark : AppColors.bgSecondary))
            : (isDark ? AppColors.bgSecondaryDark : AppColors.bgSecondary),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isUrgent 
              ? color.withValues(alpha: 0.2)
              : (isDark ? AppColors.borderDark : AppColors.border),
          width: 1,
        ),
        boxShadow: isUrgent ? [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ] : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // HTML: .stat-number
          Text(
            value.toString(),
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 32,
              fontWeight: FontWeight.w700,
              height: 1.0,
              color: isUrgent ? color : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 4),
          // HTML: .stat-label
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Loading state for StatCard
class StatCardLoading extends StatelessWidget {
  const StatCardLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

/// HTML'deki 3'lü stat row için widget
/// .stats-row { display: flex; gap: 12px; margin-bottom: 24px; }
class StatsRow extends StatelessWidget {
  final List<StatCard> cards;

  const StatsRow({super.key, required this.cards});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: cards.map((card) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: card,
        ),
      )).toList(),
    );
  }
}
