import 'package:equatable/equatable.dart';

/// **أنواع العادات الإيمانية**
enum HabitCategory {
  prayer('الصلوات الخمس', 'mosque'),
  quran('الورد القرآني', 'book'),
  azkar('الأذكار اليومية', 'star'),
  charity('الصدقة والإحسان', 'heart'),
  voluntary('سنن وتطوع', 'sun');

  final String title;
  final String iconName;
  const HabitCategory(this.title, this.iconName);
}

/// **كيان العادة الواحدة (Habit Entity)**
class HabitEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final HabitCategory category;
  final bool isCompleted;
  final DateTime date;

  const HabitEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    this.isCompleted = false,
    required this.date,
  });

  HabitEntity copyWith({
    String? id,
    String? title,
    String? description,
    HabitCategory? category,
    bool? isCompleted,
    DateTime? date,
  }) {
    return HabitEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      date: date ?? this.date,
    );
  }

  @override
  List<Object?> get props => [id, title, description, category, isCompleted, date];
}

/// **كيان سلسلة الاستمرار والالتزام (Streak Entity)**
class StreakEntity extends Equatable {
  final int currentStreak; // عدد الأيام المتواصلة حالياً
  final int longestStreak; // أعلى سلسلة استمرار حققها المستخدم
  final int totalHabitsCompleted; // إجمالي العادات المكتملة
  final DateTime? lastActiveDate;

  const StreakEntity({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalHabitsCompleted,
    this.lastActiveDate,
  });

  @override
  List<Object?> get props => [currentStreak, longestStreak, totalHabitsCompleted, lastActiveDate];
}
