import 'package:equatable/equatable.dart';

/// A started shift (`ops.shift_sessions`). Its id is needed for breaks and
/// for ending the shift.
class ShiftSessionEntity extends Equatable {
  const ShiftSessionEntity({
    required this.sessionId,
    this.startedAt,
    this.endedAt,
  });

  final String sessionId;
  final DateTime? startedAt;

  /// Set once the shift was handed over with `end_shift`.
  final DateTime? endedAt;

  bool get isRunning => endedAt == null;

  @override
  List<Object?> get props => [sessionId, startedAt, endedAt];
}
