import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/security_backend_entities.dart';
import '../repositories/security_repository.dart';

/// patrol_overview: today's patrol runs.
class GetSecurityPatrolOverview
    extends UseCase<List<SecurityPatrolRunEntity>, int> {
  const GetSecurityPatrolOverview(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<List<SecurityPatrolRunEntity>> call(int params) =>
      _repository.getPatrolOverview(params);
}
