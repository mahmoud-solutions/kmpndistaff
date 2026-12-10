import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_backend_entities.dart';
import '../repositories/finance_repository.dart';

/// finance_home figures.
class GetFinanceHome extends UseCase<FinanceHomeEntity, int> {
  const GetFinanceHome(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<FinanceHomeEntity> call(int params) =>
      _repository.getHome(params);
}
