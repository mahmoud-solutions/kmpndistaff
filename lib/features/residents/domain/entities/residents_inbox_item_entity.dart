import 'package:flutter/widgets.dart';

import 'residents_inbox_kind.dart';

class ResidentsInboxItemEntity {
  const ResidentsInboxItemEntity({
    required this.id,
    required this.kind,
    required this.icon,
    required this.title,
    required this.line,
    required this.time,
  });

  final String id;
  final ResidentsInboxKind kind;
  final IconData icon;
  final String title;
  final String line;
  final String time;
}
