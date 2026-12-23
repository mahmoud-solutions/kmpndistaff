import 'dart:typed_data'; //

import '../../../../core/result/result.dart';
import '../entities/announcement_audience_entity.dart'; //
import '../entities/announcement_backend_entities.dart';
import '../entities/announcement_detail_entity.dart'; //
import '../entities/announcement_targets_entity.dart'; //

abstract interface class AnnouncementsRepository {
  /// announcements_home figures.
  ResultFuture<AnnouncementsHomeEntity> getHome(int compoundId);

  /// announcements_list: published, scheduled or drafts.
  ResultFuture<List<AnnouncementRowEntity>> getList(
      {required int compoundId, required AnnouncementsFilter filter});

  /// audience_count for all, zone, building, owners or tenants.
  ResultFuture<int> countAudience(
      {required int compoundId, required String audienceKind, int? audienceId});

  /// save_announcement as a draft, then publish_announcement or schedule_announcement.
  ResultVoid publishNew(
      {required int compoundId,
      required String typeCode,
      required String subject,
      required String body,
      required String audienceKind,
      int? audienceId,
      DateTime? sendAt});

  /// publish_now for a draft or scheduled announcement.
  ResultVoid publishNow(int id);

  /// mp_list_zones: zones of the compound.
  ResultFuture<List<AnnouncementZoneEntity>> getZones(int compoundId);

  ResultFuture<AnnouncementTargetsEntity> getTargets(int compoundId); //

  ResultFuture<AnnouncementDetailEntity> getDetail(int id); //

  ResultVoid postAnnouncement({ //
    required int compoundId, //
    required String typeCode, //
    required String subject, //
    required String body, //
    required AnnouncementAudienceEntity audience, //
    DateTime? sendAt, //
    Uint8List? photoBytes, //
  }); //
}
