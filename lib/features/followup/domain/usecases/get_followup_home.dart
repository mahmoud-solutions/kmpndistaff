import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/followup_backend_entities.dart';
import '../repositories/followup_repository.dart';

/// followup_home figures.
class GetFollowupHome extends UseCase<FollowupHomeEntity, int> {
  const GetFollowupHome(this._repository);

  final FollowupRepository _repository;

  @override
  ResultFuture<FollowupHomeEntity> call(int params) =>
      _repository.getHome(params);
}
