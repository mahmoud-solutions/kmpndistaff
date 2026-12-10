import '../../../../core/result/result.dart';
import '../../domain/entities/desk_backend_entities.dart';
import '../../domain/repositories/desk_repository.dart';
import '../datasources/desk_remote_data_source.dart';

class DeskRepositoryImpl implements DeskRepository {
  DeskRepositoryImpl(this._remote);

  final DeskRemoteDataSource _remote;

  @override
  ResultVoid receiveParcel(
          {required int unitId,
          int? residentProfileId,
          required String carrier,
          required String deliveryWay}) =>
      runAndCatchFailure(() => _remote.receiveParcel(
          unitId: unitId,
          residentProfileId: residentProfileId,
          carrier: carrier,
          deliveryWay: deliveryWay));

  @override
  ResultFuture<DeskHomeSummaryEntity> getHome(int compoundId) =>
      runAndCatchFailure(() => _remote.getHome(compoundId));

  @override
  ResultFuture<List<DeskParcelRowEntity>> getParcels(
          {required int compoundId, required DeskParcelStatus status}) =>
      runAndCatchFailure(
          () => _remote.getParcels(compoundId: compoundId, status: status));

  @override
  ResultVoid logCallAttempt(String parcelId) =>
      runAndCatchFailure(() => _remote.logCallAttempt(parcelId));

  @override
  ResultFuture<List<DeskFoundItemRowEntity>> getStoredItems(int compoundId) =>
      runAndCatchFailure(() => _remote.getStoredItems(compoundId));

  @override
  ResultVoid registerFoundItem(
          {required int compoundId,
          required String what,
          required String description,
          required String foundAtPlace,
          required String storagePlace}) =>
      runAndCatchFailure(() => _remote.registerFoundItem(
          compoundId: compoundId,
          what: what,
          description: description,
          foundAtPlace: foundAtPlace,
          storagePlace: storagePlace));

  @override
  ResultFuture<bool> verifyIdentityHint(
          {required int profileId,
          required String last4,
          required int birthYear}) =>
      runAndCatchFailure(() => _remote.verifyIdentityHint(
          profileId: profileId, last4: last4, birthYear: birthYear));

  @override
  ResultVoid handOverFoundItem(
          {required String foundItemId,
          required int toProfileId,
          required String last4,
          required int birthYear}) =>
      runAndCatchFailure(() => _remote.handOverFoundItem(
          foundItemId: foundItemId,
          toProfileId: toProfileId,
          last4: last4,
          birthYear: birthYear));

  @override
  ResultVoid deliverParcel(
          {required String parcelId, required int toProfileId}) =>
      runAndCatchFailure(() =>
          _remote.deliverParcel(parcelId: parcelId, toProfileId: toProfileId));

  @override
  ResultFuture<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId) =>
      runAndCatchFailure(() => _remote.getUnitHousehold(unitId));
}
