import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_walkin_entities.dart';
import '../repositories/gate_repository.dart';

/// active_emergency_info: null when there is none.
class GetActiveEmergency extends UseCase<GateEmergencyEntity?, int> {
  const GetActiveEmergency(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateEmergencyEntity?> call(int params) =>
      _repository.getActiveEmergency(params);
}
