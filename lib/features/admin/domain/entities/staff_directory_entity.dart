import 'package:equatable/equatable.dart';

/// A row of `staff_list`.
class StaffDirectoryEntity extends Equatable {
  const StaffDirectoryEntity({
    required this.staffMemberId,
    required this.name,
    required this.roles,
    this.profileId,
    this.status,
    this.postArabic,
    this.postEnglish,
    this.isOnDuty = false,
  });

  final String staffMemberId;
  final int? profileId;
  final String name;

  /// Role keys such as gate or tech.
  final List<String> roles;

  /// invited, active, suspended…
  final String? status;
  final String? postArabic;
  final String? postEnglish;
  final bool isOnDuty;

  @override
  List<Object?> get props => [staffMemberId, status, isOnDuty, roles];
}
