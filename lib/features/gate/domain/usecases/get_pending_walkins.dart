import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_walkin_entities.dart';
import '../repositories/gate_repository.dart';

/// pending_walkins of the gate.
class GetPendingWalkins extends UseCase<List<GatePendingWalkinEntity>, int> {
  const GetPendingWalkins(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GatePendingWalkinEntity>> call(int params) =>
      _repository.getPendingWalkins(params);
}
