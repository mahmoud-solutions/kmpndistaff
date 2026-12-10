import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_backend_entities.dart';
import '../repositories/finance_repository.dart';

class GetFinanceReportsParams extends Equatable {
  const GetFinanceReportsParams({
    required this.compoundId,
    required this.range,
  });

  final int compoundId;
  final String range;

  @override
  List<Object?> get props => [compoundId, range];
}

/// finance_reports.
class GetFinanceReports
    extends UseCase<FinanceReportEntity, GetFinanceReportsParams> {
  const GetFinanceReports(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<FinanceReportEntity> call(GetFinanceReportsParams params) =>
      _repository.getReports(
          compoundId: params.compoundId, range: params.range);
}
