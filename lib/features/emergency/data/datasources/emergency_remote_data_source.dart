import '../../domain/entities/sos_case_entity.dart';

/// Calls of the Emergency feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class EmergencyRemoteDataSource {
  Future<List<SosCaseEntity>> getCases(
      {required int compoundId, required bool openOnly});

  Future<CompoundEmergencyEntity?> getActiveEmergency(int compoundId);

  Future<String> declareEmergency(
      {required int compoundId,
      required String kind,
      required String place,
      required String message,
      required bool pausePasses});

  Future<void> endEmergency(String emergencyId);

  Future<void> setOnTheWay({required String caseId, required int version});

  Future<void> setArrived({required String caseId, required int version});

  Future<void> requestGateOpen(String caseId);

  Future<void> endSos(
      {required String caseId,
      required String outcome,
      required String note,
      required int version});
}
