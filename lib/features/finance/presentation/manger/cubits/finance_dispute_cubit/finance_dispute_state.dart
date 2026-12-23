import '../../../../domain/entities/finance_backend_entities.dart';

sealed class FinanceDisputeState {
  const FinanceDisputeState({required this.decision, this.detail});

  final String decision;
  final FinanceDisputeDetailEntity? detail;
}

final class FinanceDisputeInitialState extends FinanceDisputeState {
  const FinanceDisputeInitialState({required super.decision});
}

final class FinanceDisputeLoadingState extends FinanceDisputeState {
  const FinanceDisputeLoadingState({required super.decision});
}

final class FinanceDisputeSuccessState extends FinanceDisputeState {
  const FinanceDisputeSuccessState(
      {required super.decision, required super.detail});
}

final class FinanceDisputeFailureState extends FinanceDisputeState {
  const FinanceDisputeFailureState(
      {required this.message, required super.decision});

  final String message;
}

final class FinanceDisputeSendLoadingState extends FinanceDisputeState {
  const FinanceDisputeSendLoadingState(
      {required super.decision, required super.detail});
}

final class FinanceDisputeSendSuccessState extends FinanceDisputeState {
  const FinanceDisputeSendSuccessState(
      {required super.decision, required super.detail});
}

final class FinanceDisputeSendFailureState extends FinanceDisputeState {
  const FinanceDisputeSendFailureState({
    required this.message,
    required super.decision,
    required super.detail,
  });

  final String message;
}
