import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../data/datasources/habits_local_datasource.dart';
import '../../data/repositories/habits_repository_impl.dart';
import '../bloc/habits_cubit.dart';
import '../bloc/habits_state.dart';
import '../widgets/habit_item_widget.dart';
import '../widgets/streak_badge_widget.dart';

/// **شاشة تتبع العادات وسلاسل الاستمرار الإيمانية (Habits & Streaks Screen)**
class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localDataSource = HabitsLocalDataSource();
    final repository = HabitsRepositoryImpl(localDataSource: localDataSource);

    return BlocProvider(
      create: (context) => HabitsCubit(repository: repository)..loadHabits(),
      child: const _HabitsView(),
    );
  }
}

class _HabitsView extends StatelessWidget {
  const _HabitsView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('سلسلة الاستمرار والعادات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              context.read<HabitsCubit>().loadHabits();
            },
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<HabitsCubit, HabitsState>(
          builder: (context, state) {
            if (state is HabitsLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              );
            }

            if (state is HabitsError) {
              return Center(
                child: Text(state.message),
              );
            }

            if (state is HabitsLoaded) {
              final habits = state.habits;
              final streakInfo = state.streakInfo;
              final selectedDate = state.selectedDate;

              return RefreshIndicator(
                onRefresh: () async {
                  await context.read<HabitsCubit>().loadHabits(date: selectedDate);
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // --- شعار الـ Streak والتقدم اليومي ---
                      StreakBadgeWidget(
                        streakInfo: streakInfo,
                        completionPercentage: state.completionPercentage,
                      ),

                      const SizedBox(height: 24),

                      // --- شريط اختيار التاريخ والتصفح ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios_rounded),
                            onPressed: () {
                              final prevDay = selectedDate.subtract(const Duration(days: 1));
                              context.read<HabitsCubit>().loadHabits(date: prevDay);
                            },
                          ),
                          Text(
                            DateFormatter.formatFullDate(selectedDate),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_forward_ios_rounded),
                            onPressed: () {
                              final nextDay = selectedDate.add(const Duration(days: 1));
                              context.read<HabitsCubit>().loadHabits(date: nextDay);
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Text(
                        'عادات الرباط اليومية',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // --- قائمة العادات الإيمانية ---
                      ...habits.map(
                        (habit) => HabitItemWidget(
                          habit: habit,
                          onToggle: () {
                            context.read<HabitsCubit>().toggleHabit(habit.id);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
