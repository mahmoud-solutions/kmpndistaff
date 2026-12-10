import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/residents_backend_entities.dart';
import '../repositories/residents_repository.dart';

/// complaint_messages in order.
class GetComplaintMessages
    extends UseCase<List<ComplaintMessageEntity>, String> {
  const GetComplaintMessages(this._repository);

  final ResidentsRepository _repository;

  @override
  ResultFuture<List<ComplaintMessageEntity>> call(String params) =>
      _repository.getComplaintMessages(params);
}
