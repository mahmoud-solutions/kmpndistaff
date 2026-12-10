import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class SetMemberPermissionsParams extends Equatable {
  const SetMemberPermissionsParams({
    required this.membershipId,
    required this.visitorPasses,
    required this.familyMembers,
    required this.facilityBooking,
    required this.registerCars,
  });

  final String membershipId;
  final bool visitorPasses;
  final bool familyMembers;
  final bool facilityBooking;
  final bool registerCars;

  @override
  List<Object?> get props => [
        membershipId,
        visitorPasses,
        familyMembers,
        facilityBooking,
        registerCars
      ];
}

/// set_member_permissions.
class SetMemberPermissions extends UseCase<void, SetMemberPermissionsParams> {
  const SetMemberPermissions(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(SetMemberPermissionsParams params) =>
      _repository.setMemberPermissions(
          membershipId: params.membershipId,
          visitorPasses: params.visitorPasses,
          familyMembers: params.familyMembers,
          facilityBooking: params.facilityBooking,
          registerCars: params.registerCars);
}
