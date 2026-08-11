import '../../domain/entities/location_entity.dart';
import '../../domain/entities/prayer_time_entity.dart';
import '../../domain/repositories/prayer_times_repository.dart';
import '../datasources/adhan_calculation_datasource.dart';
import '../datasources/prayer_times_local_datasource.dart';

/// **تطبيق مستودع مواقيت الصلاة (Prayer Times Repository Implementation)**
class PrayerTimesRepositoryImpl implements PrayerTimesRepository {
  final AdhanCalculationDataSource calculationDataSource;
  final PrayerTimesLocalDataSource localDataSource;

  PrayerTimesRepositoryImpl({
    required this.calculationDataSource,
    required this.localDataSource,
  });

  @override
  Future<PrayerTimesEntity> getPrayerTimes({
    required DateTime date,
    required LocationEntity location,
  }) async {
    return calculationDataSource.calculatePrayerTimes(
      date: date,
      location: location,
    );
  }

  @override
  Future<LocationEntity> getSavedOrCurrentLocation() async {
    return await localDataSource.getSavedLocation();
  }

  @override
  Future<void> saveLocation(LocationEntity location) async {
    await localDataSource.saveLocation(location);
  }
}
