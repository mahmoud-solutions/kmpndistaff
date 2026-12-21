import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/desk_lost_report_entity.dart';
import '../repositories/desk_repository.dart';

class GetLostReportsForItemUseCase
    extends UseCase<List<DeskLostReportEntity>, String> {
  const GetLostReportsForItemUseCase(this.deskRepository);

  final DeskRepository deskRepository;

  @override
  ResultFuture<List<DeskLostReportEntity>> call(String foundItemId) =>
      deskRepository.getLostReportsForItem(foundItemId);
}
