import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

class MarkWorkOrderPartArrivedParams extends Equatable {
  const MarkWorkOrderPartArrivedParams({
    required this.id,
    required this.version,
  });

  final String id;
  final int version;

  @override
  List<Object?> get props => [id, version];
}

/// wo_part_arrived.
class MarkWorkOrderPartArrived
    extends UseCase<void, MarkWorkOrderPartArrivedParams> {
  const MarkWorkOrderPartArrived(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(MarkWorkOrderPartArrivedParams params) =>
      _repository.partArrived(id: params.id, version: params.version);
}
