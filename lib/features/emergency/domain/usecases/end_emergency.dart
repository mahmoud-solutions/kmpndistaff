import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/emergency_repository.dart';

/// end_emergency: only who declared it.
class EndEmergency extends UseCase<void, String> {
  const EndEmergency(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultVoid call(String params) => _repository.endEmergency(params);
}
