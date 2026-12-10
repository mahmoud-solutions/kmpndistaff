import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_inside_entry_entity.dart';
import '../repositories/gate_repository.dart';

/// inside_now.
class GetInsideNow extends UseCase<List<GateInsideEntryEntity>, int> {
  const GetInsideNow(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GateInsideEntryEntity>> call(int params) =>
      _repository.getInsideNow(params);
}
