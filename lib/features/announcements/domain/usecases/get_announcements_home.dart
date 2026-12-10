import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/announcement_backend_entities.dart';
import '../repositories/announcements_repository.dart';

/// announcements_home figures.
class GetAnnouncementsHome extends UseCase<AnnouncementsHomeEntity, int> {
  const GetAnnouncementsHome(this._repository);

  final AnnouncementsRepository _repository;

  @override
  ResultFuture<AnnouncementsHomeEntity> call(int params) =>
      _repository.getHome(params);
}
