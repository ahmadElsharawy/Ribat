import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../data/datasources/adhan_calculation_datasource.dart';
import '../../data/datasources/prayer_times_local_datasource.dart';
import '../../data/repositories/prayer_times_repository_impl.dart';
import '../../domain/usecases/get_prayer_times_usecase.dart';
import '../bloc/prayer_times_cubit.dart';
import '../bloc/prayer_times_state.dart';
import '../widgets/next_prayer_card.dart';
import '../widgets/prayer_item_widget.dart';
import '../widgets/qibla_compass_widget.dart';

import '../../../../core/services/location_service.dart';
import '../../domain/entities/location_entity.dart';

/// **شاشة مواقيت الصلاة والقبلة الكاملة (Prayer Times Screen)**
class PrayerTimesScreen extends StatelessWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final localDataSource = PrayerTimesLocalDataSource();
    final adhanDataSource = AdhanCalculationDataSource();
    final repository = PrayerTimesRepositoryImpl(
      calculationDataSource: adhanDataSource,
      localDataSource: localDataSource,
    );
    final getPrayerTimesUseCase = GetPrayerTimesUseCase(repository);

    return BlocProvider(
      create: (context) => PrayerTimesCubit(
        getPrayerTimesUseCase: getPrayerTimesUseCase,
        calculationDataSource: adhanDataSource,
      )..loadPrayerTimes(),
      child: const _PrayerTimesView(),
    );
  }
}

class _PrayerTimesView extends StatelessWidget {
  const _PrayerTimesView();

  void _showCitySelectionBottomSheet(BuildContext pageContext, LocationEntity currentLocation) {
    final locationService = LocationService();

    showModalBottomSheet(
      context: pageContext,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bottomSheetContext) {
        String searchQuery = '';
        List<LocationEntity> citiesList = LocationService.presetCities;

        return StatefulBuilder(
          builder: (context, setState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'اختر مدينتك لمواقيت الصلاة والقبلة',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),

                  // حقل البحث عن مدينة
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'ابحث عن اسم مدينتك...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.accentGold),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onChanged: (value) async {
                      searchQuery = value;
                      final results = await locationService.searchCityByName(value);
                      setState(() {
                        citiesList = results;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // زر إعادة كشف الموقع التلقائي من GPS
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.my_location_rounded, color: AppColors.accentGold, size: 20),
                    ),
                    title: const Text('استخدام إحداثيات GPS الحالية'),
                    subtitle: const Text('إعادة تحديد الموقع تلقائياً بالحسّاس'),
                    onTap: () {
                      Navigator.pop(bottomSheetContext);
                      pageContext.read<PrayerTimesCubit>().loadPrayerTimes();
                    },
                  ),

                  const Divider(height: 20),

                  Expanded(
                    child: ListView.builder(
                      itemCount: citiesList.length,
                      itemBuilder: (context, index) {
                        final city = citiesList[index];
                        final isSelected = city.cityName == currentLocation.cityName;

                        return ListTile(
                          leading: Icon(
                            Icons.location_city_rounded,
                            color: isSelected ? AppColors.accentGold : Colors.grey,
                          ),
                          title: Text(
                            city.cityName,
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? AppColors.primary : null,
                            ),
                          ),
                          subtitle: Text(city.countryName),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle_rounded, color: AppColors.accentGold)
                              : null,
                          onTap: () async {
                            await pageContext.read<PrayerTimesCubit>().getPrayerTimesUseCase.repository.saveLocation(city);
                            if (pageContext.mounted) {
                              Navigator.pop(bottomSheetContext);
                              pageContext.read<PrayerTimesCubit>().loadPrayerTimes(location: city);
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('مواقيت الصلاة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location_rounded),
            onPressed: () {
              context.read<PrayerTimesCubit>().loadPrayerTimes();
            },
            tooltip: 'تحديث التوقيت والموقع',
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
          builder: (context, state) {
            if (state is PrayerTimesLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              );
            }

            if (state is PrayerTimesError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.errorRed,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context.read<PrayerTimesCubit>().loadPrayerTimes();
                        },
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is PrayerTimesLoaded) {
              final prayerTimes = state.prayerTimes;
              final selectedDate = state.selectedDate;

              return RefreshIndicator(
                onRefresh: () async {
                  await context.read<PrayerTimesCubit>().loadPrayerTimes(
                        date: selectedDate,
                      );
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // --- شريط الموقع والتاريخ مع أزرار التقديم والتأخير ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios_rounded),
                            onPressed: () {
                              final prevDay = selectedDate.subtract(const Duration(days: 1));
                              context.read<PrayerTimesCubit>().loadPrayerTimes(date: prevDay);
                            },
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                _showCitySelectionBottomSheet(context, state.location);
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.location_on_rounded,
                                          size: 20,
                                          color: AppColors.accentGold,
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            prayerTimes.locationName,
                                            style: theme.textTheme.titleLarge?.copyWith(
                                              fontSize: 16,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.edit_location_alt_rounded,
                                          size: 16,
                                          color: AppColors.accentGold,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      DateFormatter.formatFullDate(selectedDate),
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_forward_ios_rounded),
                            onPressed: () {
                              final nextDay = selectedDate.add(const Duration(days: 1));
                              context.read<PrayerTimesCubit>().loadPrayerTimes(date: nextDay);
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // --- كارت الصلاة القادمة والعداد التنازلي ---
                      NextPrayerCard(
                        nextPrayer: prayerTimes.nextPrayer,
                        remainingDuration: prayerTimes.timeRemainingForNextPrayer,
                      ),

                      const SizedBox(height: 24),

                      Text(
                        'صلوات اليوم',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // --- قائمة الصلوات الشاملة ---
                      ...prayerTimes.prayers.map(
                        (prayer) => PrayerItemWidget(prayer: prayer),
                      ),

                      const SizedBox(height: 24),

                      // --- بوصلة القبلة ---
                      QiblaCompassWidget(
                        qiblaDirection: state.qiblaDirection,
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
