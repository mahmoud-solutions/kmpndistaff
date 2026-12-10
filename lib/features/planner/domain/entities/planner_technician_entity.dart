import 'package:flutter/widgets.dart';

class PlannerTechnicianEntity {
  const PlannerTechnicianEntity({
    required this.letter,
    required this.name,
    required this.line,
    required this.statusIcon,
    required this.statusLabel,
  });

  final String letter;
  final String name;
  final String line;
  final IconData statusIcon;
  final String statusLabel;
}
