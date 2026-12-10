import 'package:flutter/widgets.dart';

class FinanceAmountRowEntity {
  const FinanceAmountRowEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.line,
    required this.amount,
  });

  final String id;
  final IconData icon;
  final String title;
  final String line;
  final String amount;
}
