import 'package:flutter/widgets.dart';

class DeskLostItemEntity {
  const DeskLostItemEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.line,
    required this.foundWhen,
  });

  final String id;
  final IconData icon;
  final String title;
  final String line;
  final String foundWhen;
}
