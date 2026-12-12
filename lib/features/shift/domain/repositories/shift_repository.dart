import '../../../../core/media/voice_note.dart';
import '../../../../core/result/result.dart';
import '../entities/break_kind.dart';
import '../entities/my_shift_entity.dart';
import '../entities/running_break_entity.dart';
import '../entities/shift_session_entity.dart';

abstract interface class ShiftRepository {
  /// `my_current_shift` — null when nothing is scheduled today.
  ResultFuture<MyShiftEntity?> getMyCurrentShift(int compoundId);

  /// `start_shift` — calling it again returns the same session.
  ResultFuture<ShiftSessionEntity> startMyShift(String scheduleId);

  /// The break started on this phone in [sessionId] and not ended yet.
  ResultFuture<RunningBreakEntity?> getMyRunningBreak(String sessionId);

  /// `start_break` — one break at a time, inside a running shift.
  ResultFuture<RunningBreakEntity> startMyBreak({
    required String sessionId,
    required BreakKind kind,
    String? reasonCode,
  });

  /// `end_break` — back on duty.
  ResultVoid endMyBreak(String breakId);

  /// `end_shift` — closes the shift and hands over to the next person.
  /// [voiceNote] is uploaded first; [compoundId] is needed only for it.
  ResultVoid endMyShift({
    required String sessionId,
    String? note,
    int? compoundId,
    VoiceNote? voiceNote,
  });
}
