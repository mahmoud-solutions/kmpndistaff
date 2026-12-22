import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/resident_document_entity.dart';
import '../repositories/residents_repository.dart';

class GetResidentDocumentsUseCase
    extends UseCase<List<ResidentDocumentEntity>, int> {
  const GetResidentDocumentsUseCase(this.residentsRepository);

  final ResidentsRepository residentsRepository;

  @override
  ResultFuture<List<ResidentDocumentEntity>> call(int profileId) =>
      residentsRepository.getResidentDocuments(profileId);
}
