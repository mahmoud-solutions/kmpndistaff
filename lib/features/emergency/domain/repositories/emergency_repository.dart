import '../../../../core/result/result.dart';
import '../entities/sos_case_entity.dart';

abstract interface class EmergencyRepository {
  /// emergency_cases: open ones, or the finished log.
  ResultFuture<List<SosCaseEntity>> getCases(
      {required int compoundId, required bool openOnly});

  /// active_emergency_info + emergency_status (gates that confirmed).
  ResultFuture<CompoundEmergencyEntity?> getActiveEmergency(int compoundId);

  /// declare_emergency: returns the emergency id.
  ResultFuture<String> declareEmergency(
      {required int compoundId,
      required String kind,
      required String place,
      required String message,
      required bool pausePasses});

  /// end_emergency: only who declared it.
  ResultVoid endEmergency(String emergencyId);

  /// sos_on_the_way.
  ResultVoid setOnTheWay({required String caseId, required int version});

  /// sos_arrived.
  ResultVoid setArrived({required String caseId, required int version});

  /// sos_request_gate_open for the ambulance.
  ResultVoid requestGateOpen(String caseId);

  /// end_sos with an outcome and a note.
  ResultVoid endSos(
      {required String caseId,
      required String outcome,
      required String note,
      required int version});
}
