import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/gate_repository.dart';

/// cancel_walkin while it still waits.
class CancelWalkin extends UseCase<void, String> {
  const CancelWalkin(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(String params) => _repository.cancelWalkin(params);
}
