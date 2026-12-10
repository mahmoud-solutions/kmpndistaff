import 'package:flutter/widgets.dart';

class TechTaskEntity {
  const TechTaskEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.line,
    required this.time,
  });

  final String id;
  final IconData icon;
  final String title;
  final String line;
  final String time;
}
