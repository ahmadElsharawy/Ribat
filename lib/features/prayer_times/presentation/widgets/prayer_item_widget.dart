import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/prayer_time_entity.dart';

/// **بطاقة عرض صلاة من الصلوات الخمس مع تحديد حالتها (قادمة، مضت، الحالية)**
class PrayerItemWidget extends StatelessWidget {
  final PrayerItem prayer;

  const PrayerItemWidget({
    super.key,
    required this.prayer,
  });

  IconData _getPrayerIcon(PrayerType type) {
    switch (type) {
      case PrayerType.fajr:
        return Icons.wb_twilight_rounded;
      case PrayerType.sunrise:
        return Icons.wb_sunny_outlined;
      case PrayerType.dhuhr:
        return Icons.wb_sunny_rounded;
      case PrayerType.asr:
        return Icons.wb_cloudy_rounded;
      case PrayerType.maghrib:
        return Icons.nights_stay_outlined;
      case PrayerType.isha:
        return Icons.bedtime_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isNext = prayer.isNext;

    Color backgroundColor;
    Color borderColor;
    Color textColor;

    if (isNext) {
      backgroundColor = isDark
          ? AppColors.primary.withOpacity(0.4)
          : AppColors.primary.withOpacity(0.1);
      borderColor = AppColors.accentGold;
      textColor = isDark ? Colors.white : AppColors.primary;
    } else if (prayer.isPassed) {
      backgroundColor = isDark ? AppColors.darkCardBackground : Colors.white;
      borderColor = Colors.transparent;
      textColor = theme.textTheme.bodyMedium?.color?.withOpacity(0.5) ?? Colors.grey;
    } else {
      backgroundColor = isDark ? AppColors.darkCardBackground : Colors.white;
      borderColor = Colors.transparent;
      textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: isNext ? 1.5 : 0,
        ),
        boxShadow: isNext
            ? [
                BoxShadow(
                  color: AppColors.accentGold.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Row(
        children: [
          Icon(
            _getPrayerIcon(prayer.type),
            color: isNext
                ? AppColors.accentGold
                : (prayer.isPassed ? Colors.grey : AppColors.primary),
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              prayer.type.arabicName,
              style: theme.textTheme.titleLarge?.copyWith(
                color: textColor,
                fontSize: 16,
                fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          if (isNext)
            Container(
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.accentGold,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'التالية',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.black,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          Text(
            DateFormatter.formatTime(prayer.time),
            style: theme.textTheme.titleLarge?.copyWith(
              color: textColor,
              fontSize: 16,
              fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
