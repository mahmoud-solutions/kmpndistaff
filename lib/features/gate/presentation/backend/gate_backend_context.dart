import 'package:fpdart/fpdart.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../auth/presentation/cubit/staff_session_cubit.dart';
import '../../../shift/presentation/cubit/my_shift_cubit.dart';

/// Where the gate officer works: the compound of the session and the gate
/// of the running shift's post.
abstract final class GateBackendContext {
  static int? get compoundId =>
      serviceLocator<StaffSessionCubit>().state.access?.compoundId;

  static int? get gateId => serviceLocator<MyShiftCubit>().state.shift?.gateId;

  static String? get gateName =>
      serviceLocator<MyShiftCubit>().state.shift?.postName;

  static DateTime? get shiftStartedAt {
    final shift = serviceLocator<MyShiftCubit>().state.shift;
    return shift?.session?.startedAt ?? shift?.startsAt;
  }

  static ResultFuture<T> withCompound<T>(
    ResultFuture<T> Function(int compoundId) call,
  ) async {
    final id = compoundId;
    if (id == null) return Left(const UnauthenticatedFailure());
    return call(id);
  }

  static ResultFuture<T> withGate<T>(
    ResultFuture<T> Function(int gateId) call,
  ) async {
    final id = gateId;
    if (id == null) {
      return Left(const BusinessRuleFailure(code: 'no_gate_post'));
    }
    return call(id);
  }
}
