import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../domain/usecases/get_finance_bill_detail_use_case.dart';
import '../../../../domain/usecases/post_finance_bill_reminder_use_case.dart';
import 'finance_bill_state.dart';

class FinanceBillCubit extends Cubit<FinanceBillState> {
  FinanceBillCubit(
    this.getFinanceBillDetailUseCase,
    this.postFinanceBillReminderUseCase, {
    required this.billId,
  }) : super(const FinanceBillInitialState());

  final GetFinanceBillDetailUseCase getFinanceBillDetailUseCase;
  final PostFinanceBillReminderUseCase postFinanceBillReminderUseCase;
  final String billId;

  Future<void> getBill() async {
    if (state.bill == null) emit(const FinanceBillLoadingState());
    final result = await getFinanceBillDetailUseCase(billId);
    result.fold(
      (failure) =>
          emit(FinanceBillFailureState(message: failure.toLocalizedMessage())),
      (bill) => emit(FinanceBillSuccessState(bill: bill)),
    );
  }

  Future<void> postReminder() async {
    emit(FinanceBillRemindLoadingState(bill: state.bill));
    final result = await postFinanceBillReminderUseCase(billId);
    result.fold(
      (failure) => emit(FinanceBillRemindFailureState(
          message: failure.toLocalizedMessage(), bill: state.bill)),
      (_) => emit(FinanceBillRemindSuccessState(bill: state.bill)),
    );
  }
}
