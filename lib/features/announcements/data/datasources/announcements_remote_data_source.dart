import 'dart:typed_data'; //

import '../../domain/entities/announcement_audience_entity.dart'; //
import '../../domain/entities/announcement_backend_entities.dart';
import '../../domain/entities/announcement_detail_entity.dart'; //
import '../../domain/entities/announcement_targets_entity.dart'; //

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

  Future<AnnouncementTargetsEntity> getTargets(int compoundId); //

  Future<AnnouncementDetailEntity> getDetail(int id); //

  Future<void> postAnnouncement({ //
    required int compoundId, //
    required String typeCode, //
    required String subject, //
    required String body, //
    required AnnouncementAudienceEntity audience, //
    DateTime? sendAt, //
    Uint8List? photoBytes, //
  }); //
}
