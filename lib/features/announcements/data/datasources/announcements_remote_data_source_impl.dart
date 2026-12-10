import 'package:uuid/uuid.dart';

import '../../../../core/network/rpc_client.dart';
import '../../../../core/utils/json_search.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/announcement_backend_entities.dart';
import 'announcements_remote_data_source.dart';

/// Section W4-06 of the API guide (announcements).
class AnnouncementsRemoteDataSourceImpl
    implements AnnouncementsRemoteDataSource {
  AnnouncementsRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  @override
  Future<AnnouncementsHomeEntity> getHome(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'announcements_home',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    final next = json.readMapOrNull('next_scheduled');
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
      _rpc.callRpcFunction('publish_now', {'p_id': id});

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
}
