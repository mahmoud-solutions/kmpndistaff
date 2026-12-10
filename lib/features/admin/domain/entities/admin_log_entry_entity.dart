import 'package:flutter/widgets.dart';

class AdminLogEntryEntity {
  const AdminLogEntryEntity(
      {required this.icon,
      required this.sentence,
      required this.area,
      required this.time});

  final IconData icon;
  final String sentence;
  final String area;
  final String time;
}
