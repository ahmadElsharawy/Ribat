import '../entities/location_entity.dart';
import '../entities/prayer_time_entity.dart';

/// **واجهة مستودع مواقيت الصلاة (Prayer Times Repository Interface)**
abstract class PrayerTimesRepository {
  /// الحصول على مواقيت الصلاة لتاريخ معين وموقع معين
  Future<PrayerTimesEntity> getPrayerTimes({
    required DateTime date,
    required LocationEntity location,
  });

  /// الحصول على الموقع الجغرافي المخزن أو الافتراضي (مكة المكرمة)
  Future<LocationEntity> getSavedOrCurrentLocation();

  /// حفظ موقع مخصص في التخزين المحلي Hive
  Future<void> saveLocation(LocationEntity location);
}
