import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/residents_repository.dart';

class SaveVisitorRulesParams extends Equatable {
  const SaveVisitorRulesParams({
    required this.compoundId,
    required this.change,
    required this.expectedImpact,
  });

  final int compoundId;
  final Map<String, dynamic> change;
  final int expectedImpact;

  @override
  List<Object?> get props => [compoundId, change, expectedImpact];
}

/// save_visitor_rules.
class SaveVisitorRules extends UseCase<void, SaveVisitorRulesParams> {
  const SaveVisitorRules(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultVoid call(SaveVisitorRulesParams params) =>
      _repository.saveVisitorRules(
          compoundId: params.compoundId,
          change: params.change,
          expectedImpact: params.expectedImpact);
}
