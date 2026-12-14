import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

class MarkWorkOrderResidentAbsentParams extends Equatable {
  const MarkWorkOrderResidentAbsentParams({
    required this.id,
    required this.compoundId,
    required this.reason,
    required this.version,
    this.doorPhoto,
  });

  final String id;
  final int compoundId;
  final String reason;
  final int version;
  final Uint8List? doorPhoto;

  @override
  List<Object?> get props => [id, compoundId, reason, version, doorPhoto];
}

/// wo_resident_absent: nobody_there, asked_to_postpone or door_locked.
class MarkWorkOrderResidentAbsent
    extends UseCase<void, MarkWorkOrderResidentAbsentParams> {
  const MarkWorkOrderResidentAbsent(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(MarkWorkOrderResidentAbsentParams params) =>
      _repository.residentAbsent(
          id: params.id,
          compoundId: params.compoundId,
          reason: params.reason,
          version: params.version,
          doorPhoto: params.doorPhoto);
}
