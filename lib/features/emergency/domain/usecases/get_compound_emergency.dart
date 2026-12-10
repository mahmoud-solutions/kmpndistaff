import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/sos_case_entity.dart';
import '../repositories/emergency_repository.dart';

/// active_emergency_info + emergency_status (gates that confirmed).
class GetCompoundEmergency extends UseCase<CompoundEmergencyEntity?, int> {
  const GetCompoundEmergency(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultFuture<CompoundEmergencyEntity?> call(int params) =>
      _repository.getActiveEmergency(params);
}
