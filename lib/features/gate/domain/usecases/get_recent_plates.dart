import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_walkin_entities.dart';
import '../repositories/gate_repository.dart';

/// recent_plates of the gate.
class GetRecentPlates extends UseCase<List<GateRecentPlateEntity>, int> {
  const GetRecentPlates(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GateRecentPlateEntity>> call(int params) =>
      _repository.getRecentPlates(params);
}
