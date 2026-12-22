import 'package:flutter/widgets.dart';

class ResidentsInboxCategoryEntity {
  const ResidentsInboxCategoryEntity({
    required this.kind,
    required this.icon,
    required this.title,
    required this.count,
  });

  final String kind;
  final IconData icon;
  final String title;
  final int count;
}
