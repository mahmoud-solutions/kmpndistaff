import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/finance_repository.dart';

class DecideFinanceDisputeParams extends Equatable {
  const DecideFinanceDisputeParams({
    required this.disputeId,
    required this.decision,
    this.newAmountPiastres,
    required this.note,
  });

  final String disputeId;
  final String decision;
  final int? newAmountPiastres;
  final String note;

  @override
  List<Object?> get props => [disputeId, decision, newAmountPiastres, note];
}

/// decide_dispute.
class DecideFinanceDispute extends UseCase<void, DecideFinanceDisputeParams> {
  const DecideFinanceDispute(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(DecideFinanceDisputeParams params) =>
      _repository.decideDispute(
          disputeId: params.disputeId,
          decision: params.decision,
          newAmountPiastres: params.newAmountPiastres,
          note: params.note);
}
