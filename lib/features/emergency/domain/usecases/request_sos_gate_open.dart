import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/emergency_repository.dart';

/// sos_request_gate_open for the ambulance.
class RequestSosGateOpen extends UseCase<void, String> {
  const RequestSosGateOpen(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultVoid call(String params) => _repository.requestGateOpen(params);
}
