import 'package:flutter/widgets.dart';

import 'admin_setting_kind.dart';

class AdminSettingEntity {
  const AdminSettingEntity(
      {required this.kind,
      required this.icon,
      required this.title,
      required this.line});

  final AdminSettingKind kind;
  final IconData icon;
  final String title;
  final String line;
}
