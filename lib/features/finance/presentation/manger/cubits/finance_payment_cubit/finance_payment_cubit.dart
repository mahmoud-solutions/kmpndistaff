import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../domain/usecases/get_finance_payment_detail_use_case.dart';
import 'finance_payment_state.dart';

class FinancePaymentCubit extends Cubit<FinancePaymentState> {
  FinancePaymentCubit(this.getFinancePaymentDetailUseCase,
      {required this.paymentId})
      : super(const FinancePaymentInitialState());

  final GetFinancePaymentDetailUseCase getFinancePaymentDetailUseCase;
  final String paymentId;

  Future<void> getPayment() async {
    emit(const FinancePaymentLoadingState());
    final result = await getFinancePaymentDetailUseCase(paymentId);
    result.fold(
      (failure) => emit(
          FinancePaymentFailureState(message: failure.toLocalizedMessage())),
      (payment) => emit(FinancePaymentSuccessState(payment: payment)),
    );
  }
}
