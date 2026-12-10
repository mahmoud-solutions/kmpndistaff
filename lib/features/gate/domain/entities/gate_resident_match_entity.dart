import 'package:equatable/equatable.dart';

/// A person linked to a unit in `search_residents` (household member or
/// someone holding an active pass).
class GateLinkedPersonEntity extends Equatable {
  const GateLinkedPersonEntity({required this.name, this.line});

  final String name;
  final String? line;

  @override
  List<Object?> get props => [name, line];
}

/// A row of `search_residents`.
class GateResidentMatchEntity extends Equatable {
  const GateResidentMatchEntity({
    required this.profileId,
    required this.name,
    required this.unitId,
    this.unitName,
    this.role,
    this.isPrimary = false,
    this.maskedPhone,
    this.household = const [],
    this.passHolders = const [],
  });

  final int profileId;
  final String name;
  final int unitId;
  final String? unitName;

  /// owner, tenant, family_adult…
  final String? role;
  final bool isPrimary;

  /// Masked unless the officer has residents.records.view.
  final String? maskedPhone;
  final List<GateLinkedPersonEntity> household;
  final List<GateLinkedPersonEntity> passHolders;

  @override
  List<Object?> get props => [profileId, unitId, name, unitName, role];
}
