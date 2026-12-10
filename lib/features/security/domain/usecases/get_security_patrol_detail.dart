import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/security_backend_entities.dart';
import '../repositories/security_repository.dart';

/// my_patrol: progress and next point for a patrol run.
class GetSecurityPatrolDetail
    extends UseCase<SecurityPatrolDetailEntity, String> {
  const GetSecurityPatrolDetail(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecurityPatrolDetailEntity> call(String params) =>
      _repository.getPatrolDetail(params);
}
