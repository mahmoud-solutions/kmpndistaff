import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/security_backend_entities.dart';
import '../repositories/security_repository.dart';

/// security_home.
class GetSecuritySummary extends UseCase<SecuritySummaryEntity, int> {
  const GetSecuritySummary(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecuritySummaryEntity> call(int params) =>
      _repository.getSummary(params);
}
