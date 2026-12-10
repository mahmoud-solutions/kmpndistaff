import 'package:flutter_test/flutter_test.dart';
import 'package:kmpndi_staff/features/shift/data/models/my_shift_model.dart';
import 'package:kmpndi_staff/features/shift/data/models/running_break_model.dart';
import 'package:kmpndi_staff/features/shift/domain/entities/break_kind.dart';
import 'package:kmpndi_staff/features/shift/domain/entities/shift_period.dart';

void main() {
  group('MyShiftModel.fromJsonOrNull', () {
    test('nothing scheduled gives null', () {
      expect(MyShiftModel.fromJsonOrNull(null), isNull);
      expect(MyShiftModel.fromJsonOrNull(const {}), isNull);
    });

    test('reads a nested schedule, session and handover', () {
      final shift = MyShiftModel.fromJsonOrNull({
        'schedule': {
          'id': 'sched-1',
          'period': 'morning',
          'starts_at': '2026-12-09T04:00:00Z',
          'ends_at': '2026-12-09T12:00:00Z',
          'post': {'name': 'البوابة الرئيسية'},
        },
        'session': {
          'id': 'sess-1',
          'started_at': '2026-12-09T03:55:00Z',
          'ended_at': null,
        },
        'handover': {
          'note': 'ماسح البوابة 2 كان ينقطع',
          'ended_at': '2026-12-09T03:52:00Z',
          'period': 'night',
          'handed_over_by': {'full_name': 'حسام نبيل'},
        },
      })!;
      expect(shift.scheduleId, 'sched-1');
      expect(shift.period, ShiftPeriod.morning);
      expect(shift.postName, 'البوابة الرئيسية');
      expect(shift.isRunning, isTrue);
      expect(shift.session!.sessionId, 'sess-1');
      expect(shift.previousHandover!.fromName, 'حسام نبيل');
      expect(shift.previousHandover!.hasNote, isTrue);
      expect(shift.previousHandover!.period, ShiftPeriod.night);
      expect(
        shift.earliestStartAt,
        shift.startsAt.subtract(const Duration(minutes: 30)),
      );
    });

    test('reads the shape the dev database returns', () {
      final shift = MyShiftModel.fromJsonOrNull({
        'schedule': {
          'id': '1ee0d7a8-8de0-40ca-8560-9e170d681003',
          'period': 'evening',
          'starts_at': '2026-12-09T14:00:00+00:00',
          'ends_at': '2026-12-09T22:00:00+00:00',
          'post_id': '711f8a4e-c546-45d0-b150-54d415845cce',
        },
        'post': {
          'id': '711f8a4e-c546-45d0-b150-54d415845cce',
          'name_e': 'Main Gate post',
          'name_a': 'موقع البوابة الرئيسية',
          'gate_id': 1,
        },
        'is_current': true,
        'session': null,
        'handover': null,
      })!;

      expect(shift.scheduleId, '1ee0d7a8-8de0-40ca-8560-9e170d681003');
      expect(shift.period, ShiftPeriod.evening);
      expect(shift.postName, 'موقع البوابة الرئيسية');
      expect(shift.gateId, 1);
      expect(shift.session, isNull);
      expect(shift.previousHandover, isNull);
    });

    test('reads a flat row with no session and no handover', () {
      final shift = MyShiftModel.fromJsonOrNull({
        'schedule_id': 'sched-2',
        'starts_at': '2026-12-09T12:00:00Z',
        'ends_at': '2026-12-09T20:00:00Z',
        'post_name': 'بوابة الخدمة',
        'session': null,
      })!;
      expect(shift.scheduleId, 'sched-2');
      expect(shift.postName, 'بوابة الخدمة');
      expect(shift.isStarted, isFalse);
      expect(shift.previousHandover, isNull);
    });

    test('an ended session means handed over', () {
      final shift = MyShiftModel.fromJsonOrNull({
        'id': 'sched-3',
        'starts_at': '2026-12-09T04:00:00Z',
        'ends_at': '2026-12-09T12:00:00Z',
        'session': {
          'id': 'sess-3',
          'ended_at': '2026-12-09T12:01:00Z',
        },
      })!;
      expect(shift.isHandedOver, isTrue);
      expect(shift.isRunning, isFalse);
    });

    test('a row without times is not a usable shift', () {
      expect(MyShiftModel.fromJsonOrNull({'id': 'x'}), isNull);
    });
  });

  group('breaks', () {
    test('kind codes match the server', () {
      expect(BreakKind.prayer.code, 'prayer');
      expect(BreakKind.techPause.code, 'tech_pause');
      expect(BreakKind.fromCodeOrNull('food'), BreakKind.food);
      expect(BreakKind.fromCodeOrNull('nap'), isNull);
    });

    test('start_break row is read, keeping the asked kind as fallback', () {
      final runningBreak = RunningBreakModel.fromJson(
        {'id': 'brk-1', 'ends_at': '2026-12-09T10:30:00Z'},
        askedKind: BreakKind.food,
      );
      expect(runningBreak.breakId, 'brk-1');
      expect(runningBreak.kind, BreakKind.food);
      expect(runningBreak.endsAt, isNotNull);
    });
  });
}
