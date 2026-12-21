import 'dart:typed_data'; //
 //
import '../../../../core/result/result.dart';
import '../entities/desk_backend_entities.dart';
import '../entities/desk_lost_report_entity.dart'; //

abstract interface class DeskRepository {
  /// receive_parcel: staff, pickup or courier.
  ResultVoid receiveParcel(
      {required int unitId,
      int? residentProfileId,
      required String carrier,
      required String deliveryWay});

  /// desk_home: parcel counts.
  ResultFuture<DeskHomeSummaryEntity> getHome(int compoundId);

  /// parcels_list of one status, oldest first.
  ResultFuture<List<DeskParcelRowEntity>> getParcels(
      {required int compoundId, required DeskParcelStatus status});

  /// parcel_call_attempt: the resident was called.
  ResultVoid logCallAttempt(String parcelId);

  /// lost_items: found items still stored, with a matching report if any.
  ResultFuture<List<DeskFoundItemRowEntity>> getStoredItems(int compoundId);

  /// register_found_item.
  ResultVoid postFoundItem( //
      {required int compoundId,
      required String what,
      required String description,
      required String foundAtPlace,
      required String storagePlace, //
      Uint8List? photoBytes}); //

  ResultFuture<List<DeskLostReportEntity>> getLostReportsForItem( //
      String foundItemId); //

  ResultVoid putFoundItemHandedOver( //
      {required String foundItemId, required String lostReportId}); //

  /// deliver_parcel for pickup parcels to an active unit member.
  ResultVoid deliverParcel(
      {required String parcelId, required int toProfileId});

  /// household(p_unit_id) for picking the resident receiving a parcel or found item.
  ResultFuture<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId);
}
