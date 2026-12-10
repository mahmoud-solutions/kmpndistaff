import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/security_repository.dart';

/// mark_handover_read.
class MarkHandoverRead extends UseCase<void, String> {
  const MarkHandoverRead(this._repository);

  final SecurityRepository _repository;

  @override
  ResultVoid call(String params) => _repository.markHandoverRead(params);
}
