import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/gate_repository.dart';

/// admit_entry: within 10 minutes of the scan.
class AdmitScannedEntry extends UseCase<void, String> {
  const AdmitScannedEntry(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(String params) => _repository.admitScannedEntry(params);
}
