import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/followup_repository.dart';

/// close_rating without reopening.
class CloseRating extends UseCase<void, String> {
  const CloseRating(this._repository);

  final FollowupRepository _repository;

  @override
  ResultVoid call(String params) => _repository.closeRating(params);
}
