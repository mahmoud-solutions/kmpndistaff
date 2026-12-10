import 'package:flutter/widgets.dart';

class GateVisitEntity {
  const GateVisitEntity({
    required this.title,
    required this.subtitle,
    required this.time,
    this.letter,
    this.icon,
    this.isLate = false,
  });

  final String title;
  final String subtitle;
  final String time;
  final String? letter;
  final IconData? icon;
  final bool isLate;
}
