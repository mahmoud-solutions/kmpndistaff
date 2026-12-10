import '../../../../core/result/result.dart';
import '../entities/desk_backend_entities.dart';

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
  ResultVoid registerFoundItem(
      {required int compoundId,
      required String what,
      required String description,
      required String foundAtPlace,
      required String storagePlace});

  /// verify_identity_hint: check last 4 digits of national ID and birth year.
  ResultFuture<bool> verifyIdentityHint(
      {required int profileId, required String last4, required int birthYear});

  /// hand_over_found_item after verifying identity.
  ResultVoid handOverFoundItem(
      {required String foundItemId,
      required int toProfileId,
      required String last4,
      required int birthYear});

  /// deliver_parcel for pickup parcels to an active unit member.
  ResultVoid deliverParcel(
      {required String parcelId, required int toProfileId});

  /// household(p_unit_id) for picking the resident receiving a parcel or found item.
  ResultFuture<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId);
}
