import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/residents_backend_entities.dart';
import '../repositories/residents_repository.dart';

/// visitor_rules_summary: the rule of each pass kind.
class GetVisitorRules extends UseCase<List<VisitorRuleEntity>, int> {
  const GetVisitorRules(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<VisitorRuleEntity>> call(int params) =>
      _repository.getVisitorRules(params);
}
