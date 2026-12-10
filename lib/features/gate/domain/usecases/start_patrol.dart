import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_patrol_progress_entity.dart';
import '../repositories/gate_repository.dart';

/// start_patrol on a route (it returns the run already going, if any), then
/// my_patrol for its progress.
class StartPatrol extends UseCase<GatePatrolProgressEntity, String> {
  const StartPatrol(this._repository);

  final GateRepository _repository;

  /// [params] is the route key, for example `night`.
  @override
  ResultFuture<GatePatrolProgressEntity> call(String params) =>
      _repository.startPatrol(params);
}
