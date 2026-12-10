import 'package:flutter/widgets.dart';

class ResidentsComplaintEntity {
  const ResidentsComplaintEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.from,
    required this.time,
  });

  final String id;
  final IconData icon;
  final String title;
  final String from;
  final String time;
}
