import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/finance_repository.dart';

/// accept_refund_exception.
class AcceptRefundException extends UseCase<void, String> {
  const AcceptRefundException(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(String params) => _repository.acceptRefundException(params);
}
