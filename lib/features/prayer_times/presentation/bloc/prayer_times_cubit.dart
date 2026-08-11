import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/adhan_calculation_datasource.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/prayer_time_entity.dart';
import '../../domain/usecases/get_prayer_times_usecase.dart';
import 'prayer_times_state.dart';

/// **مُدير حالة مواقيت الصلاة (Prayer Times Cubit)**
class PrayerTimesCubit extends Cubit<PrayerTimesState> {
  final GetPrayerTimesUseCase getPrayerTimesUseCase;
  final AdhanCalculationDataSource calculationDataSource;
  Timer? _timer;

  PrayerTimesCubit({
    required this.getPrayerTimesUseCase,
    required this.calculationDataSource,
  }) : super(PrayerTimesInitial());

  /// تحميل مواقيت الصلاة ليوم معين وموقع معين
  Future<void> loadPrayerTimes({
    DateTime? date,
    LocationEntity? location,
  }) async {
    try {
      emit(PrayerTimesLoading());

      final targetDate = date ?? DateTime.now();
      final prayerTimesEntity = await getPrayerTimesUseCase.execute(
        date: targetDate,
        location: location,
      );

      final currentLocation = location ?? await getPrayerTimesUseCase.repository.getSavedOrCurrentLocation();
      final qiblaAngle = calculationDataSource.calculateQiblaDirection(currentLocation);

      emit(PrayerTimesLoaded(
        prayerTimes: prayerTimesEntity,
        location: currentLocation,
        qiblaDirection: qiblaAngle,
        selectedDate: targetDate,
      ));

      _startTimer();
    } catch (e) {
      emit(PrayerTimesError('تعذر حساب مواقيت الصلاة: ${e.toString()}'));
    }
  }

  /// التحديث التلقائي للعداد التنازلي كل ثانية
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state is PrayerTimesLoaded) {
        final currentState = state as PrayerTimesLoaded;
        final now = DateTime.now();

        // تجديد الحساب عند تغيير الصلاة أو مرر ثواني
        final nextPrayerTime = currentState.prayerTimes.nextPrayer?.time;
        if (nextPrayerTime != null) {
          final remaining = nextPrayerTime.difference(now);
          if (remaining.isNegative) {
            loadPrayerTimes(
              date: currentState.selectedDate,
              location: currentState.location,
            );
          } else {
            // تحديث العداد
            emit(PrayerTimesLoaded(
              prayerTimes: awaitRecomputedEntity(currentState, remaining),
              location: currentState.location,
              qiblaDirection: currentState.qiblaDirection,
              selectedDate: currentState.selectedDate,
            ));
          }
        }
      }
    });
  }

  PrayerTimesEntity awaitRecomputedEntity(
      PrayerTimesLoaded state, Duration remaining) {
    return currentStateEntityWithNewDuration(state.prayerTimes, remaining);
  }

  PrayerTimesEntity currentStateEntityWithNewDuration(
      PrayerTimesEntity entity, Duration remaining) {
    return PrayerTimesEntity(
      date: entity.date,
      prayers: entity.prayers,
      nextPrayer: entity.nextPrayer,
      timeRemainingForNextPrayer: remaining,
      locationName: entity.locationName,
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
