import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/gate_repository.dart';

/// log_walkin_no_answer after a timeout.
class LogWalkinNoAnswer extends UseCase<void, String> {
  const LogWalkinNoAnswer(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(String params) => _repository.logWalkinNoAnswer(params);
}
