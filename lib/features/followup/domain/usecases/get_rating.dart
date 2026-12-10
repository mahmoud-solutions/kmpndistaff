import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/followup_backend_entities.dart';
import '../repositories/followup_repository.dart';

/// rating_detail.
class GetRating extends UseCase<RatingRowEntity, String> {
  const GetRating(this._repository);

  final FollowupRepository _repository;

  @override
  ResultFuture<RatingRowEntity> call(String params) =>
      _repository.getRating(params);
}
