import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/security_backend_entities.dart';
import '../repositories/security_repository.dart';

/// handovers: handover notes, newest first.
class GetHandovers extends UseCase<List<SecurityHandoverRowEntity>, int> {
  const GetHandovers(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<List<SecurityHandoverRowEntity>> call(int params) =>
      _repository.getHandovers(params);
}
