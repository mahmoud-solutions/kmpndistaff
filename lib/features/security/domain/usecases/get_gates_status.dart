import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_status_entity.dart';
import '../repositories/security_repository.dart';

/// gates_status: entries in the last hour and the scanner's last download.
class GetGatesStatus extends UseCase<List<GateStatusEntity>, int> {
  const GetGatesStatus(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<List<GateStatusEntity>> call(int params) =>
      _repository.getGatesStatus(params);
}
