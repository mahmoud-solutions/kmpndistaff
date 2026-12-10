import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class ApproveRegistrationParams extends Equatable {
  const ApproveRegistrationParams({
    required this.registrationId,
    required this.version,
  });

  final String registrationId;
  final int version;

  @override
  List<Object?> get props => [registrationId, version];
}

/// approve_registration_id with every field matched.
class ApproveRegistration extends UseCase<void, ApproveRegistrationParams> {
  const ApproveRegistration(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(ApproveRegistrationParams params) =>
      _repository.approveRegistration(
          registrationId: params.registrationId, version: params.version);
}
