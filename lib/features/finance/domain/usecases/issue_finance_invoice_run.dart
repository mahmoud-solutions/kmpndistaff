import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/finance_repository.dart';

class IssueFinanceInvoiceRunParams extends Equatable {
  const IssueFinanceInvoiceRunParams({
    required this.compoundId,
    required this.billType,
    required this.period,
    required this.periodStart,
    required this.dueOn,
    this.unitIds,
    required this.expectedCount,
    required this.expectedTotalPiastres,
  });

  final int compoundId;
  final String billType;
  final String period;
  final String periodStart;
  final String dueOn;
  final List<int>? unitIds;
  final int expectedCount;
  final int expectedTotalPiastres;

  @override
  List<Object?> get props => [
        compoundId,
        billType,
        period,
        periodStart,
        dueOn,
        unitIds,
        expectedCount,
        expectedTotalPiastres
      ];
}

/// issue_invoice_run.
class IssueFinanceInvoiceRun
    extends UseCase<void, IssueFinanceInvoiceRunParams> {
  const IssueFinanceInvoiceRun(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(IssueFinanceInvoiceRunParams params) =>
      _repository.issueInvoiceRun(
          compoundId: params.compoundId,
          billType: params.billType,
          period: params.period,
          periodStart: params.periodStart,
          dueOn: params.dueOn,
          unitIds: params.unitIds,
          expectedCount: params.expectedCount,
          expectedTotalPiastres: params.expectedTotalPiastres);
}
