import 'package:equatable/equatable.dart';
import '../../domain/entities/habit_entity.dart';

abstract class HabitsState extends Equatable {
  const HabitsState();

  @override
  List<Object?> get props => [];
}

class HabitsInitial extends HabitsState {}

class HabitsLoading extends HabitsState {}

class HabitsLoaded extends HabitsState {
  final DateTime selectedDate;
  final List<HabitEntity> habits;
  final StreakEntity streakInfo;

  const HabitsLoaded({
    required this.selectedDate,
    required this.habits,
    required this.streakInfo,
  });

  double get completionPercentage {
    if (habits.isEmpty) return 0.0;
    final completed = habits.where((h) => h.isCompleted).length;
    return completed / habits.length;
  }

  @override
  List<Object?> get props => [selectedDate, habits, streakInfo];
}

class HabitsError extends HabitsState {
  final String message;

  const HabitsError(this.message);

  @override
  List<Object?> get props => [message];
}
