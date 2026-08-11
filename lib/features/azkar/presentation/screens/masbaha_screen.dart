import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/datasources/azkar_local_datasource.dart';
import '../../data/repositories/azkar_repository_impl.dart';
import '../bloc/azkar_cubit.dart';
import '../bloc/azkar_state.dart';

/// **شاشة المسبحة الإلكترونية التفاعلية الذكية (Interactive Digital Masbaha)**
class MasbahaScreen extends StatelessWidget {
  const MasbahaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localDataSource = AzkarLocalDataSource();
    final repository = AzkarRepositoryImpl(localDataSource: localDataSource);

    return BlocProvider(
      create: (context) => AzkarCubit(repository: repository)..loadFreeTasbeeh(),
      child: const _MasbahaView(),
    );
  }
}

class _MasbahaView extends StatelessWidget {
  const _MasbahaView();

  static const List<String> presetAzkar = [
    'سُبْحَانَ اللَّهِ',
    'الْحَمْدُ لِلَّهِ',
    'اللَّهُ أَكْبَرُ',
    'لاَ إِلَهَ إِلاَّ اللَّهُ',
    'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
    'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('المسبحة الإلكترونية'),
        actions: [
          IconButton(
            icon: const Icon(Icons.restore_rounded),
            onPressed: () {
              _showResetDialog(context);
            },
            tooltip: 'تصفير العداد',
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<AzkarCubit, AzkarState>(
          builder: (context, state) {
            if (state is FreeTasbeehLoaded) {
              final count = state.counter;
              final activeZikr = state.activeZikr;

              return Column(
                children: [
                  const SizedBox(height: 20),

                  // --- قائمة خيارات الأذكار المسبقة ---
                  SizedBox(
                    height: 48,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: presetAzkar.length,
                      itemBuilder: (context, index) {
                        final zikrText = presetAzkar[index];
                        final isSelected = zikrText == activeZikr;

                        return Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: ChoiceChip(
                            label: Text(zikrText),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                context
                                    .read<AzkarCubit>()
                                    .changeFreeTasbeehZikr(zikrText);
                              }
                            },
                            selectedColor: AppColors.accentGold,
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.black : theme.textTheme.bodyMedium?.color,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const Spacer(),

                  // --- الذكر النشط الحالي ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      activeZikr,
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 26,
                        color: AppColors.accentGold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const Spacer(),

                  // --- زر المسبحة الدائري التفاعلي الضخم ---
                  GestureDetector(
                    onTap: () {
                      context.read<AzkarCubit>().incrementFreeTasbeeh();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: isDark
                              ? [AppColors.primaryDark, AppColors.darkSurface]
                              : [AppColors.primary, AppColors.primaryLight],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 2,
                            offset: const Offset(0, 8),
                          ),
                        ],
                        border: Border.all(
                          color: AppColors.accentGold,
                          width: 3,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$count',
                            style: theme.textTheme.displayLarge?.copyWith(
                              fontSize: 54,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'اضغط للتسبيح',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.accentGoldLight,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(),

                  // --- زر التصفير السريع في الأسفل ---
                  Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        _showResetDialog(context);
                      },
                      icon: const Icon(Icons.refresh_rounded, color: AppColors.accentGold),
                      label: const Text('تصفير العداد'),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.accentGold),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ),
                ],
              );
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('تصفير العداد'),
          content: const Text('هل تريد إرجاع العداد إلى الصفر للبدء من جديد؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                context.read<AzkarCubit>().resetFreeTasbeeh();
                Navigator.pop(dialogContext);
              },
              child: const Text('تصفير'),
            ),
          ],
        );
      },
    );
  }
}
