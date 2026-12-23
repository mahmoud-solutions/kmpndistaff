import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/announcements_repository.dart';

class PutAnnouncementPublishedUseCase extends UseCase<void, int> {
  const PutAnnouncementPublishedUseCase(this.announcementsRepository);

  final AnnouncementsRepository announcementsRepository;

  @override
  ResultVoid call(int params) => announcementsRepository.publishNow(params);
}
