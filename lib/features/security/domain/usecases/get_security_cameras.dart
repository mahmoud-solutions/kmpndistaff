import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/security_incident_records.dart';
import '../repositories/security_repository.dart';

class GetSecurityCameras extends UseCase<List<SecurityCameraRowEntity>, int> {
  const GetSecurityCameras(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<List<SecurityCameraRowEntity>> call(int params) =>
      _repository.getCameras(params);
}
