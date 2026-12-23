import '../../../../domain/entities/finance_bill_detail_entity.dart';

sealed class FinanceBillState {
  const FinanceBillState({this.bill});

  final FinanceBillDetailEntity? bill;
}

final class FinanceBillInitialState extends FinanceBillState {
  const FinanceBillInitialState();
}

final class FinanceBillLoadingState extends FinanceBillState {
  const FinanceBillLoadingState();
}

final class FinanceBillSuccessState extends FinanceBillState {
  const FinanceBillSuccessState({required super.bill});
}

final class FinanceBillFailureState extends FinanceBillState {
  const FinanceBillFailureState({required this.message});

  final String message;
}

final class FinanceBillRemindLoadingState extends FinanceBillState {
  const FinanceBillRemindLoadingState({required super.bill});
}

final class FinanceBillRemindSuccessState extends FinanceBillState {
  const FinanceBillRemindSuccessState({required super.bill});
}

final class FinanceBillRemindFailureState extends FinanceBillState {
  const FinanceBillRemindFailureState(
      {required this.message, required super.bill});

  final String message;
}
