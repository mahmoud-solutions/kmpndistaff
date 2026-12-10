import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class RejectRegistrationParams extends Equatable {
  const RejectRegistrationParams({
    required this.registrationId,
    required this.reasonCode,
    required this.message,
    required this.version,
  });

  final String registrationId;
  final String reasonCode;
  final String message;
  final int version;

  @override
  List<Object?> get props => [registrationId, reasonCode, message, version];
}

/// reject_registration: blurry, expired or mismatch.
class RejectRegistration extends UseCase<void, RejectRegistrationParams> {
  const RejectRegistration(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(RejectRegistrationParams params) =>
      _repository.rejectRegistration(
          registrationId: params.registrationId,
          reasonCode: params.reasonCode,
          message: params.message,
          version: params.version);
}
