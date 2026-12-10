import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/planner_backend_entities.dart';
import '../repositories/planner_repository.dart';

/// technicians_on_shift with the names of planner_staff.
class GetTechniciansOnShift
    extends UseCase<List<PlannerTechnicianRowEntity>, int> {
  const GetTechniciansOnShift(this._repository);

  final PlannerRepository _repository;

  @override
  ResultFuture<List<PlannerTechnicianRowEntity>> call(int params) =>
      _repository.getTechnicians(params);
}
