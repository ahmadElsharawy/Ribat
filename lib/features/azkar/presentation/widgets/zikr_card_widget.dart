import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/zikr_entity.dart';

/// **بطاقة عرض الذكر الواحد مع امكانية النقر المباشر للزيادة والتصفير**
class ZikrCardWidget extends StatelessWidget {
  final ZikrEntity zikr;
  final VoidCallback onTap;

  const ZikrCardWidget({
    super.key,
    required this.zikr,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isCompleted = zikr.isCompleted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isCompleted
              ? (isDark
                  ? AppColors.primaryDark.withOpacity(0.4)
                  : AppColors.primary.withOpacity(0.08))
              : (isDark ? AppColors.darkCardBackground : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isCompleted
                ? AppColors.accentGold
                : (isDark ? AppColors.darkDivider : Colors.transparent),
            width: isCompleted ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- نص الذكر بخط واضح وكبير ---
            Text(
              zikr.content,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 19,
                height: 1.8,
                fontWeight: FontWeight.w600,
                color: isCompleted
                    ? (isDark ? Colors.white70 : AppColors.primary)
                    : theme.textTheme.bodyLarge?.color,
              ),
              textAlign: TextAlign.center,
            ),

            if (zikr.virtue != null && zikr.virtue!.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.accentGold.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.accentGold,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        zikr.virtue!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isDark ? AppColors.accentGoldLight : AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),

            // --- زر/عداد التكرار متبقي ومكتمل ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (isCompleted)
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.accentGold,
                        size: 24,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'أتممت الذكر',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.accentGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'انقر للتكرار',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),

                // دائرة أو زر العداد
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.accentGold
                        : AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: (isCompleted ? AppColors.accentGold : AppColors.primary)
                            .withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '${zikr.currentCount} / ${zikr.count}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isCompleted ? Colors.black : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
