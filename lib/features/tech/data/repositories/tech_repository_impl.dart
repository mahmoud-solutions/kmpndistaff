import 'dart:typed_data';

import '../../../../core/result/result.dart';
import '../../domain/entities/tech_work_order_entity.dart';
import '../../domain/repositories/tech_repository.dart';
import '../datasources/tech_remote_data_source.dart';

class TechRepositoryImpl implements TechRepository {
  TechRepositoryImpl(this._remote);

  final TechRemoteDataSource _remote;

  @override
  ResultFuture<List<TechWorkOrderEntity>> getMyTasks(DateTime? date) =>
      runAndCatchFailure(() => _remote.getMyTasks(date));

  @override
  ResultFuture<TechWorkOrderEntity> getTask(String id) =>
      runAndCatchFailure(() => _remote.getTask(id));

  @override
  ResultVoid setOnTheWay({required String id, required int version}) =>
      runAndCatchFailure(() => _remote.setOnTheWay(id: id, version: version));

  @override
  ResultVoid startWork(
          {required String id,
          required int compoundId,
          required String entryMethod,
          required int version,
          Uint8List? beforePhoto}) =>
      runAndCatchFailure(() => _remote.startWork(
          id: id,
          compoundId: compoundId,
          entryMethod: entryMethod,
          version: version,
          beforePhoto: beforePhoto));

  @override
  ResultVoid waitForPart(
          {required String id,
          required String partName,
          required String broughtBy,
          required int version}) =>
      runAndCatchFailure(() => _remote.waitForPart(
          id: id, partName: partName, broughtBy: broughtBy, version: version));

  @override
  ResultVoid partArrived({required String id, required int version}) =>
      runAndCatchFailure(() => _remote.partArrived(id: id, version: version));

  @override
  ResultVoid finish(
          {required String id,
          required bool solved,
          required String note,
          required int version}) =>
      runAndCatchFailure(() =>
          _remote.finish(id: id, solved: solved, note: note, version: version));

  @override
  ResultVoid residentAbsent(
          {required String id,
          required int compoundId,
          required String reason,
          required int version,
          Uint8List? doorPhoto}) =>
      runAndCatchFailure(() => _remote.residentAbsent(
          id: id,
          compoundId: compoundId,
          reason: reason,
          version: version,
          doorPhoto: doorPhoto));

  @override
  ResultVoid reportFault(
          {required int compoundId,
          required String trade,
          required String place,
          required String description,
          required bool urgent,
          Uint8List? photo,
          double? latitude,
          double? longitude}) =>
      runAndCatchFailure(() => _remote.reportFault(
          compoundId: compoundId,
          trade: trade,
          place: place,
          description: description,
          urgent: urgent,
          photo: photo,
          latitude: latitude,
          longitude: longitude));

  @override
  ResultVoid setCleaningItem(
          {required String workOrderId,
          required int itemIndex,
          required String state}) =>
      runAndCatchFailure(() => _remote.setCleaningItem(
          workOrderId: workOrderId, itemIndex: itemIndex, state: state));

  @override
  ResultVoid finishCleaningRound({required String id, required int version}) =>
      runAndCatchFailure(
          () => _remote.finishCleaningRound(id: id, version: version));

  @override
  ResultVoid parcelPickedUp(String parcelId) =>
      runAndCatchFailure(() => _remote.parcelPickedUp(parcelId));
}
