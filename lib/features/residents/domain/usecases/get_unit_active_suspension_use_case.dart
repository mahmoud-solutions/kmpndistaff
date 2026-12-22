import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/unit_suspension_entity.dart';
import '../repositories/residents_repository.dart';

class GetUnitActiveSuspensionUseCase
    extends UseCase<UnitSuspensionEntity?, int> {
  const GetUnitActiveSuspensionUseCase(this.residentsRepository);

  final ResidentsRepository residentsRepository;

  @override
  ResultFuture<UnitSuspensionEntity?> call(int unitId) =>
      residentsRepository.getUnitActiveSuspension(unitId);
}
