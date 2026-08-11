import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/datasources/azkar_local_datasource.dart';
import '../../data/repositories/azkar_repository_impl.dart';
import '../../domain/entities/zikr_entity.dart';
import '../bloc/azkar_cubit.dart';
import '../bloc/azkar_state.dart';
import '../widgets/zikr_card_widget.dart';

/// **شاشة عرض تفاصيل أذكار تبويب معين (أذكار الصباح، المساء، إلخ)**
class AzkarDetailScreen extends StatelessWidget {
  final AzkarCategoryType category;

  const AzkarDetailScreen({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final localDataSource = AzkarLocalDataSource();
    final repository = AzkarRepositoryImpl(localDataSource: localDataSource);

    return BlocProvider(
      create: (context) => AzkarCubit(repository: repository)
        ..loadCategoryAzkar(category),
      child: _AzkarDetailView(category: category),
    );
  }
}

class _AzkarDetailView extends StatelessWidget {
  final AzkarCategoryType category;

  const _AzkarDetailView({required this.category});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(category.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              context.read<AzkarCubit>().resetCategory(category);
            },
            tooltip: 'إعادة تصفير الأذكار',
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<AzkarCubit, AzkarState>(
          builder: (context, state) {
            if (state is AzkarLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (state is AzkarError) {
              return Center(
                child: Text(state.message, style: theme.textTheme.bodyLarge),
              );
            }

            if (state is AzkarLoaded) {
              final azkarList = state.azkarList;
              final progress = state.completionPercentage;

              return Column(
                children: [
                  // --- شريط التقدّم الكلي للأذكار ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    color: theme.brightness == Brightness.dark
                        ? AppColors.darkSurface
                        : Colors.white,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'إنجاز الأذكار اليومية',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${(progress * 100).toInt()}%',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.accentGold,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: Colors.grey.withOpacity(0.2),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.accentGold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // --- قائمة الأذكار ---
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: azkarList.length,
                      itemBuilder: (context, index) {
                        final zikr = azkarList[index];
                        return ZikrCardWidget(
                          zikr: zikr,
                          onTap: () {
                            context.read<AzkarCubit>().incrementZikrCount(zikr);
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
