import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/security_incident_records.dart';
import '../repositories/security_repository.dart';

class GetSecurityIncidentDetail
    extends UseCase<SecurityIncidentDetailEntity, int> {
  const GetSecurityIncidentDetail(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecurityIncidentDetailEntity> call(int params) =>
      _repository.getIncidentDetail(params);
}
