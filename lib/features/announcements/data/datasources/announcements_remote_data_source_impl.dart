import 'dart:typed_data'; //

import 'package:uuid/uuid.dart';

import '../../../../core/network/rpc_client.dart';
import '../../../../core/network/storage_files.dart'; //
import '../../../../core/utils/json_search.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/announcement_audience_entity.dart'; //
import '../../domain/entities/announcement_backend_entities.dart';
import '../../domain/entities/announcement_detail_entity.dart'; //
import '../../domain/entities/announcement_targets_entity.dart'; //
import '../../helpers/announcements_helpers.dart'; //
import 'announcements_remote_data_source.dart';

/// Section W4-06 of the API guide (announcements).
class AnnouncementsRemoteDataSourceImpl
    implements AnnouncementsRemoteDataSource {
  AnnouncementsRemoteDataSourceImpl(this._rpc, this._storage); //

  final RpcClient _rpc;
  final StorageFiles _storage; //

  @override
  Future<AnnouncementsHomeEntity> getHome(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'announcements_home',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    final next = json.readMapOrNull('next_scheduled');
    final published = await getList( //
        compoundId: compoundId, filter: AnnouncementsFilter.published); //
    return AnnouncementsHomeEntity(
      scheduledCount: json.readIntOrNull('scheduled_count') ?? 0,
      readRate: json.readIntOrNull('read_rate') ?? 0,
      nextId: next?.readIntOrNull('id'),
      nextSubject: next?.findFirstString(
        const ['subject_a', 'subject', 'subject_e'],
        maxDepth: 0,
      ),
      nextSendAt: next?.readLocalDateTimeOrNull('send_at'),
      nextRecipients: next?.readIntOrNull('recipient_count'),
      publishedCount: json.readIntOrNull('published_count') ?? 0, //
      recentPublished: published.take(5).toList(), //
    );
  }

  @override
  Future<List<AnnouncementRowEntity>> getList({
    required int compoundId,
    required AnnouncementsFilter filter,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'announcements_list',
      {'p_compound_id': compoundId, 'p_filter': filter.code},
    );
    return [
      for (final row in rows)
        AnnouncementRowEntity(
          id: row.readIntOrNull('id') ?? 0,
          typeCode: row.readStringOrDefault('type_code', 'general'),
          subject: row.readStringOrNull('subject_a') ??
              row.readStringOrDefault('subject_e'),
          status: row.readStringOrNull('status'),
          sendAt: row.readLocalDateTimeOrNull('send_at'),
          publishedAt: row.readLocalDateTimeOrNull('published_at'),
          recipientCount: row.readIntOrNull('recipient_count') ?? 0,
          readRate: row.readIntOrNull('read_rate') ?? 0,
          readCount: row.readIntOrNull('read_count') ?? 0, //
        ),
    ];
  }

  static DataMap _audienceOf(String audienceKind, int? audienceId) => {
        'kind': audienceKind,
        if (audienceId != null &&
            (audienceKind == 'zone' || audienceKind == 'building'))
          'id': audienceId,
      };

  @override
  Future<int> countAudience({
    required int compoundId,
    required String audienceKind,
    int? audienceId,
  }) async {
    final count = await _rpc.callRpcFunction('audience_count', {
      'p_compound_id': compoundId,
      'p_audience': _audienceOf(audienceKind, audienceId),
    });
    return count is num ? count.toInt() : 0;
  }

  @override
  Future<void> publishNew({
    required int compoundId,
    required String typeCode,
    required String subject,
    required String body,
    required String audienceKind,
    int? audienceId,
    DateTime? sendAt,
  }) async {
    final row = await _rpc.callRpcFunctionReturningObject('save_announcement', {
      'p_client_id': const Uuid().v7(),
      'p_compound_id': compoundId,
      'p_type_code': typeCode,
      'p_subject_a': subject.trim(),
      'p_subject_e': subject.trim(),
      'p_body_a': body.trim(),
      'p_body_e': body.trim(),
      'p_audience': _audienceOf(audienceKind, audienceId),
    });
    final id = row?.readIntOrNull('id');
    if (id == null) {
      throw const FormatException('save_announcement: no id returned');
    }
    if (sendAt != null) {
      await _rpc.callRpcFunction('schedule_announcement', {
        'p_id': id,
        'p_send_at': sendAt.toUtc().toIso8601String(),
      });
    } else {
      await _rpc.callRpcFunction('publish_announcement', {'p_id': id});
    }
  }

  @override
  Future<void> publishNow(int id) =>
      _rpc.callRpcFunction('publish_announcement', {'p_id': id}); //

  @override
  Future<List<AnnouncementZoneEntity>> getZones(int compoundId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'mp_list_zones',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        AnnouncementZoneEntity(
          id: row.readIntOrNull('id') ?? 0,
          nameEn: row.readStringOrDefault('name_e'),
          nameAr: row.readStringOrDefault('name_a'),
          compoundId: row.readIntOrNull('compound') ?? compoundId,
        ),
    ];
  }

  @override //
  Future<AnnouncementTargetsEntity> getTargets(int compoundId) async { //
    final json = await _rpc.callRpcFunctionReturningObject( //
          'announcement_targets', //
          {'p_compound_id': compoundId}, //
        ) ?? //
        const <String, dynamic>{}; //
    return AnnouncementTargetsEntity( //
      allCount: json.readIntOrNull('all_count') ?? 0, //
      ownersCount: json.readIntOrNull('owners_count') ?? 0, //
      tenantsCount: json.readIntOrNull('tenants_count') ?? 0, //
      zones: [ //
        for (final zone in json.readListOfMaps('zones')) //
          AnnouncementZoneTargetEntity( //
            id: zone.readIntOrNull('id') ?? 0, //
            nameAr: zone.readStringOrDefault('name_a'), //
            nameEn: zone.readStringOrDefault('name_e'), //
            buildingCount: zone.readIntOrNull('building_count') ?? 0, //
            memberCount: zone.readIntOrNull('member_count') ?? 0, //
          ), //
      ], //
      buildings: [ //
        for (final building in json.readListOfMaps('buildings')) //
          AnnouncementBuildingTargetEntity( //
            id: building.readIntOrNull('id') ?? 0, //
            number: building.readStringOrDefault('number'), //
            zoneNameAr: building.readStringOrDefault('zone_name_a'), //
            zoneNameEn: building.readStringOrDefault('zone_name_e'), //
            memberCount: building.readIntOrNull('member_count') ?? 0, //
            units: [ //
              for (final unit in building.readListOfMaps('units')) //
                AnnouncementUnitTargetEntity( //
                  id: unit.readIntOrNull('id') ?? 0, //
                  name: unit.readStringOrDefault('name'), //
                  memberCount: unit.readIntOrNull('member_count') ?? 0, //
                ), //
            ], //
          ), //
      ], //
    ); //
  } //

  @override //
  Future<AnnouncementDetailEntity> getDetail(int id) async { //
    final json = await _rpc.callRpcFunctionReturningObject( //
          'announcement_detail', //
          {'p_id': id}, //
        ) ?? //
        const <String, dynamic>{}; //
    return AnnouncementDetailEntity( //
      id: json.readIntOrNull('id') ?? id, //
      typeCode: json.readStringOrDefault('type_code', 'general'), //
      status: json.readStringOrDefault('status', 'draft'), //
      subjectAr: json.readStringOrDefault('subject_a'), //
      subjectEn: json.readStringOrDefault('subject_e'), //
      bodyAr: json.readStringOrDefault('body_a'), //
      bodyEn: json.readStringOrDefault('body_e'), //
      audienceKind: json.readStringOrDefault('audience_kind', 'all'), //
      recipientCount: json.readIntOrNull('recipient_count') ?? 0, //
      readCount: json.readIntOrNull('read_count') ?? 0, //
      coverPath: json.readStringOrNull('cover_path'), //
      createdAt: json.readLocalDateTimeOrNull('created_at'), //
      sendAt: json.readLocalDateTimeOrNull('send_at'), //
      publishedAt: json.readLocalDateTimeOrNull('published_at'), //
      zoneNameAr: json.readStringOrNull('zone_name_a'), //
      zoneNameEn: json.readStringOrNull('zone_name_e'), //
      buildingNumber: json.readStringOrNull('building_number'), //
      unitNames: json.readListOfStrings('unit_names'), //
      readers: [ //
        for (final reader in json.readListOfMaps('readers')) //
          AnnouncementReaderEntity( //
            nameAr: reader.readStringOrDefault('name_a'), //
            nameEn: reader.readStringOrDefault('name_e'), //
            readAt: reader.readLocalDateTimeOrNull('read_at'), //
          ), //
      ], //
    ); //
  } //

  @override //
  Future<void> postAnnouncement({ //
    required int compoundId, //
    required String typeCode, //
    required String subject, //
    required String body, //
    required AnnouncementAudienceEntity audience, //
    DateTime? sendAt, //
    Uint8List? photoBytes, //
  }) async { //
    final coverPath = photoBytes == null //
        ? null //
        : await _storage.upload( //
            bucket: StorageFiles.announcements, //
            path: getAnnouncementCoverPath( //
                compoundId: compoundId, fileId: const Uuid().v4()), //
            bytes: photoBytes, //
            contentType: 'image/jpeg', //
          ); //
    final row = await _rpc.callRpcFunctionReturningObject('save_announcement', { //
      'p_client_id': const Uuid().v7(), //
      'p_compound_id': compoundId, //
      'p_type_code': typeCode, //
      'p_subject_a': subject.trim(), //
      'p_subject_e': subject.trim(), //
      'p_body_a': body.trim(), //
      'p_body_e': body.trim(), //
      'p_audience': getAnnouncementAudienceJson(audience), //
      if (coverPath != null) 'p_cover_path': coverPath, //
    }); //
    final id = row?.readIntOrNull('id'); //
    if (id == null) { //
      throw const FormatException('save_announcement: no id returned'); //
    } //
    if (sendAt != null) { //
      await _rpc.callRpcFunction('schedule_announcement', { //
        'p_id': id, //
        'p_send_at': sendAt.toUtc().toIso8601String(), //
      }); //
    } else { //
      await _rpc.callRpcFunction('publish_announcement', {'p_id': id}); //
    } //
  } //
}
