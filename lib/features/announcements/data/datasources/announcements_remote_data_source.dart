import '../../domain/entities/announcement_backend_entities.dart';

/// Calls of the Announcements feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class AnnouncementsRemoteDataSource {
  Future<AnnouncementsHomeEntity> getHome(int compoundId);

  Future<List<AnnouncementRowEntity>> getList(
      {required int compoundId, required AnnouncementsFilter filter});

  Future<int> countAudience(
      {required int compoundId, required String audienceKind, int? audienceId});

  Future<void> publishNew(
      {required int compoundId,
      required String typeCode,
      required String subject,
      required String body,
      required String audienceKind,
      int? audienceId,
      DateTime? sendAt});

  Future<void> publishNow(int id);

  Future<List<AnnouncementZoneEntity>> getZones(int compoundId);
}
