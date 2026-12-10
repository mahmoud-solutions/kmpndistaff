import '../../../../core/result/result.dart';
import '../../domain/entities/followup_backend_entities.dart';
import '../../domain/repositories/followup_repository.dart';
import '../datasources/followup_remote_data_source.dart';

class FollowupRepositoryImpl implements FollowupRepository {
  FollowupRepositoryImpl(this._remote);

  final FollowupRemoteDataSource _remote;

  @override
  ResultFuture<FollowupHomeEntity> getHome(int compoundId) =>
      runAndCatchFailure(() => _remote.getHome(compoundId));

  @override
  ResultFuture<List<RatingRowEntity>> getRatings(
          {required int compoundId, required String filter}) =>
      runAndCatchFailure(
          () => _remote.getRatings(compoundId: compoundId, filter: filter));

  @override
  ResultFuture<RatingRowEntity> getRating(String ratingId) =>
      runAndCatchFailure(() => _remote.getRating(ratingId));

  @override
  ResultFuture<List<TechnicianScoreEntity>> getByTechnician(
          {required int compoundId, required String period}) =>
      runAndCatchFailure(() =>
          _remote.getByTechnician(compoundId: compoundId, period: period));

  @override
  ResultVoid closeRating(String ratingId) =>
      runAndCatchFailure(() => _remote.closeRating(ratingId));

  @override
  ResultVoid reopenFromRating(String ratingId) =>
      runAndCatchFailure(() => _remote.reopenFromRating(ratingId));
}
