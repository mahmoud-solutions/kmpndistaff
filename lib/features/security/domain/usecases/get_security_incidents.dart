import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/security_incident_records.dart';
import '../repositories/security_repository.dart';

class GetSecurityIncidentsParams extends Equatable {
  const GetSecurityIncidentsParams(
      {required this.compoundId, required this.isOpen});

  final int compoundId;
  final bool isOpen;

  @override
  List<Object?> get props => [compoundId, isOpen];
}

class GetSecurityIncidents
    extends UseCase<SecurityIncidentsPageEntity, GetSecurityIncidentsParams> {
  const GetSecurityIncidents(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecurityIncidentsPageEntity> call(
          GetSecurityIncidentsParams params) =>
      _repository.getIncidents(
          compoundId: params.compoundId, isOpen: params.isOpen);
}
