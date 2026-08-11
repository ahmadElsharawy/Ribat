import 'package:equatable/equatable.dart';

/// **كيان الموقع الجغرافي (Location Entity)**
class LocationEntity extends Equatable {
  final double latitude;
  final double longitude;
  final String cityName;
  final String countryName;

  const LocationEntity({
    required this.latitude,
    required this.longitude,
    required this.cityName,
    required this.countryName,
  });

  @override
  List<Object?> get props => [latitude, longitude, cityName, countryName];
}
