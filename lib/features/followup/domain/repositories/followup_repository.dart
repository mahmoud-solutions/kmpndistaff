import '../../../../core/result/result.dart';
import '../entities/followup_backend_entities.dart';

abstract interface class FollowupRepository {
  /// followup_home figures.
  ResultFuture<FollowupHomeEntity> getHome(int compoundId);

  /// ratings_list: all, low, high or reviewed.
  ResultFuture<List<RatingRowEntity>> getRatings(
      {required int compoundId, required String filter});

  /// rating_detail.
  ResultFuture<RatingRowEntity> getRating(String ratingId);

  /// ratings_by_technician: month or three_months.
  ResultFuture<List<TechnicianScoreEntity>> getByTechnician(
      {required int compoundId, required String period});

  /// close_rating without reopening.
  ResultVoid closeRating(String ratingId);

  /// reopen_from_rating for the same technician.
  ResultVoid reopenFromRating(String ratingId);
}
