import 'dart:typed_data';

import '../../../../core/result/result.dart';
import '../entities/tech_work_order_entity.dart';

abstract interface class TechRepository {
  /// my_tasks of a day (null = today), the current one first.
  ResultFuture<List<TechWorkOrderEntity>> getMyTasks(DateTime? date);

  /// One order: its my_tasks row completed with task_detail.
  ResultFuture<TechWorkOrderEntity> getTask(String id);

  /// wo_on_the_way.
  ResultVoid setOnTheWay({required String id, required int version});

  /// wo_start with resident_opened or key_from_security.
  ResultVoid startWork(
      {required String id,
      required int compoundId,
      required String entryMethod,
      required int version,
      Uint8List? beforePhoto});

  /// wo_wait_for_part (brought by resident or technician).
  ResultVoid waitForPart(
      {required String id,
      required String partName,
      required String broughtBy,
      required int version});

  /// wo_part_arrived.
  ResultVoid partArrived({required String id, required int version});

  /// wo_finish: solved or not (a note is required when not).
  ResultVoid finish(
      {required String id,
      required bool solved,
      required String note,
      required int version});

  /// wo_resident_absent: nobody_there, asked_to_postpone or door_locked.
  ResultVoid residentAbsent(
      {required String id,
      required int compoundId,
      required String reason,
      required int version,
      Uint8List? doorPhoto});

  /// report_fault seen in a common area.
  ResultVoid reportFault(
      {required int compoundId,
      required String trade,
      required String place,
      required String description,
      required bool urgent,
      Uint8List? photo,
      double? latitude,
      double? longitude});

  /// set_cleaning_item: pending, done or postponed.
  ResultVoid setCleaningItem(
      {required String workOrderId,
      required int itemIndex,
      required String state});

  /// finish_cleaning_round.
  ResultVoid finishCleaningRound({required String id, required int version});

  /// parcel_picked_up by the delivery technician.
  ResultVoid parcelPickedUp(String parcelId);
}
