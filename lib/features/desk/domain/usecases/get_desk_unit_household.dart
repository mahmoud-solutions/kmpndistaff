import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/desk_backend_entities.dart';
import '../repositories/desk_repository.dart';

/// household(p_unit_id) for picking the resident receiving a parcel or found item.
class GetDeskUnitHousehold
    extends UseCase<List<DeskHouseholdMemberEntity>, int> {
  const GetDeskUnitHousehold(this._repository);

  final DeskRepository _repository;

  @override
  ResultFuture<List<DeskHouseholdMemberEntity>> call(int params) =>
      _repository.getUnitHousehold(params);
}
