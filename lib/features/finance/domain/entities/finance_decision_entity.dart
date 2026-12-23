import 'package:flutter/widgets.dart';

import 'finance_decision_kind.dart';

class FinanceDecisionEntity {
  const FinanceDecisionEntity({
    required this.id,
    required this.kind,
    required this.icon,
    required this.title,
    required this.line,
    this.count = 0, //
  });

  final String id;
  final FinanceDecisionKind kind;
  final IconData icon;
  final String title;
  final String line;
  final int count; //
}
