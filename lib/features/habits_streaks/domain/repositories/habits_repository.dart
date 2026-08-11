import '../entities/habit_entity.dart';

/// **واجهة مستودع العادات والسلاسل (Habits & Streaks Repository Interface)**
abstract class HabitsRepository {
  /// جلب عادات يوم معين
  Future<List<HabitEntity>> getHabitsForDate(DateTime date);

  /// تبديل حالة إنجاز عادة معينة (إكمال / إلغاء)
  Future<void> toggleHabitCompletion(String habitId, DateTime date);

  /// جلب معلومات سلسلة الالتزام الحالية والأعلى (Streak)
  Future<StreakEntity> getStreakInfo();
}
