import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/finance_repository.dart';

/// open_dispute.
class OpenFinanceDispute extends UseCase<void, String> {
  const OpenFinanceDispute(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(String params) => _repository.openDispute(params);
}
