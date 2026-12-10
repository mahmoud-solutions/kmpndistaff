import 'package:equatable/equatable.dart';

import '../../../../core/roles/staff_role.dart';

/// What the signed-in staff member may open: the compound, the roles and
/// the permission codes (`my_capabilities`).
class StaffAccessEntity extends Equatable {
  const StaffAccessEntity({
    required this.compoundId,
    required this.roles,
    required this.capabilities,
    this.nameArabic,
    this.nameEnglish,
  });

  final int compoundId;
  final List<StaffRole> roles;

  /// Permission codes such as `gate.scan` or `finance.manage`.
  final Set<String> capabilities;

  /// The staff member's full name (`my_account`), for the greetings.
  final String? nameArabic;
  final String? nameEnglish;

  /// The name in [languageCode], else the other one.
  String? nameIn(String languageCode) => languageCode == 'ar'
      ? nameArabic ?? nameEnglish
      : nameEnglish ?? nameArabic;

  bool hasCapability(String code) => capabilities.contains(code);

  StaffAccessEntity copyWithCapabilities(Set<String> newCapabilities) =>
      StaffAccessEntity(
        compoundId: compoundId,
        roles: roles,
        capabilities: newCapabilities,
        nameArabic: nameArabic,
        nameEnglish: nameEnglish,
      );

  @override
  List<Object?> get props =>
      [compoundId, roles, capabilities, nameArabic, nameEnglish];
}
