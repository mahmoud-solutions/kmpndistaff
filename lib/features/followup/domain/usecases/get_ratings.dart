import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/followup_backend_entities.dart';
import '../repositories/followup_repository.dart';

class GetRatingsParams extends Equatable {
  const GetRatingsParams({
    required this.compoundId,
    required this.filter,
  });

  final int compoundId;
  final String filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// ratings_list: all, low, high or reviewed.
class GetRatings extends UseCase<List<RatingRowEntity>, GetRatingsParams> {
  const GetRatings(this._repository);

  final FollowupRepository _repository;

  @override
  ResultFuture<List<RatingRowEntity>> call(GetRatingsParams params) =>
      _repository.getRatings(
          compoundId: params.compoundId, filter: params.filter);
}
