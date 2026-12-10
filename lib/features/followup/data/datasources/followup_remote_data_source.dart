import '../../domain/entities/followup_backend_entities.dart';

/// Calls of the Followup feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class FollowupRemoteDataSource {
  Future<FollowupHomeEntity> getHome(int compoundId);

  Future<List<RatingRowEntity>> getRatings(
      {required int compoundId, required String filter});

  Future<RatingRowEntity> getRating(String ratingId);

  Future<List<TechnicianScoreEntity>> getByTechnician(
      {required int compoundId, required String period});

  Future<void> closeRating(String ratingId);

  Future<void> reopenFromRating(String ratingId);
}
