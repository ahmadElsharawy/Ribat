import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/location_entity.dart';

/// **مصدر البيانات المحلي للحفظ في Hive**
class PrayerTimesLocalDataSource {
  static const String _boxName = 'settings_box';
  static const String _latKey = 'user_latitude';
  static const String _lngKey = 'user_longitude';
  static const String _cityKey = 'user_city';
  static const String _countryKey = 'user_country';

  /// الموقع الافتراضي (مكة المكرمة) عند عدم تحديد الموقع
  static const LocationEntity defaultLocation = LocationEntity(
    latitude: 21.4225,
    longitude: 39.8262,
    cityName: 'مكة المكرمة',
    countryName: 'المملكة العربية السعودية',
  );

  /// جلب الموقع الجغرافي المحفوظ في Hive أو التخزين الافتراضي
  Future<LocationEntity> getSavedLocation() async {
    final box = await Hive.openBox(_boxName);

    final double? lat = box.get(_latKey);
    final double? lng = box.get(_lngKey);
    final String? city = box.get(_cityKey);
    final String? country = box.get(_countryKey);

    if (lat != null && lng != null && city != null) {
      return LocationEntity(
        latitude: lat,
        longitude: lng,
        cityName: city,
        countryName: country ?? '',
      );
    }

    return defaultLocation;
  }

  /// حفظ الموقع الجغرافي للمستخدم محلياً
  Future<void> saveLocation(LocationEntity location) async {
    final box = await Hive.openBox(_boxName);
    await box.put(_latKey, location.latitude);
    await box.put(_lngKey, location.longitude);
    await box.put(_cityKey, location.cityName);
    await box.put(_countryKey, location.countryName);
  }
}
