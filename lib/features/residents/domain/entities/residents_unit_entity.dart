import 'package:flutter/widgets.dart';

class ResidentsUnitEntity {
  const ResidentsUnitEntity(
      {required this.id,
      required this.icon,
      required this.name,
      required this.line});

  final String id;
  final IconData icon;
  final String name;
  final String line;
}
