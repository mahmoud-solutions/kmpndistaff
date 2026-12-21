import 'dart:typed_data'; //
 //
import '../../domain/entities/desk_backend_entities.dart';
import '../../domain/entities/desk_lost_report_entity.dart'; //

/// Calls of the Desk feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class DeskRemoteDataSource {
  Future<void> receiveParcel(
      {required int unitId,
      int? residentProfileId,
      required String carrier,
      required String deliveryWay});

  Future<DeskHomeSummaryEntity> getHome(int compoundId);

  Future<List<DeskParcelRowEntity>> getParcels(
      {required int compoundId, required DeskParcelStatus status});

  Future<void> logCallAttempt(String parcelId);

  Future<List<DeskFoundItemRowEntity>> getStoredItems(int compoundId);

  Future<void> postFoundItem( //
      {required int compoundId,
      required String what,
      required String description,
      required String foundAtPlace,
      required String storagePlace, //
      Uint8List? photoBytes}); //

  Future<List<DeskLostReportEntity>> getLostReportsForItem( //
      String foundItemId); //

  Future<void> putFoundItemHandedOver( //
      {required String foundItemId, required String lostReportId}); //

  Future<void> deliverParcel(
      {required String parcelId, required int toProfileId});

  Future<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId);
}
