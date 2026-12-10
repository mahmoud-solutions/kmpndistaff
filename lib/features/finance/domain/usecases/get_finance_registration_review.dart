import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_backend_entities.dart';
import '../repositories/finance_repository.dart';

/// registration_review_data.
class GetFinanceRegistrationReview
    extends UseCase<FinanceRegistrationReviewEntity, String> {
  const GetFinanceRegistrationReview(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<FinanceRegistrationReviewEntity> call(String params) =>
      _repository.getRegistrationReview(params);
}
