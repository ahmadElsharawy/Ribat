import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../features/prayer_times/domain/entities/location_entity.dart';

/// **خدمة إدارة صلاحيات وإحداثيات الموقع الجغرافي (Location Service)**
class LocationService {
  /// التحقق مما إذا كانت خدمة الموقع مفعّلة في الجهاز والصلاحية ممنوحة
  Future<bool> isLocationPermissionGranted() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// طلب صلاحية الموقع من المستخدم
  Future<bool> requestLocationPermission() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (_) {
      return false;
    }
  }

  /// الحصول على الموقع الحقيقي الحالي للجهاز (Latitude, Longitude)
  Future<Position?> getCurrentPosition() async {
    try {
      final isGranted = await isLocationPermissionGranted();
      if (!isGranted) return null;

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
    } catch (_) {
      return await Geolocator.getLastKnownPosition();
    }
  }

  /// استخراج اسم المدينة والدولة باللغة العربية من الإحداثيات (Reverse Geocoding)
  Future<LocationEntity> getLocationWithCityName(double latitude, double longitude) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?lat=$latitude&lon=$longitude&format=json&accept-language=ar',
      );
      final response = await http.get(url, headers: {
        'User-Agent': 'RibatApp/1.0',
      }).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'] ?? {};
        final city = address['city'] ??
            address['town'] ??
            address['city_district'] ??
            address['state'] ??
            address['county'] ??
            'موقعك الحالي';
        final country = address['country'] ?? '';

        return LocationEntity(
          latitude: latitude,
          longitude: longitude,
          cityName: city.toString(),
          countryName: country.toString(),
        );
      }
    } catch (_) {}

    return LocationEntity(
      latitude: latitude,
      longitude: longitude,
      cityName: 'موقعك الحالي',
      countryName: '',
    );
  }

  /// قائمة المدن المشهورة الجاهزة للاختيار السريع
  static const List<LocationEntity> presetCities = [
    LocationEntity(latitude: 30.0444, longitude: 31.2357, cityName: 'القاهرة', countryName: 'مصر'),
    LocationEntity(latitude: 31.2001, longitude: 29.9187, cityName: 'الإسكندرية', countryName: 'مصر'),
    LocationEntity(latitude: 30.0131, longitude: 31.2089, cityName: 'الجيزة', countryName: 'مصر'),
    LocationEntity(latitude: 31.0409, longitude: 31.3785, cityName: 'المنصورة', countryName: 'مصر'),
    LocationEntity(latitude: 30.7865, longitude: 31.0004, cityName: 'طنطا', countryName: 'مصر'),
    LocationEntity(latitude: 27.1783, longitude: 31.1859, cityName: 'أسيوط', countryName: 'مصر'),
    LocationEntity(latitude: 24.7136, longitude: 46.6753, cityName: 'الرياض', countryName: 'المملكة العربية السعودية'),
    LocationEntity(latitude: 21.4225, longitude: 39.8262, cityName: 'مكة المكرمة', countryName: 'المملكة العربية السعودية'),
    LocationEntity(latitude: 24.5247, longitude: 39.5692, cityName: 'المدينة المنورة', countryName: 'المملكة العربية السعودية'),
    LocationEntity(latitude: 21.5433, longitude: 39.1728, cityName: 'جدة', countryName: 'المملكة العربية السعودية'),
    LocationEntity(latitude: 25.2048, longitude: 55.2708, cityName: 'دبي', countryName: 'الإمارات العربية المتحدة'),
    LocationEntity(latitude: 24.4539, longitude: 54.3773, cityName: 'أبو ظبي', countryName: 'الإمارات العربية المتحدة'),
    LocationEntity(latitude: 29.3759, longitude: 47.9774, cityName: 'الكويت', countryName: 'الكويت'),
    LocationEntity(latitude: 25.2854, longitude: 51.5310, cityName: 'الدوحة', countryName: 'قطر'),
    LocationEntity(latitude: 31.9454, longitude: 35.9284, cityName: 'عمان', countryName: 'الأردن'),
    LocationEntity(latitude: 33.5138, longitude: 36.2765, cityName: 'دمشق', countryName: 'سوريا'),
    LocationEntity(latitude: 33.8938, longitude: 35.5018, cityName: 'بيروت', countryName: 'لبنان'),
    LocationEntity(latitude: 31.7683, longitude: 35.2137, cityName: 'القدس الشريف', countryName: 'فلسطين'),
  ];

  /// البحث عن أي مدينة بالاسم عالمياً باللغة العربية
  Future<List<LocationEntity>> searchCityByName(String query) async {
    if (query.trim().isEmpty) return presetCities;

    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&accept-language=ar&limit=10',
      );
      final response = await http.get(url, headers: {
        'User-Agent': 'RibatApp/1.0',
      }).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((item) {
          final lat = double.tryParse(item['lat'].toString()) ?? 0.0;
          final lon = double.tryParse(item['lon'].toString()) ?? 0.0;
          final displayName = item['display_name'].toString();
          final parts = displayName.split(',');
          final city = parts.first.trim();
          final country = parts.length > 1 ? parts.last.trim() : '';

          return LocationEntity(
            latitude: lat,
            longitude: lon,
            cityName: city,
            countryName: country,
          );
        }).toList();
      }
    } catch (_) {}

    return presetCities.where((c) => c.cityName.contains(query) || c.countryName.contains(query)).toList();
  }

  /// فتح إعدادات التطبيق
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }
}
