import 'package:flutter/widgets.dart';

class ResidentsRuleEntity {
  const ResidentsRuleEntity(
      {required this.id,
      required this.icon,
      required this.title,
      required this.line});

  final String id;
  final IconData icon;
  final String title;
  final String line;
}
