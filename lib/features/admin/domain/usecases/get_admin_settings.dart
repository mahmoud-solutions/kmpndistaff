import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/admin_backend_entities.dart';
import '../repositories/admin_repository.dart';

/// admin_settings.
class GetAdminSettings extends UseCase<AdminSettingsEntity, int> {
  const GetAdminSettings(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<AdminSettingsEntity> call(int params) =>
      _repository.getSettings(params);
}
