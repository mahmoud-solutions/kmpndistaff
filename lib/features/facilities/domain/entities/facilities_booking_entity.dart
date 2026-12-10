import 'package:flutter/widgets.dart';

class FacilitiesBookingEntity {
  const FacilitiesBookingEntity({
    required this.id,
    required this.icon,
    required this.facility,
    required this.residentName,
    required this.unit,
    required this.time,
  });

  final String id;
  final IconData icon;
  final String facility;
  final String residentName;
  final String unit;
  final String time;
}
