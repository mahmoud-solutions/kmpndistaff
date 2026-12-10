import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

class FinishCleaningRoundParams extends Equatable {
  const FinishCleaningRoundParams({
    required this.id,
    required this.version,
  });

  final String id;
  final int version;

  @override
  List<Object?> get props => [id, version];
}

/// finish_cleaning_round.
class FinishCleaningRound extends UseCase<void, FinishCleaningRoundParams> {
  const FinishCleaningRound(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(FinishCleaningRoundParams params) =>
      _repository.finishCleaningRound(id: params.id, version: params.version);
}
