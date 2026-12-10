import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_expected_pass_entity.dart';
import '../repositories/gate_repository.dart';

/// expected_arrivals in the next 3 hours.
class GetExpectedArrivals extends UseCase<List<GateExpectedPassEntity>, int> {
  const GetExpectedArrivals(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GateExpectedPassEntity>> call(int params) =>
      _repository.getExpectedArrivals(params);
}
