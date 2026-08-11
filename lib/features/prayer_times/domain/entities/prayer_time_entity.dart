import 'package:equatable/equatable.dart';

/// **أنواع الصلوات والأوقات**
enum PrayerType {
  fajr('الفجر', 'أقم صلاتك تنم مستريح البال'),
  sunrise('الشروق', 'وقت صلاة الضحى المبارك'),
  dhuhr('الظهر', 'ساعة استجابة وراحة للروح'),
  asr('العصر', 'الصلاة الوسطى حافظ عليها'),
  maghrib('المغرب', 'أقبل الليل ووجب الذكر'),
  isha('العشاء', 'ختام اليوم في معية الله');

  final String arabicName;
  final String description;
  const PrayerType(this.arabicName, this.description);
}

/// **كيان صلاة واحدة (Single Prayer Entity)**
class PrayerItem extends Equatable {
  final PrayerType type;
  final DateTime time;
  final bool isNext;
  final bool isPassed;

  const PrayerItem({
    required this.type,
    required this.time,
    this.isNext = false,
    this.isPassed = false,
  });

  @override
  List<Object?> get props => [type, time, isNext, isPassed];
}

/// **كيان مواقيت الصلاة الكاملة لليوم (Prayer Times Day Entity)**
class PrayerTimesEntity extends Equatable {
  final DateTime date;
  final List<PrayerItem> prayers;
  final PrayerItem? nextPrayer;
  final Duration? timeRemainingForNextPrayer;
  final String locationName;

  const PrayerTimesEntity({
    required this.date,
    required this.prayers,
    this.nextPrayer,
    this.timeRemainingForNextPrayer,
    required this.locationName,
  });

  @override
  List<Object?> get props => [
        date,
        prayers,
        nextPrayer,
        timeRemainingForNextPrayer,
        locationName,
      ];
}
