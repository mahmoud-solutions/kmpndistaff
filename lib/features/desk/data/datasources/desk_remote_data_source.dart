import '../../domain/entities/desk_backend_entities.dart';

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

  Future<void> registerFoundItem(
      {required int compoundId,
      required String what,
      required String description,
      required String foundAtPlace,
      required String storagePlace});

  Future<bool> verifyIdentityHint(
      {required int profileId, required String last4, required int birthYear});

  Future<void> handOverFoundItem(
      {required String foundItemId,
      required int toProfileId,
      required String last4,
      required int birthYear});

  Future<void> deliverParcel(
      {required String parcelId, required int toProfileId});

  Future<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId);
}
