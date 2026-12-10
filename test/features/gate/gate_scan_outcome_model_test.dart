import 'package:flutter_test/flutter_test.dart';
import 'package:kmpndi_staff/features/gate/data/models/gate_rows_model.dart';
import 'package:kmpndi_staff/features/gate/data/models/gate_scan_outcome_model.dart';
import 'package:kmpndi_staff/features/gate/domain/entities/gate_scan_decision.dart';

void main() {
  group('GateScanOutcomeModel (access.scan_answer)', () {
    test('a guest pass', () {
      final outcome = GateScanOutcomeModel.fromJson({
        'scan_id': 'scan-1',
        'decision': 'valid',
        'reason_code': null,
        'warnings': <String>[],
        'pass': {
          'kind': 'guest',
          'visitor_name': 'عمر',
          'host_unit_name': 'B12',
          'window': {
            'starts_at': '2026-12-09T14:00:00+00:00',
            'ends_at': '2026-12-09T20:00:00+00:00',
          },
        },
        'resident': null,
      }, scanId: 'local-id');

      expect(outcome.scanId, 'scan-1');
      expect(outcome.decision, GateScanDecision.valid);
      expect(outcome.passKind, 'guest');
      expect(outcome.personName, 'عمر');
      expect(outcome.unitName, 'B12');
      expect(outcome.windowStartsAt, isNotNull);
      expect(outcome.windowEndsAt, outcome.validUntil);
    });

    test('a resident card', () {
      final outcome = GateScanOutcomeModel.fromJson({
        'scan_id': 'scan-2',
        'decision': 'resident_logged',
        'pass': null,
        'resident': {
          'name': 'محمود أشرف',
          'unit': 'A3',
          'parking_bays': ['P-14', 'P-15'],
        },
      }, scanId: 'local-id');

      expect(outcome.decision, GateScanDecision.residentLogged);
      expect(outcome.passKind, 'resident');
      expect(outcome.personName, 'محمود أشرف');
      expect(outcome.unitName, 'A3');
      expect(outcome.parkingBay, 'P-14');
    });

    test('an unknown plate keeps the scan id the app made', () {
      final outcome = GateScanOutcomeModel.fromJson(
        {'decision': 'refused', 'reason_code': 'unknown_plate', 'advice': true},
        scanId: 'local-id',
      );

      expect(outcome.scanId, 'local-id');
      expect(outcome.decision, GateScanDecision.refused);
      expect(outcome.reasonCode, 'unknown_plate');
    });

    test('a registered car', () {
      final outcome = GateScanOutcomeModel.fromJson({
        'scan_id': 'scan-3',
        'decision': 'resident_logged',
        'matched': 'vehicle',
        'owner': {'name': 'سارة'},
        'unit': {'id': 5, 'name': 'C7'},
        'parking_bay': 'P-2',
      }, scanId: 'local-id');

      expect(outcome.personName, 'سارة');
      expect(outcome.unitName, 'C7');
      expect(outcome.parkingBay, 'P-2');
    });
  });

  group('GateRowsModel.emergency (active_emergency_info)', () {
    test('null when there is none', () {
      expect(GateRowsModel.emergency(null), isNull);
    });

    test('reads the emergency', () {
      final emergency = GateRowsModel.emergency({
        'emergency_id': 'em-1',
        'kind': 'fire',
        'place': 'Building B',
        'declared_at': '2026-12-09T19:00:00+00:00',
        'declared_by_name': 'مدير الأمن',
      })!;

      expect(emergency.emergencyId, 'em-1');
      expect(emergency.kind, 'fire');
      expect(emergency.declaredByName, 'مدير الأمن');
    });
  });
}
