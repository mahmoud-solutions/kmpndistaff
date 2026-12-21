import 'dart:typed_data'; //
 //
import 'package:uuid/uuid.dart';

import '../../../../core/network/rpc_client.dart';
import '../../../../core/network/storage_files.dart'; //
import '../../../../core/utils/json_x.dart';
import '../../../../core/utils/pg_interval.dart';
import '../../domain/entities/desk_backend_entities.dart';
import '../../domain/entities/desk_lost_report_entity.dart'; //
import '../../helpers/desk_found_item_helpers.dart'; //
import 'desk_remote_data_source.dart';

/// Section W4-05 of the API guide (the front desk).
class DeskRemoteDataSourceImpl implements DeskRemoteDataSource {
  DeskRemoteDataSourceImpl(this._rpc, this._storage); //

  final RpcClient _rpc;
  final StorageFiles _storage; //

  static String _newId() => const Uuid().v7();

  @override
  Future<void> receiveParcel({
    required int unitId,
    int? residentProfileId,
    required String carrier,
    required String deliveryWay,
  }) =>
      _rpc.callRpcFunctionKeepingNulls('receive_parcel', {
        'p_id': _newId(),
        'p_unit_id': unitId,
        'p_resident_profile_id': residentProfileId,
        'p_carrier': carrier,
        'p_delivery_way': deliveryWay,
      });

  /// desk_home: {waiting, on_the_way, delivered, longest_waiting}.
  @override
  Future<DeskHomeSummaryEntity> getHome(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'desk_home',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    return DeskHomeSummaryEntity(
      waitingCount: json.readIntOrNull('waiting') ?? 0,
      onTheWayCount: json.readIntOrNull('on_the_way') ?? 0,
      deliveredCount: json.readIntOrNull('delivered') ?? 0,
      longestWaitingParcelId: json.readStringOrNull('longest_waiting'),
    );
  }

  @override
  Future<List<DeskParcelRowEntity>> getParcels({
    required int compoundId,
    required DeskParcelStatus status,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('parcels_list', {
      'p_compound_id': compoundId,
      'p_filter': status.code,
    });
    return [
      for (final row in rows)
        DeskParcelRowEntity(
          id: row.readStringOrDefault('id'),
          unitId: row.readIntOrNull('unit_id') ?? 0,
          carrier: row.readStringOrDefault('carrier', 'other'),
          deliveryWay: row.readStringOrDefault('delivery_way', 'pickup'),
          waitingFor: parsePgInterval(row['waiting_time']),
          callAttempts: row.readIntOrNull('call_attempts') ?? 0,
          unitName: row.readStringOrNull('unit_name'),
          residentName: row.readStringOrNull('resident_name'),
          residentPhone: row.readStringOrNull('resident_phone'),
          deliveredToName: row.readStringOrNull('delivered_to_name'),
          status: row.readStringOrDefault('status', 'waiting'),
        ),
    ];
  }

  @override
  Future<void> logCallAttempt(String parcelId) =>
      _rpc.callRpcFunction('parcel_call_attempt', {'p_parcel_id': parcelId});

  @override
  Future<List<DeskFoundItemRowEntity>> getStoredItems(int compoundId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'lost_items',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        DeskFoundItemRowEntity(
          id: row.readStringOrDefault('found_item_id'),
          what: row.readStringOrDefault('what'),
          description: row.readStringOrNull('description'),
          storagePlace: row.readStringOrNull('storage_place'),
          lostReportId: row.readStringOrNull('lost_report_id'),
          reportDescription: row.readStringOrNull('report_description'),
          reportUnitId: row.readIntOrNull('unit_id'),
          foundAtPlace: row.readStringOrNull('found_at_place'),
          foundAt: row.readLocalDateTimeOrNull('found_at'),
          reportUnitName: row.readStringOrNull('unit_name'),
          reporterName: row.readStringOrNull('reporter_name'),
          reporterPhone: row.readStringOrNull('reporter_phone'),
          photoPath: row.readStringOrNull('photo_path'), //
        ),
    ];
  }

  @override
  Future<void> postFoundItem({ //
    required int compoundId,
    required String what,
    required String description,
    required String foundAtPlace,
    required String storagePlace,
    Uint8List? photoBytes, //
  }) async { //
    final foundItemId = _newId(); //
    final photoPath = photoBytes == null //
        ? null //
        : await _storage.upload( //
            bucket: StorageFiles.foundItems, //
            path: getFoundItemPhotoPath( //
                compoundId: compoundId, //
                foundItemId: foundItemId, //
                fileId: const Uuid().v4()), //
            bytes: photoBytes, //
            contentType: 'image/jpeg', //
          ); //
    await _rpc.callRpcFunctionKeepingNulls('register_found_item', { //
      'p_id': foundItemId, //
      'p_compound_id': compoundId, //
      'p_what': what.trim(), //
      'p_description': description.trim(), //
      'p_found_at_place': foundAtPlace.trim(), //
      'p_storage_place': storagePlace.trim(), //
      'p_photo_path': photoPath, //
    }); //
  } //

  @override
  Future<List<DeskLostReportEntity>> getLostReportsForItem( //
      String foundItemId) async { //
    final rows = await _rpc.callRpcFunctionReturningList( //
      'lost_reports_for_item', //
      {'p_found_item_id': foundItemId}, //
    ); //
    return [ //
      for (final row in rows) //
        DeskLostReportEntity( //
          id: row.readStringOrDefault('lost_report_id'), //
          what: row.readStringOrDefault('what'), //
          isLikelyMatch: row['is_likely_match'] == true, //
          description: row.readStringOrNull('description'), //
          lostOn: row.readLocalDateTimeOrNull('lost_on'), //
          lostAround: row.readStringOrNull('lost_around'), //
          reporterProfileId: row.readIntOrNull('reporter_profile_id'), //
          reporterName: row.readStringOrNull('reporter_name'), //
          reporterPhone: row.readStringOrNull('reporter_phone'), //
          unitName: row.readStringOrNull('unit_name'), //
        ), //
    ]; //
  } //

  @override
  Future<void> putFoundItemHandedOver( //
          {required String foundItemId, required String lostReportId}) => //
      _rpc.callRpcFunction('hand_over_found_item', { //
        'p_found_item_id': foundItemId, //
        'p_lost_report_id': lostReportId, //
      }); //

  @override
  Future<void> deliverParcel({
    required String parcelId,
    required int toProfileId,
  }) =>
      _rpc.callRpcFunction('deliver_parcel', {
        'p_parcel_id': parcelId,
        'p_to_profile_id': toProfileId,
      });

  @override
  Future<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'household',
      {'p_unit_id': unitId},
    );
    return [
      for (final row in rows)
        DeskHouseholdMemberEntity(
          profileId: row.readIntOrNull('profile_id') ?? 0,
          name: row.readStringOrDefault('name'),
          role: row.readStringOrNull('role'),
          status: row.readStringOrNull('status'),
        ),
    ];
  }
}
