import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/residents_backend_entities.dart';
import '../repositories/residents_repository.dart';

class PreviewVisitorRulesImpactParams extends Equatable {
  const PreviewVisitorRulesImpactParams({
    required this.compoundId,
    required this.change,
  });

  final int compoundId;
  final Map<String, dynamic> change;

  @override
  List<Object?> get props => [compoundId, change];
}

/// visitor_rules_impact.
class PreviewVisitorRulesImpact
    extends UseCase<VisitorRulesImpactEntity, PreviewVisitorRulesImpactParams> {
  const PreviewVisitorRulesImpact(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<VisitorRulesImpactEntity> call(
          PreviewVisitorRulesImpactParams params) =>
      _repository.previewVisitorRulesImpact(
          compoundId: params.compoundId, change: params.change);
}
