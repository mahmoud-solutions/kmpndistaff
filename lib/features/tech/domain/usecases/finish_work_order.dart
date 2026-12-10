import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

class FinishWorkOrderParams extends Equatable {
  const FinishWorkOrderParams({
    required this.id,
    required this.solved,
    required this.note,
    required this.version,
  });

  final String id;
  final bool solved;
  final String note;
  final int version;

  @override
  List<Object?> get props => [id, solved, note, version];
}

/// wo_finish: solved or not (a note is required when not).
class FinishWorkOrder extends UseCase<void, FinishWorkOrderParams> {
  const FinishWorkOrder(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(FinishWorkOrderParams params) => _repository.finish(
      id: params.id,
      solved: params.solved,
      note: params.note,
      version: params.version);
}
