import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_backend_entities.dart';
import '../repositories/finance_repository.dart';

class GetFinanceOverdueUnitsParams extends Equatable {
  const GetFinanceOverdueUnitsParams({
    required this.compoundId,
    required this.age,
  });

  final int compoundId;
  final String age;

  @override
  List<Object?> get props => [compoundId, age];
}

/// overdue_units.
class GetFinanceOverdueUnits extends UseCase<List<FinanceOverdueUnitRowEntity>,
    GetFinanceOverdueUnitsParams> {
  const GetFinanceOverdueUnits(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<List<FinanceOverdueUnitRowEntity>> call(
          GetFinanceOverdueUnitsParams params) =>
      _repository.getOverdueUnits(
          compoundId: params.compoundId, age: params.age);
}
