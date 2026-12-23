import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/announcement_targets_entity.dart';
import '../repositories/announcements_repository.dart';

class GetAnnouncementTargetsUseCase
    extends UseCase<AnnouncementTargetsEntity, int> {
  const GetAnnouncementTargetsUseCase(this.announcementsRepository);

  final AnnouncementsRepository announcementsRepository;

  @override
  ResultFuture<AnnouncementTargetsEntity> call(int params) =>
      announcementsRepository.getTargets(params);
}
