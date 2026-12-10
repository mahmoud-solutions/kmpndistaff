import 'package:flutter/widgets.dart';

class EmergencyCaseEntity {
  const EmergencyCaseEntity(
      {required this.icon,
      required this.title,
      required this.line,
      required this.time});

  final IconData icon;
  final String title;
  final String line;
  final String time;
}
