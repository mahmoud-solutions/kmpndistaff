import 'package:flutter/widgets.dart';

class AppNotificationData {
  const AppNotificationData({
    required this.icon,
    required this.title,
    required this.line,
    required this.time,
    this.isUnread = false,
  });

  final IconData icon;
  final String title;
  final String line;
  final String time;
  final bool isUnread;
}
