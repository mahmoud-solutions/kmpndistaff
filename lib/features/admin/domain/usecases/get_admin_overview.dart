import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/admin_backend_entities.dart';
import '../repositories/admin_repository.dart';

/// admin_overview.
class GetAdminOverview extends UseCase<AdminOverviewEntity, int> {
  const GetAdminOverview(this._repository);

  final AdminRepository _repository;

  @override
  ResultFuture<AdminOverviewEntity> call(int params) =>
      _repository.getOverview(params);
}
