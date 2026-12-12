import '../../../../core/media/voice_note.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/break_kind.dart';
import '../../domain/entities/my_shift_entity.dart';
import '../../domain/entities/running_break_entity.dart';
import '../../domain/entities/shift_session_entity.dart';
import '../../domain/repositories/shift_repository.dart';
import '../datasources/shift_local_data_source.dart';
import '../datasources/shift_remote_data_source.dart';

class ShiftRepositoryImpl implements ShiftRepository {
  ShiftRepositoryImpl(this._remote, this._local);

  final ShiftRemoteDataSource _remote;
  final ShiftLocalDataSource _local;

  @override
  ResultFuture<MyShiftEntity?> getMyCurrentShift(int compoundId) =>
      runAndCatchFailure(() => _remote.fetchMyCurrentShift(compoundId));

  @override
  ResultFuture<ShiftSessionEntity> startMyShift(String scheduleId) =>
      runAndCatchFailure(() => _remote.startMyShift(scheduleId));

  @override
  ResultFuture<RunningBreakEntity?> getMyRunningBreak(String sessionId) =>
      runAndCatchFailure(() => _local.readRunningBreakOfSession(sessionId));

  @override
  ResultFuture<RunningBreakEntity> startMyBreak({
    required String sessionId,
    required BreakKind kind,
    String? reasonCode,
  }) =>
      runAndCatchFailure(() async {
        final runningBreak = await _remote.startMyBreak(
          sessionId: sessionId,
          kind: kind,
          reasonCode: reasonCode,
        );
        await _local.saveRunningBreak(
          sessionId: sessionId,
          runningBreak: runningBreak,
        );
        return runningBreak;
      });

  @override
  ResultVoid endMyBreak(String breakId) => runAndCatchFailure(() async {
        await _remote.endMyBreak(breakId);
        await _local.forgetRunningBreak();
      });

  @override
  ResultVoid endMyShift({
    required String sessionId,
    String? note,
    int? compoundId,
    VoiceNote? voiceNote,
  }) =>
      runAndCatchFailure(() async {
        await _remote.endMyShift(
          sessionId: sessionId,
          note: note,
          compoundId: compoundId,
          voiceNote: voiceNote,
        );
        await _local.forgetRunningBreak();
      });
}
