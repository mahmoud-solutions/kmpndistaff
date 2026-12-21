import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/desk_repository.dart';

class PutFoundItemHandedOverParams {
  const PutFoundItemHandedOverParams({
    required this.foundItemId,
    required this.lostReportId,
  });

  final String foundItemId;
  final String lostReportId;
}

class PutFoundItemHandedOverUseCase
    extends UseCase<void, PutFoundItemHandedOverParams> {
  const PutFoundItemHandedOverUseCase(this.deskRepository);

  final DeskRepository deskRepository;

  @override
  ResultVoid call(PutFoundItemHandedOverParams params) =>
      deskRepository.putFoundItemHandedOver(
        foundItemId: params.foundItemId,
        lostReportId: params.lostReportId,
      );
}
