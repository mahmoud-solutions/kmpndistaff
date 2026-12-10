import 'package:flutter/widgets.dart';

class EmergencyContactEntity {
  const EmergencyContactEntity(
      {required this.icon, required this.title, required this.number});

  final IconData icon;
  final String title;
  final String number;
}
