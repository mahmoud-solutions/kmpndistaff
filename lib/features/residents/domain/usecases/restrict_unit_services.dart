import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class RestrictUnitServicesParams extends Equatable {
  const RestrictUnitServicesParams({
    required this.unitId,
    required this.reason,
    required this.services,
    this.note,
  });

  final int unitId;
  final String reason;
  final List<String> services;
  final String? note;

  @override
  List<Object?> get props => [unitId, reason, services, note];
}

/// restrict_services.
class RestrictUnitServices extends UseCase<void, RestrictUnitServicesParams> {
  const RestrictUnitServices(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(RestrictUnitServicesParams params) =>
      _repository.restrictServices(
          unitId: params.unitId,
          reason: params.reason,
          services: params.services,
          note: params.note);
}
