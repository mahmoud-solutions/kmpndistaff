import 'package:flutter/widgets.dart';

import 'admin_decision_kind.dart';

class AdminDecisionEntity {
  const AdminDecisionEntity({
    required this.id,
    required this.kind,
    required this.icon,
    required this.title,
    required this.line,
  });

  final String id;
  final AdminDecisionKind kind;
  final IconData icon;
  final String title;
  final String line;
}
