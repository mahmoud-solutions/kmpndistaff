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
    this.audioPath,
    this.audioSeconds,
  });

  final String? fromName;
  final String? note;
  final DateTime? handedOverAt;
  final ShiftPeriod? period;

  /// The voice note in the handover-audio bucket, if one was recorded.
  final String? audioPath;
  final int? audioSeconds;

  bool get hasVoiceNote => audioPath != null && audioPath!.isNotEmpty;

  bool get hasNote => note != null && note!.trim().isNotEmpty;

  @override
  List<Object?> get props =>
      [fromName, note, handedOverAt, period, audioPath, audioSeconds];
}
