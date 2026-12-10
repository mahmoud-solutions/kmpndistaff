import '../../../../core/di/service_locator.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/gate_log_event_entity.dart';
import '../../domain/entities/gate_resident_answer.dart';
import '../../domain/usecases/get_gate_log.dart';
import 'gate_backend_context.dart';

/// The resident's answer to a walk-in request.
///
/// `pending_walkins` lists only the requests still waiting, so the answer
/// is not in it: a request that leaves the list before its time is up was
/// answered. A refusal writes a `walkin_refused` refusal in `gate_log` in
/// the same transaction; an approval writes nothing until the officer
/// admits. A wrong «approved» cannot open the gate: `admit_walkin` refuses
/// any request that is not approved.
abstract final class GateWalkinAnswer {
  static const String refusedReasonCode = 'walkin_refused';

  /// Phone and server clocks differ a little, so the refusals are read
  /// from a bit before the request was sent.
  static const Duration clockMargin = Duration(minutes: 1);

  /// Refused when a walk-in refusal for [unitId] was logged since [since].
  static GateResidentAnswer fromRefusals(
    List<GateLogEventEntity> refusals, {
    required int unitId,
    required DateTime since,
  }) {
    final isRefused = refusals.any(
      (event) =>
          event.reasonCode == refusedReasonCode &&
          event.unitId == unitId &&
          !event.occurredAt.isBefore(since),
    );
    return isRefused ? GateResidentAnswer.refused : GateResidentAnswer.approved;
  }

  /// Reads the gate's refusals since the request was sent at [sentAt].
  static ResultFuture<GateResidentAnswer> read({
    required int unitId,
    required DateTime sentAt,
  }) {
    final since = sentAt.subtract(clockMargin);
    return GateBackendContext.withGate((gateId) async {
      final result = await serviceLocator<GetGateLog>()(GetGateLogParams(
        gateId: gateId,
        from: since,
        to: DateTime.now().add(clockMargin),
        filter: GateLogFilter.refusals,
      ));
      return result.map(
        (refusals) => fromRefusals(refusals, unitId: unitId, since: since),
      );
    });
  }
}
