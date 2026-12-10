import 'package:flutter/widgets.dart';

class FacilitiesFacilityEntity {
  const FacilitiesFacilityEntity({
    required this.id,
    required this.icon,
    required this.name,
    required this.line,
    required this.isOpen,
  });

  final String id;
  final IconData icon;
  final String name;
  final String line;
  final bool isOpen;
}
