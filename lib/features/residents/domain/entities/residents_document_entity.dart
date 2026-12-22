import 'package:flutter/widgets.dart';

class ResidentsDocumentEntity {
  const ResidentsDocumentEntity({
    required this.icon,
    required this.name,
    required this.status,
    required this.isAttached,
    this.id = '', //
  });

  final IconData icon;
  final String name;
  final String status;
  final bool isAttached;
  final String id; //
}
