import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_backend_entities.dart';
import '../repositories/finance_repository.dart';

class GetFinanceRowsParams extends Equatable {
  const GetFinanceRowsParams({
    required this.compoundId,
    required this.kind,
    required this.filter,
  });

  final int compoundId;
  final FinanceListKind kind;
  final String filter;

  @override
  List<Object?> get props => [compoundId, kind, filter];
}

/// invoices_list, payments_list or refunds_list with their filter.
class GetFinanceRows
    extends UseCase<List<FinanceRowEntity>, GetFinanceRowsParams> {
  const GetFinanceRows(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<List<FinanceRowEntity>> call(GetFinanceRowsParams params) =>
      _repository.getRows(
          compoundId: params.compoundId,
          kind: params.kind,
          filter: params.filter);
}
