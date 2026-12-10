import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/tech_repository.dart';

/// parcel_picked_up by the delivery technician.
class MarkParcelPickedUp extends UseCase<void, String> {
  const MarkParcelPickedUp(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(String params) => _repository.parcelPickedUp(params);
}
