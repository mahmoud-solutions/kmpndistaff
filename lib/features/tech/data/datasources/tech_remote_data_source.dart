import 'dart:typed_data';

import '../../domain/entities/tech_work_order_entity.dart';

/// Calls of the Tech feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class TechRemoteDataSource {
  Future<List<TechWorkOrderEntity>> getMyTasks(DateTime? date);

  Future<TechWorkOrderEntity> getTask(String id);

  Future<void> setOnTheWay({required String id, required int version});

  Future<void> startWork(
      {required String id,
      required int compoundId,
      required String entryMethod,
      required int version,
      Uint8List? beforePhoto});

  Future<void> waitForPart(
      {required String id,
      required String partName,
      required String broughtBy,
      required int version});

  Future<void> partArrived({required String id, required int version});

  Future<void> finish(
      {required String id,
      required bool solved,
      required String note,
      required int version});

  Future<void> residentAbsent(
      {required String id,
      required int compoundId,
      required String reason,
      required int version,
      Uint8List? doorPhoto});

  Future<void> reportFault(
      {required int compoundId,
      required String trade,
      required String place,
      required String description,
      required bool urgent,
      Uint8List? photo,
      double? latitude,
      double? longitude});

  Future<void> setCleaningItem(
      {required String workOrderId,
      required int itemIndex,
      required String state});

  Future<void> finishCleaningRound({required String id, required int version});

  Future<void> parcelPickedUp(String parcelId);
}
