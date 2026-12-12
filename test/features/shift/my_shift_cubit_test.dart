import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:kmpndi_staff/core/errors/failures.dart';
import 'package:kmpndi_staff/core/media/voice_note.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/roles/staff_role.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/features/auth/domain/entities/staff_access_entity.dart';
import 'package:kmpndi_staff/features/auth/domain/usecases/get_my_capabilities.dart';
import 'package:kmpndi_staff/features/auth/domain/usecases/load_my_staff_access.dart';
import 'package:kmpndi_staff/features/auth/domain/usecases/sign_out_staff.dart';
import 'package:kmpndi_staff/features/auth/presentation/cubit/staff_session_cubit.dart';
import 'package:kmpndi_staff/features/shift/domain/entities/break_kind.dart';
import 'package:kmpndi_staff/features/shift/domain/entities/my_shift_entity.dart';
import 'package:kmpndi_staff/features/shift/domain/entities/running_break_entity.dart';
import 'package:kmpndi_staff/features/shift/domain/entities/shift_session_entity.dart';
import 'package:kmpndi_staff/features/shift/domain/repositories/shift_repository.dart';
import 'package:kmpndi_staff/features/shift/domain/usecases/end_my_break.dart';
import 'package:kmpndi_staff/features/shift/domain/usecases/end_my_shift.dart';
import 'package:kmpndi_staff/features/shift/domain/usecases/get_my_current_shift.dart';
import 'package:kmpndi_staff/features/shift/domain/usecases/get_my_running_break.dart';
import 'package:kmpndi_staff/features/shift/domain/usecases/start_my_break.dart';
import 'package:kmpndi_staff/features/shift/domain/usecases/start_my_shift.dart';
import 'package:kmpndi_staff/features/shift/presentation/cubit/my_shift_cubit.dart';
import 'package:kmpndi_staff/features/shift/presentation/cubit/my_shift_state.dart';

/// A shift repository kept in memory: each test sets what the server says.
class _FakeShiftRepository implements ShiftRepository {
  Either<Failure, MyShiftEntity?> currentShift = const Right(null);
  int currentShiftCalls = 0;
  RunningBreakEntity? savedBreak;

  @override
  ResultFuture<MyShiftEntity?> getMyCurrentShift(int compoundId) async {
    currentShiftCalls++;
    return currentShift;
  }

  @override
  ResultFuture<ShiftSessionEntity> startMyShift(String scheduleId) async =>
      Right(ShiftSessionEntity(sessionId: 'session-1', startedAt: _now));

  @override
  ResultFuture<RunningBreakEntity?> getMyRunningBreak(String sessionId) async =>
      Right(savedBreak);

  @override
  ResultFuture<RunningBreakEntity> startMyBreak({
    required String sessionId,
    required BreakKind kind,
    String? reasonCode,
  }) async {
    savedBreak = RunningBreakEntity(breakId: 'break-1', kind: kind);
    return Right(savedBreak!);
  }

  @override
  ResultVoid endMyBreak(String breakId) async {
    savedBreak = null;
    return const Right(null);
  }

  @override
  ResultVoid endMyShift({
    required String sessionId,
    String? note,
    int? compoundId,
    VoiceNote? voiceNote,
  }) async =>
      const Right(null);
}

class _FakeLoadMyStaffAccess implements LoadMyStaffAccess {
  @override
  ResultFuture<StaffAccessEntity> call(NoParams params) async =>
      const Right(StaffAccessEntity(
        compoundId: 1,
        roles: [StaffRole.gate],
        capabilities: {'gate.scan'},
      ));
}

class _FakeGetMyCapabilities implements GetMyCapabilities {
  @override
  ResultFuture<Set<String>> call(int params) async => const Right({});
}

class _FakeSignOutStaff implements SignOutStaff {
  @override
  ResultVoid call(NoParams params) async => const Right(null);
}

final DateTime _now = DateTime(2026, 12, 9, 16);

