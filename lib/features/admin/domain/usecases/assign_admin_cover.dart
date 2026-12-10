import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/admin_repository.dart';

class AssignAdminCoverParams extends Equatable {
  const AssignAdminCoverParams({
    required this.scheduleId,
    required this.staffMemberId,
  });

  final String scheduleId;
  final String staffMemberId;

  @override
  List<Object?> get props => [scheduleId, staffMemberId];
}

/// assign_cover.
class AssignAdminCover extends UseCase<void, AssignAdminCoverParams> {
  const AssignAdminCover(this._repository);

  final AdminRepository _repository;

  @override
  ResultVoid call(AssignAdminCoverParams params) => _repository.assignCover(
      scheduleId: params.scheduleId, staffMemberId: params.staffMemberId);
}
