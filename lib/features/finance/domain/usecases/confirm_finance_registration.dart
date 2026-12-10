import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/finance_repository.dart';

class ConfirmFinanceRegistrationParams extends Equatable {
  const ConfirmFinanceRegistrationParams({
    required this.registrationId,
    required this.note,
    required this.expectedVersion,
  });

  final String registrationId;
  final String note;
  final int expectedVersion;

  @override
  List<Object?> get props => [registrationId, note, expectedVersion];
}

/// confirm_registration_finance.
class ConfirmFinanceRegistration
    extends UseCase<void, ConfirmFinanceRegistrationParams> {
  const ConfirmFinanceRegistration(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(ConfirmFinanceRegistrationParams params) =>
      _repository.confirmRegistrationFinance(
          registrationId: params.registrationId,
          note: params.note,
          expectedVersion: params.expectedVersion);
}
