import 'package:equatable/equatable.dart';

abstract class LocationPermissionState extends Equatable {
  const LocationPermissionState();

  @override
  List<Object?> get props => [];
}

class LocationPermissionInitial extends LocationPermissionState {}

class LocationPermissionChecking extends LocationPermissionState {}

class LocationPermissionDenied extends LocationPermissionState {
  final String message;

  const LocationPermissionDenied({required this.message});

  @override
  List<Object?> get props => [message];
}

class LocationPermissionGranted extends LocationPermissionState {
  final double latitude;
  final double longitude;

  const LocationPermissionGranted({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}
