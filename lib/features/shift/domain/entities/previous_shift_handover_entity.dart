import 'package:equatable/equatable.dart';

import 'shift_period.dart';

/// What the person before on the same post left: their name, the note and
/// when they handed over. Every field may be missing.
class PreviousShiftHandoverEntity extends Equatable {
  const PreviousShiftHandoverEntity({
    this.fromName,
    this.note,
    this.handedOverAt,
    this.period,
  });

  final String? fromName;
  final String? note;
  final DateTime? handedOverAt;
  final ShiftPeriod? period;

  bool get hasNote => note != null && note!.trim().isNotEmpty;

  @override
  List<Object?> get props => [fromName, note, handedOverAt, period];
}
