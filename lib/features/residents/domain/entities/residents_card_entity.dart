import 'package:flutter/widgets.dart';

class ResidentsCardEntity {
  const ResidentsCardEntity(
      {required this.id,
      required this.icon,
      required this.residentName,
      required this.line});

  final String id;
  final IconData icon;
  final String residentName;
  final String line;
}
