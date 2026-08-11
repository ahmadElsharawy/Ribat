import 'package:adhan/adhan.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/prayer_time_entity.dart';

/// **مصدر حساب مواقيت الصلاة فلكياً بدون إنترنت باستخدام مكتبة Adhan**
class AdhanCalculationDataSource {
  /// حساب المواقيت بناءً على الإحداثيات والتاريخ
  PrayerTimesEntity calculatePrayerTimes({
    required DateTime date,
    required LocationEntity location,
    CalculationMethod method = CalculationMethod.umm_al_qura,
  }) {
    final coordinates = Coordinates(location.latitude, location.longitude);
    final dateComponents = DateComponents.from(date);
    final params = method.getParameters();
    params.madhab = Madhab.shafi; // مذهب الجمهور لتقادير الفجر والعصر

    final adhanTimes = PrayerTimes(
      coordinates,
      dateComponents,
      params,
    );

    final now = DateTime.now();

    final List<PrayerItem> prayerItems = [
      PrayerItem(
        type: PrayerType.fajr,
        time: adhanTimes.fajr,
        isPassed: now.isAfter(adhanTimes.fajr),
      ),
      PrayerItem(
        type: PrayerType.sunrise,
        time: adhanTimes.sunrise,
        isPassed: now.isAfter(adhanTimes.sunrise),
      ),
      PrayerItem(
        type: PrayerType.dhuhr,
        time: adhanTimes.dhuhr,
        isPassed: now.isAfter(adhanTimes.dhuhr),
      ),
      PrayerItem(
        type: PrayerType.asr,
        time: adhanTimes.asr,
        isPassed: now.isAfter(adhanTimes.asr),
      ),
      PrayerItem(
        type: PrayerType.maghrib,
        time: adhanTimes.maghrib,
        isPassed: now.isAfter(adhanTimes.maghrib),
      ),
      PrayerItem(
        type: PrayerType.isha,
        time: adhanTimes.isha,
        isPassed: now.isAfter(adhanTimes.isha),
      ),
    ];

    // حساب الصلاة القادمة والمتبقي لها
    PrayerItem? nextPrayerItem;
    Duration? remainingDuration;

    for (final prayer in prayerItems) {
      if (prayer.type != PrayerType.sunrise && prayer.time.isAfter(now)) {
        nextPrayerItem = PrayerItem(
          type: prayer.type,
          time: prayer.time,
          isNext: true,
          isPassed: false,
        );
        remainingDuration = prayer.time.difference(now);
        break;
      }
    }

    // إذا انتهت جميع صلوات اليوم، تكون الصلاة القادمة فجر الغد
    if (nextPrayerItem == null) {
      final tomorrow = date.add(const Duration(days: 1));
      final tomorrowAdhan = PrayerTimes(
        coordinates,
        DateComponents.from(tomorrow),
        params,
      );
      nextPrayerItem = PrayerItem(
        type: PrayerType.fajr,
        time: tomorrowAdhan.fajr,
        isNext: true,
        isPassed: false,
      );
      remainingDuration = tomorrowAdhan.fajr.difference(now);
    }

    // تحديث قائمة الصلوات لتأشير الصلاة القادمة (isNext)
    final updatedList = prayerItems.map((item) {
      if (nextPrayerItem != null && item.type == nextPrayerItem.type && item.time.day == now.day) {
        return PrayerItem(
          type: item.type,
          time: item.time,
          isNext: true,
          isPassed: item.isPassed,
        );
      }
      return item;
    }).toList();

    return PrayerTimesEntity(
      date: date,
      prayers: updatedList,
      nextPrayer: nextPrayerItem,
      timeRemainingForNextPrayer: remainingDuration,
      locationName: '${location.cityName}، ${location.countryName}',
    );
  }

  /// حساب زاوية اتجاه القبلة من الشمال بالدرجات (Qibla Direction)
  double calculateQiblaDirection(LocationEntity location) {
    final coordinates = Coordinates(location.latitude, location.longitude);
    return Qibla(coordinates).direction;
  }
}
