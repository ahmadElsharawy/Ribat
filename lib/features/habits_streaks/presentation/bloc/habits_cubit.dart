import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import '../../domain/repositories/habits_repository.dart';
import 'habits_state.dart';

/// **مُدير حالة تتبع العادات وسلاسل الاستمرار الإيماني (Habits Cubit)**
class HabitsCubit extends Cubit<HabitsState> {
  final HabitsRepository repository;

  HabitsCubit({required this.repository}) : super(HabitsInitial());

  /// تحميل عادات يوم معين مع معلومات الـ Streak
  Future<void> loadHabits({DateTime? date}) async {
    try {
      emit(HabitsLoading());
      final targetDate = date ?? DateTime.now();

      final habits = await repository.getHabitsForDate(targetDate);
      final streakInfo = await repository.getStreakInfo();

      emit(HabitsLoaded(
        selectedDate: targetDate,
        habits: habits,
        streakInfo: streakInfo,
      ));
    } catch (e) {
      emit(HabitsError('حدث خطأ أثناء تحميل بيانات العادات: ${e.toString()}'));
    }
  }

  /// إكمال / إلغاء إكمال عادة
  Future<void> toggleHabit(String habitId) async {
    final currentState = state;
    if (currentState is HabitsLoaded) {
      try {
        HapticFeedback.lightImpact();
        await repository.toggleHabitCompletion(habitId, currentState.selectedDate);
        await loadHabits(date: currentState.selectedDate);
      } catch (_) {}
    }
  }
}
