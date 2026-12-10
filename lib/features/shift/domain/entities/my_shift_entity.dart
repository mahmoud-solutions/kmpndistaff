import 'package:equatable/equatable.dart';

import 'previous_shift_handover_entity.dart';
import 'shift_period.dart';
import 'shift_session_entity.dart';

/// The staff member's shift covering now, or the next one today
/// (`my_current_shift`).
class MyShiftEntity extends Equatable {
  const MyShiftEntity({
    required this.scheduleId,
    required this.startsAt,
    required this.endsAt,
    this.period,
    this.postName,
    this.gateId,
    this.session,
    this.previousHandover,
  });

  /// Needed by `start_shift`.
  final String scheduleId;
  final DateTime startsAt;
  final DateTime endsAt;
  final ShiftPeriod? period;

  /// For example «البوابة الرئيسية».
  final String? postName;

  /// The gate of the post, for gate roles (`gate_id` in the gate calls).
  final int? gateId;

  /// Null until the shift is started.
  final ShiftSessionEntity? session;
  final PreviousShiftHandoverEntity? previousHandover;

  bool get isStarted => session != null;
  bool get isRunning => session?.isRunning ?? false;
  bool get isHandedOver => session != null && !session!.isRunning;

  /// `start_shift` is allowed from 30 minutes before the start.
  DateTime get earliestStartAt =>
      startsAt.subtract(const Duration(minutes: 30));

  MyShiftEntity copyWithSession(ShiftSessionEntity newSession) => MyShiftEntity(
        scheduleId: scheduleId,
        startsAt: startsAt,
        endsAt: endsAt,
        period: period,
        postName: postName,
        gateId: gateId,
        session: newSession,
        previousHandover: previousHandover,
      );

  @override
  List<Object?> get props => [
        scheduleId,
        startsAt,
        endsAt,
        period,
        postName,
        gateId,
        session,
        previousHandover,
      ];
}