MyShiftEntity _shift({ShiftSessionEntity? session}) => MyShiftEntity(
      scheduleId: 'schedule-1',
      startsAt: _now,
      endsAt: _now.add(const Duration(hours: 8)),
      postName: 'موقع البوابة الرئيسية',
      gateId: 1,
      session: session,
    );

void main() {
  late _FakeShiftRepository repository;
  late StaffSessionCubit staffSession;
  late MyShiftCubit myShift;

  setUp(() async {
    repository = _FakeShiftRepository();
    staffSession = StaffSessionCubit(
      _FakeLoadMyStaffAccess(),
      _FakeGetMyCapabilities(),
      _FakeSignOutStaff(),
    );
    await staffSession.loadMyStaffAccess();
    myShift = MyShiftCubit(
      staffSession,
      GetMyCurrentShift(repository),
      GetMyRunningBreak(repository),
      StartMyShift(repository),
      StartMyBreak(repository),
      EndMyBreak(repository),
      EndMyShift(repository),
    );
  });

  tearDown(() async {
    await myShift.close();
    await staffSession.close();
  });

  test('nothing scheduled today', () async {
    await myShift.loadMyCurrentShift();

    expect(myShift.state.status, MyShiftStatus.nothingScheduled);
    expect(myShift.state.shift, isNull);
  });

  test('start, take a break, come back, hand over', () async {
    repository.currentShift = Right(_shift());
    await myShift.loadMyCurrentShift();
    expect(myShift.state.status, MyShiftStatus.ready);
    expect(myShift.state.shift!.isStarted, isFalse);

    expect(await myShift.startMyShift(), isNull);
    expect(myShift.state.runningSessionId, 'session-1');

    expect(await myShift.startMyBreak(BreakKind.prayer), isNull);
    expect(myShift.state.isOnBreak, isTrue);

    expect(await myShift.endMyBreak(), isNull);
    expect(myShift.state.isOnBreak, isFalse);

    expect(await myShift.endMyShift('كله تمام'), isNull);
    expect(myShift.state.shift, isNull);
  });

  test('a break needs a running shift', () async {
    repository.currentShift = Right(_shift());
    await myShift.loadMyCurrentShift();

    final failure = await myShift.startMyBreak(BreakKind.food);

    expect(failure?.code, 'shift_not_running');
    expect(myShift.state.isOnBreak, isFalse);
  });

  test('a failed reload keeps the shift, so the gate keeps its post', () async {
    repository.currentShift = Right(_shift(
      session: ShiftSessionEntity(sessionId: 'session-1', startedAt: _now),
    ));
    await myShift.loadMyCurrentShift();

    repository.currentShift = const Left(NetworkFailure());
    await myShift.loadMyCurrentShift();

    expect(myShift.state.status, MyShiftStatus.failure);
    expect(myShift.state.shift?.gateId, 1);
    expect(myShift.state.runningSessionId, 'session-1');
  });

  test('a break started earlier on this phone is found again', () async {
    repository.currentShift = Right(_shift(
      session: ShiftSessionEntity(sessionId: 'session-1', startedAt: _now),
    ));
    repository.savedBreak =
        const RunningBreakEntity(breakId: 'break-1', kind: BreakKind.rest);

    await myShift.loadMyCurrentShift();

    expect(myShift.state.isOnBreak, isTrue);
  });

  test('refresh does nothing before the first load', () async {
    await myShift.refreshMyCurrentShift();

    expect(repository.currentShiftCalls, 0);
  });

  test('refresh reads the shift again once it is known', () async {
    repository.currentShift = Right(_shift());
    await myShift.loadMyCurrentShift();

    await myShift.refreshMyCurrentShift();

    expect(repository.currentShiftCalls, 2);
  });

  test('signing out forgets the shift', () async {
    repository.currentShift = Right(_shift());
    await myShift.loadMyCurrentShift();

    await staffSession.signOutAndClearSession();
    await Future<void>.delayed(Duration.zero);

    expect(myShift.state.shift, isNull);
    expect(myShift.state.status, MyShiftStatus.initial);
  });
}
