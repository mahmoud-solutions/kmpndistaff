import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/residents_backend_entities.dart';
import '../repositories/residents_repository.dart';

/// residents_inbox.
class GetResidentsInbox extends UseCase<List<ResidentsInboxRowEntity>, int> {
  const GetResidentsInbox(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<ResidentsInboxRowEntity>> call(int params) =>
      _repository.getInbox(params);
}
