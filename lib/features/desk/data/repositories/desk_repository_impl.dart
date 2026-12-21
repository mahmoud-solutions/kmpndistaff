import 'dart:typed_data'; //
 //
import '../../../../core/result/result.dart';
import '../../domain/entities/desk_backend_entities.dart';
import '../../domain/entities/desk_lost_report_entity.dart'; //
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
  ResultVoid postFoundItem( //
          {required int compoundId,
          required String what,
          required String description,
          required String foundAtPlace,
          required String storagePlace, //
          Uint8List? photoBytes}) => //
      runAndCatchFailure(() => _remote.postFoundItem( //
          compoundId: compoundId,
          what: what,
          description: description,
          foundAtPlace: foundAtPlace,
          storagePlace: storagePlace, //
          photoBytes: photoBytes)); //

  @override
  ResultFuture<List<DeskLostReportEntity>> getLostReportsForItem( //
          String foundItemId) => //
      runAndCatchFailure(() => _remote.getLostReportsForItem(foundItemId)); //

  @override
  ResultVoid putFoundItemHandedOver( //
          {required String foundItemId, required String lostReportId}) => //
      runAndCatchFailure(() => _remote.putFoundItemHandedOver( //
          foundItemId: foundItemId, lostReportId: lostReportId)); //

  @override
  ResultVoid deliverParcel(
          {required String parcelId, required int toProfileId}) =>
      runAndCatchFailure(() =>
          _remote.deliverParcel(parcelId: parcelId, toProfileId: toProfileId));

  @override
  ResultFuture<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId) =>
      runAndCatchFailure(() => _remote.getUnitHousehold(unitId));
}
