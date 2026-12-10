import 'package:flutter/widgets.dart';

class SecurityPatrolEntity {
  const SecurityPatrolEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.line,
    this.time,
    this.progressLabel,
  });

  final String id;
  final IconData icon;
  final String title;
  final String line;
  final String? time;
  final String? progressLabel;
}
