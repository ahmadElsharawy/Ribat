import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/location_service.dart';
import '../../../prayer_times/data/datasources/prayer_times_local_datasource.dart';
import '../../../prayer_times/domain/entities/location_entity.dart';
import 'location_permission_state.dart';

/// **مُدير حالة الصلاحية الإجبارية للموقع عند فتح التطبيق**
class LocationPermissionCubit extends Cubit<LocationPermissionState> {
  final LocationService locationService;
  final PrayerTimesLocalDataSource localDataSource;

  LocationPermissionCubit({
    required this.locationService,
    required this.localDataSource,
  }) : super(LocationPermissionInitial());

  /// فحص حالة الصلاحية عند الفتح مباشرة
  Future<void> checkPermissionOnStartup() async {
    emit(LocationPermissionChecking());
    final isGranted = await locationService.isLocationPermissionGranted();

    if (isGranted) {
      await _fetchPositionAndProceed();
    } else {
      emit(const LocationPermissionDenied(
        message: 'يلزم السماح بصلاحية الموقع لحساب مواقيت الصلاة والقبلة بدقة لموقعك الحالي.',
      ));
    }
  }

  /// طلب الصلاحية عند نَقر المستخدم لزر "السماح بالموقع"
  Future<void> requestPermission() async {
    emit(LocationPermissionChecking());
    final isGranted = await locationService.requestLocationPermission();

    if (isGranted) {
      await _fetchPositionAndProceed();
    } else {
      emit(const LocationPermissionDenied(
        message: 'تعذر الحصول على صلاحية الموقع. يرجى تفعيل الموقع والتأكد من منح الصلاحية للاستمرار.',
      ));
    }
  }

  /// فتح إعدادات التطبيق بالجهاز
  Future<void> openSettings() async {
    await locationService.openAppSettings();
  }

  Future<void> _fetchPositionAndProceed() async {
    final position = await locationService.getCurrentPosition();
    final lat = position?.latitude ?? 21.4225; // مكة المكرمة كبديل
    final lng = position?.longitude ?? 39.8262;

    // استخراج اسم المدينة والدولة باللغة العربية من الإحداثيات الحقيقية
    final locationEntity = await locationService.getLocationWithCityName(lat, lng);

    // حفظ الموقع واسم المدينة محلياً في Hive لاستخدامها بـ Adhan Engine والواجهات
    await localDataSource.saveLocation(locationEntity);

    emit(LocationPermissionGranted(latitude: lat, longitude: lng));
  }
}
