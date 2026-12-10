import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_courier_entities.dart';
import '../repositories/gate_repository.dart';

class GetExpectedCouriers
    extends UseCase<List<GateExpectedCourierEntity>, int> {
  const GetExpectedCouriers(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GateExpectedCourierEntity>> call(int params) =>
      _repository.getExpectedCouriers(params);
}
