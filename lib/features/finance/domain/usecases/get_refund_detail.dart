import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_backend_entities.dart';
import '../repositories/finance_repository.dart';

/// refund_detail.
class GetRefundDetail extends UseCase<FinanceRefundDetailEntity, String> {
  const GetRefundDetail(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<FinanceRefundDetailEntity> call(String params) =>
      _repository.getRefund(params);
}
