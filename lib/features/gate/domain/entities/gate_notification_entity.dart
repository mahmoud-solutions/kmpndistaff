import 'package:flutter/widgets.dart';

class GateNotificationEntity {
  const GateNotificationEntity({
    this.id,
    required this.icon,
    required this.title,
    required this.line,
    required this.time,
    this.isUnread = false,
  });

  final String? id;
  final IconData icon;
  final String title;
  final String line;
  final String time;
  final bool isUnread;
}
