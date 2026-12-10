import 'package:fpdart/fpdart.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/errors/failures.dart';
import '../../../core/result/result.dart';
import 'cubit/staff_session_cubit.dart';

/// The compound of the signed-in staff member, for every feature's calls.
abstract final class StaffCompound {
  static StaffSessionCubit? get _session =>
      serviceLocator.isRegistered<StaffSessionCubit>()
          ? serviceLocator<StaffSessionCubit>()
          : null;

  static int? get id => _session?.state.access?.compoundId;

  static bool can(String capability) =>
      _session?.state.access?.hasCapability(capability) ?? false;

  static String nameOr(String fallback, {required String languageCode}) =>
      _session?.state.access?.nameIn(languageCode) ?? fallback;

  /// Runs [call] with the compound id, or fails as signed out.
  static ResultFuture<T> run<T>(
    ResultFuture<T> Function(int compoundId) call,
  ) async {
    final compoundId = id;
    if (compoundId == null) return Left(const UnauthenticatedFailure());
    return call(compoundId);
  }
}
