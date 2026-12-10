import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/gate_repository.dart';

/// recent_walkin_visitors of a unit, for quick chips.
class GetRecentWalkinVisitors extends UseCase<List<String>, int> {
  const GetRecentWalkinVisitors(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<String>> call(int params) =>
      _repository.getRecentWalkinVisitors(params);
}
