import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

class MarkWorkOrderResidentAbsentParams extends Equatable {
  const MarkWorkOrderResidentAbsentParams({
    required this.id,
    required this.reason,
    required this.version,
  });

  final String id;
  final String reason;
  final int version;

  @override
  List<Object?> get props => [id, reason, version];
}

/// wo_resident_absent: nobody_there, asked_to_postpone or door_locked.
class MarkWorkOrderResidentAbsent
    extends UseCase<void, MarkWorkOrderResidentAbsentParams> {
  const MarkWorkOrderResidentAbsent(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(MarkWorkOrderResidentAbsentParams params) =>
      _repository.residentAbsent(
          id: params.id, reason: params.reason, version: params.version);
}
