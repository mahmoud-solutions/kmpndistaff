import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/admin_backend_entities.dart';
import '../repositories/admin_repository.dart';

/// staff_profile.
class GetAdminStaffProfile extends UseCase<AdminStaffProfileEntity, String> {
  const GetAdminStaffProfile(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<AdminStaffProfileEntity> call(String params) =>
      _repository.getStaffProfile(params);
}
