import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/announcement_backend_entities.dart';
import '../repositories/announcements_repository.dart';

/// mp_list_zones: zones of the compound.
class GetAnnouncementZones extends UseCase<List<AnnouncementZoneEntity>, int> {
  const GetAnnouncementZones(this._repository);

  final AnnouncementsRepository _repository;

  @override
  ResultFuture<List<AnnouncementZoneEntity>> call(int params) =>
      _repository.getZones(params);
}
