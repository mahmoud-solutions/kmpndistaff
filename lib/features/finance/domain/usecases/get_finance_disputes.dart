import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_backend_entities.dart';
import '../repositories/finance_repository.dart';

class GetFinanceDisputesParams extends Equatable {
  const GetFinanceDisputesParams({
    required this.compoundId,
    required this.status,
  });

  final int compoundId;
  final String status;

  @override
  List<Object?> get props => [compoundId, status];
}

/// disputes_list.
class GetFinanceDisputes
    extends UseCase<List<FinanceDisputeRowEntity>, GetFinanceDisputesParams> {
  const GetFinanceDisputes(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<List<FinanceDisputeRowEntity>> call(
          GetFinanceDisputesParams params) =>
      _repository.getDisputes(
          compoundId: params.compoundId, status: params.status);
}
