import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/habit_entity.dart';

/// **مصدر البيانات المحلي للعادات والسلاسل والحفظ في Hive**
class HabitsLocalDataSource {
  static const String _habitsBoxName = 'habits_log_box';
  static const String _streakBoxName = 'streak_data_box';

  /// قائمة العادات الإيمانية الافتراضية
  static final List<Map<String, dynamic>> _defaultHabitsData = [
    {
      'id': 'h_prayers',
      'title': 'الصلوات الخمس في أوقاتها',
      'description': 'المحافظة على أداء الفروض الخمسة في أول وقتها',
      'category': HabitCategory.prayer.name,
    },
    {
      'id': 'h_quran',
      'title': 'الورد القرآني اليومي',
      'description': 'قراءة جزء أو صفحة محددة من القرآن الكريم',
      'category': HabitCategory.quran.name,
    },
    {
      'id': 'h_azkar_morning',
      'title': 'أذكار الصباح والمساء',
      'description': 'المداومة على حصن المسلم في اليوم والليلة',
      'category': HabitCategory.azkar.name,
    },
    {
      'id': 'h_duha',
      'title': 'صلاة الضحى',
      'description': 'صلاة الأوابين (ركعتين على الأقل)',
      'category': HabitCategory.voluntary.name,
    },
    {
      'id': 'h_qiyam',
      'title': 'قيام الليل والوتر',
      'description': 'ختام اليوم بركعة الوتر والدعاء',
      'category': HabitCategory.voluntary.name,
    },
    {
      'id': 'h_charity',
      'title': 'الصدقة ولو بقليل',
      'description': 'إطعام طعام، تبسم، أو إعانة محتاج',
      'category': HabitCategory.charity.name,
    },
  ];

  String _formatDateKey(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// جلب عادات يوم معين مع حالة إكمالها
  Future<List<HabitEntity>> getHabitsForDate(DateTime date) async {
    final box = await Hive.openBox(_habitsBoxName);
    final dateKey = _formatDateKey(date);

    return _defaultHabitsData.map((data) {
      final String habitId = data['id'];
      final String recordKey = '${dateKey}_$habitId';
      final bool isCompleted = box.get(recordKey, defaultValue: false);

      final category = HabitCategory.values.firstWhere(
        (c) => c.name == data['category'],
        orElse: () => HabitCategory.prayer,
      );

      return HabitEntity(
        id: habitId,
        title: data['title'],
        description: data['description'],
        category: category,
        isCompleted: isCompleted,
        date: date,
      );
    }).toList();
  }

  /// تبديل حالة الإنجاز وحساب السلسلة تلقائياً
  Future<void> toggleHabitCompletion(String habitId, DateTime date) async {
    final habitsBox = await Hive.openBox(_habitsBoxName);
    final dateKey = _formatDateKey(date);
    final recordKey = '${dateKey}_$habitId';

    final bool currentStatus = habitsBox.get(recordKey, defaultValue: false);
    await habitsBox.put(recordKey, !currentStatus);

    await _recalculateStreaks();
  }

  /// خوارزمية حساب السلسلة المتواصلة (Streaks Algorithm)
  Future<void> _recalculateStreaks() async {
    final habitsBox = await Hive.openBox(_habitsBoxName);
    final streakBox = await Hive.openBox(_streakBoxName);

    int totalCompleted = 0;
    int currentStreak = 0;
    int longestStreak = streakBox.get('longestStreak', defaultValue: 0);

    final now = DateTime.now();
    DateTime checkDate = DateTime(now.year, now.month, now.day);

    // فحص اليوم الحالي وأيام الماضي المتتالية
    bool isStreakAlive = true;

    while (isStreakAlive) {
      final dateKey = _formatDateKey(checkDate);
      int dayCompletedCount = 0;

      for (final data in _defaultHabitsData) {
        final recordKey = '${dateKey}_${data['id']}';
        if (habitsBox.get(recordKey, defaultValue: false) == true) {
          dayCompletedCount++;
          totalCompleted++;
        }
      }

      // يعتبر اليوم ملتزماً إذا تم إنجاز عادة واحدة على الأقل
      if (dayCompletedCount > 0) {
        currentStreak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        // إذا كان اليوم هو اليوم الحالي ولم يُنجز شيء بعد، لا تنكسر السلسلة بل نفحص الأمس
        if (checkDate.day == now.day && checkDate.month == now.month && checkDate.year == now.year) {
          checkDate = checkDate.subtract(const Duration(days: 1));
        } else {
          isStreakAlive = false;
        }
      }

      if (currentStreak > 3650) break; // حماية ضد اللانهاية
    }

    if (currentStreak > longestStreak) {
      longestStreak = currentStreak;
    }

    await streakBox.put('currentStreak', currentStreak);
    await streakBox.put('longestStreak', longestStreak);
    await streakBox.put('totalHabitsCompleted', totalCompleted);
    await streakBox.put('lastActiveDate', now.toIso8601String());
  }

  /// جلب معلومات السلسلة المخزنة
  Future<StreakEntity> getStreakInfo() async {
    final streakBox = await Hive.openBox(_streakBoxName);

    final currentStreak = streakBox.get('currentStreak', defaultValue: 0);
    final longestStreak = streakBox.get('longestStreak', defaultValue: 0);
    final totalCompleted = streakBox.get('totalHabitsCompleted', defaultValue: 0);
    final lastActiveStr = streakBox.get('lastActiveDate');

    return StreakEntity(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      totalHabitsCompleted: totalCompleted,
      lastActiveDate: lastActiveStr != null ? DateTime.tryParse(lastActiveStr) : null,
    );
  }
}
