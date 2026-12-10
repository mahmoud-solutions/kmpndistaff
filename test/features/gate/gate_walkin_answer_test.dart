import 'package:flutter_test/flutter_test.dart';
import 'package:kmpndi_staff/features/gate/domain/entities/gate_log_event_entity.dart';
import 'package:kmpndi_staff/features/gate/domain/entities/gate_resident_answer.dart';
import 'package:kmpndi_staff/features/gate/presentation/backend/gate_walkin_answer.dart';

GateLogEventEntity _refusal({
  required int unitId,
  required DateTime at,
  String reasonCode = GateWalkinAnswer.refusedReasonCode,
}) =>
    GateLogEventEntity(
      eventId: 'event-$unitId-${at.millisecondsSinceEpoch}',
      occurredAt: at,
      kind: 'refusal',
      method: 'walkin',
      unitId: unitId,
      reasonCode: reasonCode,
    );

void main() {
  final since = DateTime(2026, 12, 9, 20);

  test('no walk-in refusal for the unit means approved', () {
    expect(
      GateWalkinAnswer.fromRefusals(const [], unitId: 12, since: since),
      GateResidentAnswer.approved,
    );
  });

  test('a walk-in refusal for the unit means refused', () {
    final refusals = [
      _refusal(unitId: 12, at: since.add(const Duration(seconds: 20))),
    ];
    expect(
      GateWalkinAnswer.fromRefusals(refusals, unitId: 12, since: since),
      GateResidentAnswer.refused,
    );
  });

  test('a refusal of another unit, reason or time does not count', () {
    final refusals = [
      _refusal(unitId: 7, at: since.add(const Duration(seconds: 20))),
      _refusal(
        unitId: 12,
        at: since.add(const Duration(seconds: 20)),
        reasonCode: 'pass_expired',
      ),
      _refusal(unitId: 12, at: since.subtract(const Duration(minutes: 5))),
    ];
    expect(
      GateWalkinAnswer.fromRefusals(refusals, unitId: 12, since: since),
      GateResidentAnswer.approved,
    );
  });
}
