import '../../../../domain/entities/finance_registration_row_entity.dart';

sealed class FinanceRegistrationsState {
  const FinanceRegistrationsState();
}

final class FinanceRegistrationsInitialState extends FinanceRegistrationsState {
  const FinanceRegistrationsInitialState();
}

final class FinanceRegistrationsLoadingState extends FinanceRegistrationsState {
  const FinanceRegistrationsLoadingState();
}

final class FinanceRegistrationsSuccessState extends FinanceRegistrationsState {
  const FinanceRegistrationsSuccessState({required this.rows});

  final List<FinanceRegistrationRowEntity> rows;
}

final class FinanceRegistrationsEmptyState extends FinanceRegistrationsState {
  const FinanceRegistrationsEmptyState();
}

final class FinanceRegistrationsFailureState extends FinanceRegistrationsState {
  const FinanceRegistrationsFailureState({required this.message});

  final String message;
}
