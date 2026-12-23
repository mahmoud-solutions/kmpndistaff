import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_unit_targets_entity.dart';
import '../repositories/finance_repository.dart';

class GetFinanceUnitTargetsUseCase extends UseCase<List<FinanceBuildingTargetEntity>, int> {
  const GetFinanceUnitTargetsUseCase(this.financeRepository);

  final FinanceRepository financeRepository;

  @override
  ResultFuture<List<FinanceBuildingTargetEntity>> call(int params) => financeRepository.getUnitTargets(params);
}
