import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/residents_backend_entities.dart';
import '../repositories/residents_repository.dart';

/// registration_review_data.
class GetRegistrationReview extends UseCase<RegistrationReviewEntity, String> {
  const GetRegistrationReview(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<RegistrationReviewEntity> call(String params) =>
      _repository.getRegistrationReview(params);
}
