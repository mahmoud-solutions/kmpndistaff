import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/admin_backend_entities.dart';
import '../repositories/admin_repository.dart';

/// admin_roles.
class GetAdminRoles extends UseCase<AdminRolesDirectoryEntity, int> {
  const GetAdminRoles(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<AdminRolesDirectoryEntity> call(int params) =>
      _repository.getRoles(params);
}
