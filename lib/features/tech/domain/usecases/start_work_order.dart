import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

class StartWorkOrderParams extends Equatable {
  const StartWorkOrderParams({
    required this.id,
    required this.entryMethod,
    required this.version,
  });

  final String id;
  final String entryMethod;
  final int version;

  @override
  List<Object?> get props => [id, entryMethod, version];
}

/// wo_start with resident_opened or key_from_security.
class StartWorkOrder extends UseCase<void, StartWorkOrderParams> {
  const StartWorkOrder(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(StartWorkOrderParams params) => _repository.startWork(
      id: params.id, entryMethod: params.entryMethod, version: params.version);
}
