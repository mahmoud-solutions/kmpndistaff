import 'package:flutter/widgets.dart';

class BreakTypeEntity {
  const BreakTypeEntity({
    required this.icon,
    required this.title,
    required this.length,
    required this.startLabel,
    required this.endsAt,
  });

  final IconData icon;
  final String title;
  final String length;
  final String startLabel;
  final String endsAt;
}
