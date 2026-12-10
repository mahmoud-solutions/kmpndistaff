import '../../../../core/result/result.dart';
import '../../domain/entities/sos_case_entity.dart';
import '../../domain/repositories/emergency_repository.dart';
import '../datasources/emergency_remote_data_source.dart';

class EmergencyRepositoryImpl implements EmergencyRepository {
  EmergencyRepositoryImpl(this._remote);

  final EmergencyRemoteDataSource _remote;

  @override
  ResultFuture<List<SosCaseEntity>> getCases(
          {required int compoundId, required bool openOnly}) =>
      runAndCatchFailure(
          () => _remote.getCases(compoundId: compoundId, openOnly: openOnly));

  @override
  ResultFuture<CompoundEmergencyEntity?> getActiveEmergency(int compoundId) =>
      runAndCatchFailure(() => _remote.getActiveEmergency(compoundId));

  @override
  ResultFuture<String> declareEmergency(
          {required int compoundId,
          required String kind,
          required String place,
          required String message,
          required bool pausePasses}) =>
      runAndCatchFailure(() => _remote.declareEmergency(
          compoundId: compoundId,
          kind: kind,
          place: place,
          message: message,
          pausePasses: pausePasses));

  @override
  ResultVoid endEmergency(String emergencyId) =>
      runAndCatchFailure(() => _remote.endEmergency(emergencyId));

  @override
  ResultVoid setOnTheWay({required String caseId, required int version}) =>
      runAndCatchFailure(
          () => _remote.setOnTheWay(caseId: caseId, version: version));

  @override
  ResultVoid setArrived({required String caseId, required int version}) =>
      runAndCatchFailure(
          () => _remote.setArrived(caseId: caseId, version: version));

  @override
  ResultVoid requestGateOpen(String caseId) =>
      runAndCatchFailure(() => _remote.requestGateOpen(caseId));

  @override
  ResultVoid endSos(
          {required String caseId,
          required String outcome,
          required String note,
          required int version}) =>
      runAndCatchFailure(() => _remote.endSos(
          caseId: caseId, outcome: outcome, note: note, version: version));
}
