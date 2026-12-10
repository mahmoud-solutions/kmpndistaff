import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/finance_backend_entities.dart';
import '../repositories/finance_repository.dart';

class PreviewFinanceInvoiceRunParams extends Equatable {
  const PreviewFinanceInvoiceRunParams({
    required this.compoundId,
    required this.billType,
    required this.period,
    required this.periodStart,
    required this.dueOn,
    this.unitIds,
  });

  final int compoundId;
  final String billType;
  final String period;
  final String periodStart;
  final String dueOn;
  final List<int>? unitIds;

  @override
  List<Object?> get props =>
      [compoundId, billType, period, periodStart, dueOn, unitIds];
}

/// preview_invoice_run.
class PreviewFinanceInvoiceRun extends UseCase<FinanceInvoicePreviewEntity,
    PreviewFinanceInvoiceRunParams> {
  const PreviewFinanceInvoiceRun(this._repository);

  final FinanceRepository _repository;

  @override
  ResultFuture<FinanceInvoicePreviewEntity> call(
          PreviewFinanceInvoiceRunParams params) =>
      _repository.previewInvoiceRun(
          compoundId: params.compoundId,
          billType: params.billType,
          period: params.period,
          periodStart: params.periodStart,
          dueOn: params.dueOn,
          unitIds: params.unitIds);
}
