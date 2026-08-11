import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../azkar/presentation/screens/azkar_category_screen.dart';
import '../../../azkar/presentation/screens/masbaha_screen.dart';
import '../../../habits_streaks/data/datasources/habits_local_datasource.dart';
import '../../../habits_streaks/data/repositories/habits_repository_impl.dart';
import '../../../habits_streaks/presentation/bloc/habits_cubit.dart';
import '../../../habits_streaks/presentation/bloc/habits_state.dart';
import '../../../habits_streaks/presentation/screens/habits_screen.dart';

import '../../../prayer_times/data/datasources/adhan_calculation_datasource.dart';
import '../../../prayer_times/data/datasources/prayer_times_local_datasource.dart';
import '../../../prayer_times/data/repositories/prayer_times_repository_impl.dart';
import '../../../prayer_times/domain/usecases/get_prayer_times_usecase.dart';
import '../../../prayer_times/presentation/bloc/prayer_times_cubit.dart';
import '../../../prayer_times/presentation/bloc/prayer_times_state.dart';
import '../../../prayer_times/presentation/screens/prayer_times_screen.dart';
import '../../../prayer_times/presentation/widgets/next_prayer_card.dart';

/// **شاشة الهيكل الرئيسي لتطبيق رِبَاط**
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const _HomeCalendarAgendaView(),
    const PrayerTimesScreen(),
    const AzkarCategoryScreen(),
    const HabitsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_rounded),
            label: 'نتيجة اليوم',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.access_time_filled_rounded),
            label: 'المواقيت والقبلة',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.auto_stories_rounded),
            label: 'الأذكار',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_box_rounded),
            label: 'العادات',
          ),
        ],
      ),
    );
  }
}

/// **واجهة نتيجة رِبَاط اليومية (Daily Calendar Agenda)**
class _HomeCalendarAgendaView extends StatefulWidget {
  const _HomeCalendarAgendaView();

  @override
  State<_HomeCalendarAgendaView> createState() => _HomeCalendarAgendaViewState();
}

class _HomeCalendarAgendaViewState extends State<_HomeCalendarAgendaView> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final localPrayerDS = PrayerTimesLocalDataSource();
    final adhanDS = AdhanCalculationDataSource();
    final prayerRepo = PrayerTimesRepositoryImpl(
      calculationDataSource: adhanDS,
      localDataSource: localPrayerDS,
    );
    final getPrayerTimes = GetPrayerTimesUseCase(prayerRepo);

    final habitsDS = HabitsLocalDataSource();
    final habitsRepo = HabitsRepositoryImpl(localDataSource: habitsDS);

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => PrayerTimesCubit(
            getPrayerTimesUseCase: getPrayerTimes,
            calculationDataSource: adhanDS,
          )..loadPrayerTimes(date: _selectedDate),
        ),
        BlocProvider(
          create: (context) => HabitsCubit(repository: habitsRepo)..loadHabits(date: _selectedDate),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Row(
            children: [
              Icon(Icons.calendar_month_rounded, color: AppColors.accentGold, size: 24),
              SizedBox(width: 8),
              Text('نتيجة رِبَاط اليومية'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.fingerprint_rounded, color: AppColors.accentGold),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const MasbahaScreen()),
                );
              },
              tooltip: 'المسبحة الإلكترونية',
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- 1. ورقة التقويم اليومية وتصفح الأيام (Calendar Sheet Header) ---
                _buildCalendarHeader(context),

                const SizedBox(height: 20),

                // --- 2. أول وأهم جزء: الصلوات الخمس لليوم مع التوقيت والعداد والـ Check ---
                _buildDailyPrayersSection(context),

                const SizedBox(height: 24),

                // --- 3. قسم العادات والورد والسنن لليوم ---
                _buildDailyHabitsSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 📅 ورقة نتيجة اليوم والتنقل عبر التقويم
  Widget _buildCalendarHeader(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppColors.primaryDark, AppColors.darkSurface]
              : [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // أزرار التقديم والتأخير لليوم
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white70, size: 20),
                onPressed: () {
                  setState(() {
                    _selectedDate = _selectedDate.subtract(const Duration(days: 1));
                  });
                },
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      DateFormatter.formatFullDate(_selectedDate),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.accentGold,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isToday(_selectedDate) ? 'جدول عبادات اليوم' : 'جدول الأيام والأجندة',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 20),
                onPressed: () {
                  setState(() {
                    _selectedDate = _selectedDate.add(const Duration(days: 1));
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  /// 🕌 قسم الصلوات الخمس بجدول اليوم (الأولوية الأولى)
  Widget _buildDailyPrayersSection(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
      builder: (context, state) {
        if (state is PrayerTimesLoading) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }

        if (state is PrayerTimesLoaded) {
          final prayerTimes = state.prayerTimes;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // كارت الصلاة القادمة والعداد التنازلي الحقيقي
              NextPrayerCard(
                nextPrayer: prayerTimes.nextPrayer,
                remainingDuration: prayerTimes.timeRemainingForNextPrayer,
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'الصلوات الخمس اليومية 🕌',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, size: 16, color: AppColors.accentGold),
                      const SizedBox(width: 4),
                      Text(
                        prayerTimes.locationName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // بطاقات الصلوات الخمس مع خيار الإنجاز
              ...prayerTimes.prayers.map((prayer) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: prayer.isNext ? AppColors.primary.withOpacity(0.06) : theme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: prayer.isNext ? AppColors.accentGold : Colors.grey.withOpacity(0.15),
                      width: prayer.isNext ? 1.5 : 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.mosque_rounded,
                            color: prayer.isNext ? AppColors.accentGold : AppColors.primary,
                            size: 24,
                          ),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                prayer.type.arabicName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                DateFormatter.formatTime(prayer.time),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.accentGold,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'فريضة اليوم',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  /// 🌟 قسم باقي عبادات وعادات اليوم
  Widget _buildDailyHabitsSection(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<HabitsCubit, HabitsState>(
      builder: (context, state) {
        if (state is HabitsLoaded) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'جدول عبادات وورد اليوم 📖',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...state.habits.map((habit) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: habit.isCompleted ? AppColors.primary.withOpacity(0.06) : theme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: habit.isCompleted ? AppColors.primary.withOpacity(0.3) : Colors.grey.withOpacity(0.15),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              habit.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                decoration: habit.isCompleted ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            Text(
                              habit.description,
                              style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          habit.isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                          color: habit.isCompleted ? AppColors.accentGold : Colors.grey,
                          size: 28,
                        ),
                        onPressed: () {
                          context.read<HabitsCubit>().toggleHabit(habit.id);
                        },
                      ),
                    ],
                  ),
                );
              }),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
