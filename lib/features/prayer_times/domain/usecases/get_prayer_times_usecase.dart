import '../entities/location_entity.dart';
import '../entities/prayer_time_entity.dart';
import '../repositories/prayer_times_repository.dart';

/// **رسالة الاستخدام للحصول على مواقيت الصلاة (Get Prayer Times Use Case)**
class GetPrayerTimesUseCase {
  final PrayerTimesRepository repository;

  GetPrayerTimesUseCase(this.repository);

  Future<PrayerTimesEntity> execute({
    DateTime? date,
    LocationEntity? location,
  }) async {
    final targetDate = date ?? DateTime.now();
    final targetLocation = location ?? await repository.getSavedOrCurrentLocation();

    return await repository.getPrayerTimes(
      date: targetDate,
      location: targetLocation,
    );
  }
}
