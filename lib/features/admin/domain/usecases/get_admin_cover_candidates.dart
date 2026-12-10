import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/admin_backend_entities.dart';
import '../repositories/admin_repository.dart';

class GetAdminCoverCandidatesParams extends Equatable {
  const GetAdminCoverCandidatesParams({
    required this.compoundId,
    required this.scheduleId,
  });

  final int compoundId;
  final String scheduleId;

  @override
  List<Object?> get props => [compoundId, scheduleId];
}

/// cover_candidates joined with staff_list.
class GetAdminCoverCandidates extends UseCase<List<AdminCoverCandidateEntity>,
    GetAdminCoverCandidatesParams> {
  const GetAdminCoverCandidates(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<List<AdminCoverCandidateEntity>> call(
          GetAdminCoverCandidatesParams params) =>
      _repository.getCoverCandidates(
          compoundId: params.compoundId, scheduleId: params.scheduleId);
}
