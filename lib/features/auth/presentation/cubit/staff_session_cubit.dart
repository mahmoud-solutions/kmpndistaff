import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/roles/staff_role.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/usecases/get_my_capabilities.dart';
import '../../domain/usecases/load_my_staff_access.dart';
import '../../domain/usecases/sign_out_staff.dart';
import 'staff_session_state.dart';

/// App-wide: who the signed-in staff member is, which roles and permission
/// codes they hold, and the role they are working as.
class StaffSessionCubit extends Cubit<StaffSessionState> {
  StaffSessionCubit(
    this._loadMyStaffAccess,
    this._getMyCapabilities,
    this._signOutStaff,
  ) : super(const StaffSessionState());

  final LoadMyStaffAccess _loadMyStaffAccess;
  final GetMyCapabilities _getMyCapabilities;
  final SignOutStaff _signOutStaff;

  /// Returns the new state so the caller can decide where to go.
  Future<StaffSessionState> loadMyStaffAccess() async {
    emit(const StaffSessionState(status: StaffSessionStatus.loading));
    final result = await _loadMyStaffAccess(const NoParams());
    final newState = result.match(
      (failure) => StaffSessionState(
        status: StaffSessionStatus.failure,
        failure: failure,
      ),
      (access) => StaffSessionState(
        status: StaffSessionStatus.ready,
        access: access,
        // With one role there is nothing to pick.
        selectedRole: access.roles.length == 1 ? access.roles.first : null,
      ),
    );
    if (!isClosed) emit(newState);
    return newState;
  }

  void selectRole(StaffRole role) {
    final access = state.access;
    if (access == null || !access.roles.contains(role)) return;
    emit(StaffSessionState(
      status: StaffSessionStatus.ready,
      access: access,
      selectedRole: role,
    ));
  }

  /// An admin's change applies at once, so this runs when the app comes
  /// back to the foreground. A failure keeps the last known codes.
  Future<void> refreshMyCapabilities() async {
    final access = state.access;
    if (access == null) return;
    final result = await _getMyCapabilities(access.compoundId);
    if (isClosed) return;
    result.match((_) {}, (capabilities) {
      emit(StaffSessionState(
        status: StaffSessionStatus.ready,
        access: access.copyWithCapabilities(capabilities),
        selectedRole: state.selectedRole,
      ));
    });
  }

  /// Signs out on the server and forgets everything kept here. Even if the
  /// server call fails, the app treats the person as signed out.
  Future<void> signOutAndClearSession() async {
    await _signOutStaff(const NoParams());
    if (!isClosed) {
      emit(const StaffSessionState(status: StaffSessionStatus.signedOut));
    }
  }
}
