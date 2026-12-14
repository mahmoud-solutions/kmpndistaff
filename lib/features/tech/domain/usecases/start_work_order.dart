import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

class StartWorkOrderParams extends Equatable {
  const StartWorkOrderParams({
    required this.id,
    required this.compoundId,
    required this.entryMethod,
    required this.version,
    this.beforePhoto,
  });

  final String id;
  final int compoundId;
  final String entryMethod;
  final int version;
  final Uint8List? beforePhoto;

  @override
  List<Object?> get props => [id, compoundId, entryMethod, version, beforePhoto];
}

/// wo_start with resident_opened or key_from_security.
class StartWorkOrder extends UseCase<void, StartWorkOrderParams> {
  const StartWorkOrder(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(StartWorkOrderParams params) => _repository.startWork(
      id: params.id,
      compoundId: params.compoundId,
      entryMethod: params.entryMethod,
      version: params.version,
      beforePhoto: params.beforePhoto);
}
