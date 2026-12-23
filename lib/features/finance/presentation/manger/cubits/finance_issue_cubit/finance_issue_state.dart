import '../../../../domain/entities/finance_issue_form_entity.dart';

sealed class FinanceIssueState {
  const FinanceIssueState({required this.form});

  final FinanceIssueFormEntity form;
}

final class FinanceIssueInitialState extends FinanceIssueState {
  const FinanceIssueInitialState({required super.form});
}

final class FinanceIssueSuccessState extends FinanceIssueState {
  const FinanceIssueSuccessState({required super.form});
}

final class FinanceIssueFailureState extends FinanceIssueState {
  const FinanceIssueFailureState({required this.message, required super.form});

  final String message;
}

final class FinanceIssueIssueLoadingState extends FinanceIssueState {
  const FinanceIssueIssueLoadingState({required super.form});
}

final class FinanceIssueIssueSuccessState extends FinanceIssueState {
  const FinanceIssueIssueSuccessState({required super.form});
}
