import '../../domain/entities/habit_entity.dart';
import '../../domain/repositories/habits_repository.dart';
import '../datasources/habits_local_datasource.dart';

/// **تطبيق مستودع العادات والسلاسل (Habits Repository Implementation)**
class HabitsRepositoryImpl implements HabitsRepository {
  final HabitsLocalDataSource localDataSource;

  HabitsRepositoryImpl({required this.localDataSource});

  @override
  Future<List<HabitEntity>> getHabitsForDate(DateTime date) async {
    return await localDataSource.getHabitsForDate(date);
  }

  @override
  Future<void> toggleHabitCompletion(String habitId, DateTime date) async {
    await localDataSource.toggleHabitCompletion(habitId, date);
  }

  @override
  Future<StreakEntity> getStreakInfo() async {
    return await localDataSource.getStreakInfo();
  }
}
