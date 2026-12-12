import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/media/voice_note.dart';
import '../../../auth/presentation/cubit/staff_session_cubit.dart';
import '../../../auth/presentation/cubit/staff_session_state.dart';
import '../../domain/entities/break_kind.dart';
import '../../domain/usecases/end_my_break.dart';
import '../../domain/usecases/end_my_shift.dart';
import '../../domain/usecases/get_my_current_shift.dart';
import '../../domain/usecases/get_my_running_break.dart';
import '../../domain/usecases/start_my_break.dart';
import '../../domain/usecases/start_my_shift.dart';
import 'my_shift_state.dart';

/// App-wide: the staff member's shift today, whether it is running and
/// whether they are on a break. The gate home reads it to block scanning
/// during a break.
///
/// Every action returns the [Failure] to show, or null when it worked.
class MyShiftCubit extends Cubit<MyShiftState> {
  MyShiftCubit(
    this._staffSession,
    this._getMyCurrentShift,
    this._getMyRunningBreak,
    this._startMyShift,
    this._startMyBreak,
    this._endMyBreak,
    this._endMyShift,
  ) : super(const MyShiftState()) {
    _forgetOnSignOut = _staffSession.stream.listen((session) {
      if (session.status == StaffSessionStatus.signedOut) {
        emit(const MyShiftState());
      }
    });
  }

  final StaffSessionCubit _staffSession;
  final GetMyCurrentShift _getMyCurrentShift;
  final GetMyRunningBreak _getMyRunningBreak;
  final StartMyShift _startMyShift;
  final StartMyBreak _startMyBreak;
  final EndMyBreak _endMyBreak;
  final EndMyShift _endMyShift;
  late final StreamSubscription<StaffSessionState> _forgetOnSignOut;

  int? get _compoundId => _staffSession.state.access?.compoundId;

  Future<void> loadMyCurrentShift() async {
    final compoundId = _compoundId;
    if (compoundId == null) {
      emit(const MyShiftState(
        status: MyShiftStatus.failure,
        loadFailure: UnauthenticatedFailure(),
      ));
      return;
    }
    emit(MyShiftState(
      status: MyShiftStatus.loading,
      shift: state.shift,
      runningBreak: state.runningBreak,
    ));
    final result = await _getMyCurrentShift(compoundId);
    if (isClosed) return;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      // Keeps the last known shift: the gate reads its post (gate_id) from
      // it, so one failed reload must not stop the gate from working.
      emit(MyShiftState(
        status: MyShiftStatus.failure,
        shift: state.shift,
        runningBreak: state.runningBreak,
        loadFailure: failure,
      ));
      return;
    }
    final shift = result.getOrElse((_) => null);
    if (shift == null) {
      emit(const MyShiftState(status: MyShiftStatus.nothingScheduled));
      return;
    }
    final sessionId = shift.isRunning ? shift.session!.sessionId : null;
    final runningBreak = sessionId == null
        ? null
        : (await _getMyRunningBreak(sessionId)).getOrElse((_) => null);
    if (isClosed) return;
    emit(MyShiftState(
      status: MyShiftStatus.ready,
      shift: shift,
      runningBreak: runningBreak,
    ));
  }

  /// Reads the shift again when the app comes back to the foreground, so a
  /// shift that ended or was handed over meanwhile is seen. Does nothing
  /// before the first load or while an action is being sent.
  Future<void> refreshMyCurrentShift() async {
    if (state.shift == null ||
        state.isSubmitting ||
        state.status == MyShiftStatus.loading) {
      return;
    }
    await loadMyCurrentShift();
  }

  Future<Failure?> startMyShift() async {
    final shift = state.shift;
    if (shift == null || state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true));
    final result = await _startMyShift(shift.scheduleId);
    if (isClosed) return null;
    return result.match<Failure?>(
      (failure) {
        emit(state.copyWith(isSubmitting: false));
        return failure;
      },
      (session) {
        emit(state.copyWith(
          shift: shift.copyWithSession(session),
          isSubmitting: false,
        ));
        return null;
      },
    );
  }

  Future<Failure?> startMyBreak(BreakKind kind, {String? reasonCode}) async {
    final sessionId = state.runningSessionId;
    if (sessionId == null) {
      return const BusinessRuleFailure(code: 'shift_not_running');
    }
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true));
    final result = await _startMyBreak(
      StartMyBreakParams(
        sessionId: sessionId,
        kind: kind,
        reasonCode: reasonCode,
      ),
    );
    if (isClosed) return null;
    return result.match<Failure?>(
      (failure) {
        emit(state.copyWith(isSubmitting: false));
        return failure;
      },
      (runningBreak) {
        emit(state.copyWith(runningBreak: runningBreak, isSubmitting: false));
        return null;
      },
    );
  }

  Future<Failure?> endMyBreak() async {
    final runningBreak = state.runningBreak;
    if (runningBreak == null || state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true));
    final result = await _endMyBreak(runningBreak.breakId);
    if (isClosed) return null;
    return result.match<Failure?>(
      (failure) {
        emit(state.copyWith(isSubmitting: false));
        return failure;
      },
      (_) {
        emit(state.copyWith(clearRunningBreak: true, isSubmitting: false));
        return null;
      },
    );
  }

  /// Hands over with an optional [note] for the next person.
  Future<Failure?> endMyShift(String? note, {VoiceNote? voiceNote}) async {
    final sessionId = state.runningSessionId;
    if (sessionId == null) {
      return const BusinessRuleFailure(code: 'shift_not_running');
    }
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true));
    final result = await _endMyShift(
      EndMyShiftParams(
        sessionId: sessionId,
        note: note,
        compoundId: _compoundId,
        voiceNote: voiceNote,
      ),
    );
    if (isClosed) return null;
    return result.match<Failure?>(
      (failure) {
        emit(state.copyWith(isSubmitting: false));
        return failure;
      },
      (_) {
        // The next shift (if any) is read again when the start screen opens.
        emit(const MyShiftState());
        return null;
      },
    );
  }

  @override
  Future<void> close() async {
    await _forgetOnSignOut.cancel();
    return super.close();
  }
}
