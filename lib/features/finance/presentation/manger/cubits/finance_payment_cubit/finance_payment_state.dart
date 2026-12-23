import '../../../../domain/entities/finance_payment_detail_entity.dart';

sealed class FinancePaymentState {
  const FinancePaymentState();
}

final class FinancePaymentInitialState extends FinancePaymentState {
  const FinancePaymentInitialState();
}

final class FinancePaymentLoadingState extends FinancePaymentState {
  const FinancePaymentLoadingState();
}

final class FinancePaymentSuccessState extends FinancePaymentState {
  const FinancePaymentSuccessState({required this.payment});

  final FinancePaymentDetailEntity payment;
}

final class FinancePaymentFailureState extends FinancePaymentState {
  const FinancePaymentFailureState({required this.message});

  final String message;
}
