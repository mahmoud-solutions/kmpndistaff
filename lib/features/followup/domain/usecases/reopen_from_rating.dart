import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/followup_repository.dart';

/// reopen_from_rating for the same technician.
class ReopenFromRating extends UseCase<void, String> {
  const ReopenFromRating(this._repository);

  final FollowupRepository _repository;

  @override
  ResultVoid call(String params) => _repository.reopenFromRating(params);
}
