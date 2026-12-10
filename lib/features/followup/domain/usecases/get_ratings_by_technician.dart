import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/followup_backend_entities.dart';
import '../repositories/followup_repository.dart';

class GetRatingsByTechnicianParams extends Equatable {
  const GetRatingsByTechnicianParams({
    required this.compoundId,
    required this.period,
  });

  final int compoundId;
  final String period;

  @override
  List<Object?> get props => [compoundId, period];
}

/// ratings_by_technician: month or three_months.
class GetRatingsByTechnician
    extends UseCase<List<TechnicianScoreEntity>, GetRatingsByTechnicianParams> {
  const GetRatingsByTechnician(this._repository);

  final FollowupRepository _repository;

  @override
  ResultFuture<List<TechnicianScoreEntity>> call(
          GetRatingsByTechnicianParams params) =>
      _repository.getByTechnician(
          compoundId: params.compoundId, period: params.period);
}
