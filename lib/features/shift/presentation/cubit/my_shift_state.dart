import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/my_shift_entity.dart';
import '../../domain/entities/running_break_entity.dart';

enum MyShiftStatus { initial, loading, ready, nothingScheduled, failure }

class MyShiftState extends Equatable {
  const MyShiftState({
    this.status = MyShiftStatus.initial,
    this.shift,
    this.runningBreak,
    this.isSubmitting = false,
    this.loadFailure,
  });

  final MyShiftStatus status;

  /// Today's shift; set when [status] is ready.
  final MyShiftEntity? shift;

  /// Set while the staff member is on a break (off duty).
  final RunningBreakEntity? runningBreak;

  /// True while start / break / end is being sent.
  final bool isSubmitting;

  /// Why loading the shift failed; set when [status] is failure.
  final Failure? loadFailure;

  bool get isLoading =>
      status == MyShiftStatus.initial || status == MyShiftStatus.loading;
  bool get isOnBreak => runningBreak != null;
  String? get runningSessionId =>
      (shift?.isRunning ?? false) ? shift!.session!.sessionId : null;

  MyShiftState copyWith({
    MyShiftStatus? status,
    MyShiftEntity? shift,
    RunningBreakEntity? runningBreak,
    bool clearRunningBreak = false,
    bool? isSubmitting,
  }) =>
      MyShiftState(
        status: status ?? this.status,
        shift: shift ?? this.shift,
        runningBreak:
            clearRunningBreak ? null : runningBreak ?? this.runningBreak,
        isSubmitting: isSubmitting ?? this.isSubmitting,
        loadFailure: loadFailure,
      );

  @override
  List<Object?> get props =>
      [status, shift, runningBreak, isSubmitting, loadFailure];
}
