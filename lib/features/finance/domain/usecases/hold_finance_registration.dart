import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/finance_repository.dart';

class HoldFinanceRegistrationParams extends Equatable {
  const HoldFinanceRegistrationParams({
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

/// hold_registration_finance.
class HoldFinanceRegistration
    extends UseCase<void, HoldFinanceRegistrationParams> {
  const HoldFinanceRegistration(this._repository);

  final FinanceRepository _repository;

  @override
  ResultVoid call(HoldFinanceRegistrationParams params) =>
      _repository.holdRegistrationFinance(
          registrationId: params.registrationId,
          note: params.note,
          expectedVersion: params.expectedVersion);
}
