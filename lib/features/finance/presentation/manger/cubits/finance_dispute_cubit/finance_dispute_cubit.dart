import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../domain/usecases/decide_finance_dispute.dart';
import '../../../../domain/usecases/get_finance_dispute_detail.dart';
import '../../../../domain/usecases/open_finance_dispute.dart';
import '../../../../helpers/finance_helpers.dart';
import 'finance_dispute_state.dart';

class FinanceDisputeCubit extends Cubit<FinanceDisputeState> {
  FinanceDisputeCubit(
    this.getFinanceDisputeDetail,
    this.openFinanceDispute,
    this.decideFinanceDispute, {
    required this.disputeId,
  }) : super(FinanceDisputeInitialState(
            decision: financeDisputeDecisionCodes.first));

  final GetFinanceDisputeDetail getFinanceDisputeDetail;
  final OpenFinanceDispute openFinanceDispute;
  final DecideFinanceDispute decideFinanceDispute;
  final String disputeId;

  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  Future<void> getDetail() async {
    emit(FinanceDisputeLoadingState(decision: state.decision));
    final result = await getFinanceDisputeDetail(disputeId);
    result.fold(
      (failure) => emit(FinanceDisputeFailureState(
          message: failure.toLocalizedMessage(), decision: state.decision)),
      (detail) {
        emit(FinanceDisputeSuccessState(
            decision: state.decision, detail: detail));
        if (detail.status == 'new') openFinanceDispute(disputeId);
      },
    );
  }

  void selectDecision(String decision) => emit(
      FinanceDisputeSuccessState(decision: decision, detail: state.detail));

  Future<void> postDecision() async {
    final detail = state.detail;
    if (detail == null) return;
    final missingMessage = getDisputeDecisionMissingMessage(
      decision: state.decision,
      amountText: amountController.text,
      note: noteController.text,
      balancePiastres: detail.balancePiastres,
    );
    if (missingMessage != null) {
      emit(FinanceDisputeSendFailureState(
          message: missingMessage, decision: state.decision, detail: detail));
      return;
    }
    emit(FinanceDisputeSendLoadingState(
        decision: state.decision, detail: detail));
    final result = await decideFinanceDispute(DecideFinanceDisputeParams(
      disputeId: disputeId,
      decision: state.decision,
      newAmountPiastres: state.decision == 'reduce'
          ? getPiastresOf(amountController.text)
          : null,
      note: noteController.text,
    ));
    result.fold(
      (failure) => emit(FinanceDisputeSendFailureState(
          message: failure.toLocalizedMessage(),
          decision: state.decision,
          detail: detail)),
      (_) => emit(FinanceDisputeSendSuccessState(
          decision: state.decision, detail: detail)),
    );
  }

  @override
  Future<void> close() {
    amountController.dispose();
    noteController.dispose();
    return super.close();
  }
}
