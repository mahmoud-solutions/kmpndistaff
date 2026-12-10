import 'package:flutter/widgets.dart';

class SecurityIncidentEntity {
  const SecurityIncidentEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.reporterName,
    required this.reportedAt,
    this.plateLetters,
    this.plateDigits,
  });

  final String id;
  final IconData icon;
  final String title;
  final String reporterName;
  final String reportedAt;
  final String? plateLetters;
  final String? plateDigits;
}
