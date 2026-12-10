import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/emergency_repository.dart';

class DeclareEmergencyParams extends Equatable {
  const DeclareEmergencyParams({
    required this.compoundId,
    required this.kind,
    required this.place,
    required this.message,
    required this.pausePasses,
  });

  final int compoundId;
  final String kind;
  final String place;
  final String message;
  final bool pausePasses;

  @override
  List<Object?> get props => [compoundId, kind, place, message, pausePasses];
}

/// declare_emergency: returns the emergency id.
class DeclareEmergency extends UseCase<String, DeclareEmergencyParams> {
  const DeclareEmergency(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultFuture<String> call(DeclareEmergencyParams params) =>
      _repository.declareEmergency(
          compoundId: params.compoundId,
          kind: params.kind,
          place: params.place,
          message: params.message,
          pausePasses: params.pausePasses);
}
