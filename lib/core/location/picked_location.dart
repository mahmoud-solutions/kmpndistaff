import 'package:equatable/equatable.dart';

class PickedLocation extends Equatable {
  const PickedLocation({
    required this.latitude,
    required this.longitude,
    required this.label,
  });

  final double latitude;
  final double longitude;
  final String label;

  @override
  List<Object?> get props => [latitude, longitude, label];
}
