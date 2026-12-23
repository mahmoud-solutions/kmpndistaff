import 'dart:typed_data'; //

import '../../../../core/result/result.dart';
import '../../domain/entities/announcement_audience_entity.dart'; //
import '../../domain/entities/announcement_backend_entities.dart';
import '../../domain/entities/announcement_detail_entity.dart'; //
import '../../domain/entities/announcement_targets_entity.dart'; //
import '../../domain/repositories/announcements_repository.dart';
import '../datasources/announcements_remote_data_source.dart';

class AnnouncementsRepositoryImpl implements AnnouncementsRepository {
  AnnouncementsRepositoryImpl(this._remote);

  final AnnouncementsRemoteDataSource _remote;

  @override
  ResultFuture<AnnouncementsHomeEntity> getHome(int compoundId) =>
      runAndCatchFailure(() => _remote.getHome(compoundId));

  @override
  ResultFuture<List<AnnouncementRowEntity>> getList(
          {required int compoundId, required AnnouncementsFilter filter}) =>
      runAndCatchFailure(
          () => _remote.getList(compoundId: compoundId, filter: filter));

  @override
  ResultFuture<int> countAudience(
          {required int compoundId,
          required String audienceKind,
          int? audienceId}) =>
      runAndCatchFailure(() => _remote.countAudience(
          compoundId: compoundId,
          audienceKind: audienceKind,
          audienceId: audienceId));

  @override
  ResultVoid publishNew(
          {required int compoundId,
          required String typeCode,
          required String subject,
          required String body,
          required String audienceKind,
          int? audienceId,
          DateTime? sendAt}) =>
      runAndCatchFailure(() => _remote.publishNew(
          compoundId: compoundId,
          typeCode: typeCode,
          subject: subject,
          body: body,
          audienceKind: audienceKind,
          audienceId: audienceId,
          sendAt: sendAt));

  @override
  ResultVoid publishNow(int id) =>
      runAndCatchFailure(() => _remote.publishNow(id));

  @override
  ResultFuture<List<AnnouncementZoneEntity>> getZones(int compoundId) =>
      runAndCatchFailure(() => _remote.getZones(compoundId));

  @override //
  ResultFuture<AnnouncementTargetsEntity> getTargets(int compoundId) => //
      runAndCatchFailure(() => _remote.getTargets(compoundId)); //

  @override //
  ResultFuture<AnnouncementDetailEntity> getDetail(int id) => //
      runAndCatchFailure(() => _remote.getDetail(id)); //

  @override //
  ResultVoid postAnnouncement({ //
    required int compoundId, //
    required String typeCode, //
    required String subject, //
    required String body, //
    required AnnouncementAudienceEntity audience, //
    DateTime? sendAt, //
    Uint8List? photoBytes, //
  }) => //
      runAndCatchFailure(() => _remote.postAnnouncement( //
            compoundId: compoundId, //
            typeCode: typeCode, //
            subject: subject, //
            body: body, //
            audience: audience, //
            sendAt: sendAt, //
            photoBytes: photoBytes, //
          )); //
}
