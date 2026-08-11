import 'package:equatable/equatable.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/entities/prayer_time_entity.dart';

abstract class PrayerTimesState extends Equatable {
  const PrayerTimesState();

  @override
  List<Object?> get props => [];
}

class PrayerTimesInitial extends PrayerTimesState {}

class PrayerTimesLoading extends PrayerTimesState {}

class PrayerTimesLoaded extends PrayerTimesState {
  final PrayerTimesEntity prayerTimes;
  final LocationEntity location;
  final double qiblaDirection;
  final DateTime selectedDate;

  const PrayerTimesLoaded({
    required this.prayerTimes,
    required this.location,
    required this.qiblaDirection,
    required this.selectedDate,
  });

  @override
  List<Object?> get props => [
        prayerTimes,
        location,
        qiblaDirection,
        selectedDate,
      ];
}

class PrayerTimesError extends PrayerTimesState {
  final String message;

  const PrayerTimesError(this.message);

  @override
  List<Object?> get props => [message];
}
