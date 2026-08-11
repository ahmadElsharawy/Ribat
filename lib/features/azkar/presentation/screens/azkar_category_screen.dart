import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/zikr_entity.dart';
import 'azkar_detail_screen.dart';
import 'masbaha_screen.dart';

/// **شاشة تصنيفات الأذكار (Azkar Category Screen)**
class AzkarCategoryScreen extends StatelessWidget {
  const AzkarCategoryScreen({super.key});

  IconData _getCategoryIcon(AzkarCategoryType type) {
    switch (type) {
      case AzkarCategoryType.morning:
        return Icons.wb_sunny_rounded;
      case AzkarCategoryType.evening:
        return Icons.nights_stay_rounded;
      case AzkarCategoryType.afterPrayer:
        return Icons.mosque_rounded;
      case AzkarCategoryType.sleeping:
        return Icons.bedtime_rounded;
      case AzkarCategoryType.tasbeeh:
        return Icons.fingerprint_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = AzkarCategoryType.values;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الأذكار والمسبحة'),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            final isTasbeeh = category == AzkarCategoryType.tasbeeh;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Card(
                elevation: isTasbeeh ? 4 : 1,
                color: isTasbeeh
                    ? AppColors.primary.withOpacity(0.06)
                    : null,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: isTasbeeh
                      ? const BorderSide(color: AppColors.accentGold, width: 1.5)
                      : BorderSide.none,
                ),
                child: InkWell(
                  onTap: () {
                    if (isTasbeeh) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const MasbahaScreen(),
                        ),
                      );
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => AzkarDetailScreen(category: category),
                        ),
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isTasbeeh
                                ? AppColors.accentGold
                                : AppColors.primary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            _getCategoryIcon(category),
                            color: isTasbeeh ? Colors.black : Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                category.title,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                category.description,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 18,
                          color: AppColors.accentGold,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
