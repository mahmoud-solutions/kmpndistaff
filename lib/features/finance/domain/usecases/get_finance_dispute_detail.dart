import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_backend_entities.dart';
import '../repositories/finance_repository.dart';

/// dispute_detail.
class GetFinanceDisputeDetail
    extends UseCase<FinanceDisputeDetailEntity, String> {
  const GetFinanceDisputeDetail(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<FinanceDisputeDetailEntity> call(String params) =>
      _repository.getDisputeDetail(params);
}
