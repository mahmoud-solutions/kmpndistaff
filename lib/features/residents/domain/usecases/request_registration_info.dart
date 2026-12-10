import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class RequestRegistrationInfoParams extends Equatable {
  const RequestRegistrationInfoParams({
    required this.registrationId,
    required this.message,
    required this.version,
  });

  final String registrationId;
  final String message;
  final int version;

  @override
  List<Object?> get props => [registrationId, message, version];
}

/// request_registration_info.
class RequestRegistrationInfo
    extends UseCase<void, RequestRegistrationInfoParams> {
  const RequestRegistrationInfo(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(RequestRegistrationInfoParams params) =>
      _repository.requestRegistrationInfo(
          registrationId: params.registrationId,
          message: params.message,
          version: params.version);
}
