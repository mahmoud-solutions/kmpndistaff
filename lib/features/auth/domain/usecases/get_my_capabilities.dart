import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/staff_access_repository.dart';

/// [call] takes the compound id. Refreshed when the app comes back to the
/// foreground, since an admin's change applies at once.
class GetMyCapabilities extends UseCase<Set<String>, int> {
  const GetMyCapabilities(this._repository);

  final StaffAccessRepository _repository;

  @override
  ResultFuture<Set<String>> call(int params) =>
      _repository.getMyCapabilities(params);
}
