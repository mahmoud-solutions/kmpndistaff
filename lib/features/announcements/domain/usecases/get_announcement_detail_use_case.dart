import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/announcement_detail_entity.dart';
import '../repositories/announcements_repository.dart';

class GetAnnouncementDetailUseCase
    extends UseCase<AnnouncementDetailEntity, int> {
  const GetAnnouncementDetailUseCase(this.announcementsRepository);

  final AnnouncementsRepository announcementsRepository;

  @override
  ResultFuture<AnnouncementDetailEntity> call(int params) =>
      announcementsRepository.getDetail(params);
}
