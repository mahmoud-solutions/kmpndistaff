import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/gate_repository.dart';

/// admit_walkin after the resident approved.
class AdmitWalkin extends UseCase<void, String> {
  const AdmitWalkin(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(String params) => _repository.admitWalkin(params);
}
