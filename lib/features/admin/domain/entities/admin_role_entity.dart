import 'package:flutter/widgets.dart';

class AdminRoleEntity {
  const AdminRoleEntity(
      {required this.id,
      required this.icon,
      required this.name,
      required this.people});

  final String id;
  final IconData icon;
  final String name;
  final String people;
}
