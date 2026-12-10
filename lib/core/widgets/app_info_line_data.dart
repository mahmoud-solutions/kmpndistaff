import 'package:flutter/widgets.dart';

class AppInfoLineData {
  const AppInfoLineData(
      {required this.icon,
      required this.label,
      required this.value,
      this.trailing});

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;
}
