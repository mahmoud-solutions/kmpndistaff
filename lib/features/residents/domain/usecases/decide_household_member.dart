import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class DecideHouseholdMemberParams extends Equatable {
  const DecideHouseholdMemberParams({
    required this.invitationId,
    required this.approve,
    this.reason,
  });

  final String invitationId;
  final bool approve;
  final String? reason;

  @override
  List<Object?> get props => [invitationId, approve, reason];
}

/// decide_household_member.
class DecideHouseholdMember extends UseCase<void, DecideHouseholdMemberParams> {
  const DecideHouseholdMember(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(DecideHouseholdMemberParams params) =>
      _repository.decideHouseholdMember(
          invitationId: params.invitationId,
          approve: params.approve,
          reason: params.reason);
}
