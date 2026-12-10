import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/residents_backend_entities.dart';
import '../repositories/residents_repository.dart';

/// resident_profile: resident details, memberships, vehicles and active passes.
class GetResidentProfile extends UseCase<ResidentProfileEntity, int> {
  const GetResidentProfile(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<ResidentProfileEntity> call(int params) =>
      _repository.getResidentProfile(params);
}
