import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/gate_inside_counts_entity.dart';
import '../repositories/gate_repository.dart';

/// inside_now_counts.
class GetInsideNowCounts extends UseCase<GateInsideCountsEntity, int> {
  const GetInsideNowCounts(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateInsideCountsEntity> call(int params) =>
      _repository.getInsideNowCounts(params);
}
