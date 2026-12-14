import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../../../../core/network/rpc_client.dart';
import '../../../../core/network/storage_files.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/tech_cleaning_item_entity.dart';
import '../../domain/entities/tech_work_order_entity.dart';
import 'tech_remote_data_source.dart';

/// Section W4-01 of the API guide (the technician's work orders).
class TechRemoteDataSourceImpl implements TechRemoteDataSource {
  TechRemoteDataSourceImpl(this._rpc, this._storage);

  final RpcClient _rpc;
  final StorageFiles _storage;

  Future<String?> _uploadPhoto({
    required int compoundId,
    required String workOrderId,
    required String name,
    required Uint8List? bytes,
  }) async {
    if (bytes == null) return null;
    return _storage.upload(
      bucket: StorageFiles.maintenance,
      path: '$compoundId/maintenance/$workOrderId/$name-${const Uuid().v4()}.jpg',
      bytes: bytes,
      contentType: 'image/jpeg',
    );
  }

  static TechWorkOrderEntity _orderOf(DataMap json) => TechWorkOrderEntity(
        id: json.readStringOrDefault('id'),
        status: WorkOrderStatus.fromCode(json.readStringOrNull('status')),
        version: json.readIntOrNull('version') ?? 0,
        kind: json.readStringOrNull('kind'),
        trade: json.readStringOrNull('trade'),
        unitName: json.readStringOrNull('unit_name'),
        place: json.readStringOrNull('place'),
        title: json.readStringOrNull('title'),
        description: json.readStringOrNull('description'),
        isUrgent: json.readBoolOrDefault('urgent'),
        preferredWindow: json.readStringOrNull('preferred_window'),
        dueAt: json.readLocalDateTimeOrNull('due_at'),
        isCurrent: json.readBoolOrDefault('is_current'),
        reference:
            json.readStringOrNull('reference') ?? json.readStringOrNull('code'),
      );

  static String? _date(DateTime? date) {
    if (date == null) return null;
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Future<List<TechWorkOrderEntity>> getMyTasks(DateTime? date) async {
    final rows = await _rpc
        .callRpcFunctionReturningList('my_tasks', {'p_date': _date(date)});
    return rows.map(_orderOf).toList(growable: false);
  }

  @override
  Future<TechWorkOrderEntity> getTask(String id) async {
    final rowsFuture = _rpc.callRpcFunctionReturningList('my_tasks');
    final detailFuture =
        _rpc.callRpcFunctionReturningObject('task_detail', {'p_id': id});
    final rows = await rowsFuture;
    final detail = await detailFuture ?? const <String, dynamic>{};
    final row = rows.where((row) => row.readStringOrNull('id') == id);
    final base =
        row.isNotEmpty ? _orderOf(row.first) : _orderOf({...detail, 'id': id});
    final allowsEntry = detail['allow_entry_when_away'];
    return base.withDetail(
      residentName: detail.readStringOrNull('resident_first_name'),
      residentPhone: detail.readStringOrNull('resident_phone'),
      allowsEntryWhenAway: allowsEntry is bool ? allowsEntry : null,
      description: detail.readStringOrNull('description'),
      place: detail.readStringOrNull('place'),
      photoPaths: detail.readListOfStrings('photo_paths'),
      parcelId: detail.readMapOrNull('parcel')?.readStringOrNull('parcel_id'),
      parcelStatus: detail.readMapOrNull('parcel')?.readStringOrNull('status'),
      cleaningItems: [
        for (final (i, item) in detail.readListOfMaps('cleaning_items').indexed)
          TechCleaningItemEntity(
            number: i + 1,
            index: item.readIntOrNull('item_index') ?? i,
            title: item.readStringOrNull('item_a') ??
                item.readStringOrDefault('item_e'),
            line: '',
            isDone: item.readStringOrNull('state') == 'done',
            isPostponed: item.readStringOrNull('state') == 'postponed',
          ),
      ],
    );
  }

  @override
  Future<void> setOnTheWay({required String id, required int version}) =>
      _rpc.callRpcFunction('wo_on_the_way', {
        'p_id': id,
        'p_expected_version': version,
      });

  @override
  Future<void> startWork({
    required String id,
    required int compoundId,
    required String entryMethod,
    required int version,
    Uint8List? beforePhoto,
  }) async {
    final photoPath = await _uploadPhoto(
      compoundId: compoundId,
      workOrderId: id,
      name: 'before',
      bytes: beforePhoto,
    );
    await _rpc.callRpcFunctionKeepingNulls('wo_start', {
      'p_id': id,
      'p_entry_method': entryMethod,
      'p_before_photo_path': photoPath,
      'p_expected_version': version,
    });
  }

  @override
  Future<void> waitForPart({
    required String id,
    required String partName,
    required String broughtBy,
    required int version,
  }) =>
      _rpc.callRpcFunction('wo_wait_for_part', {
        'p_id': id,
        'p_part_name': partName.trim(),
        'p_brought_by': broughtBy,
        'p_expected_version': version,
      });

  @override
  Future<void> partArrived({required String id, required int version}) =>
      _rpc.callRpcFunction('wo_part_arrived', {
        'p_id': id,
        'p_expected_version': version,
      });

  @override
  Future<void> finish({
    required String id,
    required bool solved,
    required String note,
    required int version,
  }) =>
      _rpc.callRpcFunction('wo_finish', {
        'p_id': id,
        'p_solved': solved,
        'p_note': note.trim(),
        'p_expected_version': version,
      });

  @override
  Future<void> residentAbsent({
    required String id,
    required int compoundId,
    required String reason,
    required int version,
    Uint8List? doorPhoto,
  }) async {
    final photoPath = await _uploadPhoto(
      compoundId: compoundId,
      workOrderId: id,
      name: 'door',
      bytes: doorPhoto,
    );
    await _rpc.callRpcFunctionKeepingNulls('wo_resident_absent', {
      'p_id': id,
      'p_reason': reason,
      'p_door_photo_path': photoPath,
      'p_expected_version': version,
    });
  }

  @override
  Future<void> reportFault({
    required int compoundId,
    required String trade,
    required String place,
    required String description,
    required bool urgent,
    Uint8List? photo,
    double? latitude,
    double? longitude,
  }) async {
    final id = const Uuid().v7();
    final photoPath = await _uploadPhoto(
      compoundId: compoundId,
      workOrderId: id,
      name: 'fault',
      bytes: photo,
    );
    await _rpc.callRpcFunction('report_fault', {
      'p_id': id,
      'p_compound_id': compoundId,
      'p_trade': trade,
      'p_place': place.trim(),
      'p_description': description.trim(),
      'p_urgent': urgent,
      if (photoPath != null) 'p_photo_path': photoPath,
      if (latitude != null && longitude != null) ...{
        'p_latitude': latitude,
        'p_longitude': longitude,
      },
    });
  }

  @override
  Future<void> setCleaningItem({
    required String workOrderId,
    required int itemIndex,
    required String state,
  }) =>
      _rpc.callRpcFunction('set_cleaning_item', {
        'p_work_order_id': workOrderId,
        'p_item_index': itemIndex,
        'p_state': state,
      });

  @override
  Future<void> finishCleaningRound({
    required String id,
    required int version,
  }) =>
      _rpc.callRpcFunction('finish_cleaning_round', {
        'p_id': id,
        'p_expected_version': version,
      });

  @override
  Future<void> parcelPickedUp(String parcelId) =>
      _rpc.callRpcFunction('parcel_picked_up', {'p_parcel_id': parcelId});
}
