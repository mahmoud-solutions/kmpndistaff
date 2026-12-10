import '../../../../core/result/result.dart';
import '../entities/otp_request_entity.dart';

abstract interface class AuthRepository {
  /// `auth-otp/send` with `app: staff`. Fails with `not_registered` when the
  /// admin has not added this number as staff.
  ResultFuture<OtpRequestEntity> sendStaffSignInCodeToPhone(String phone);

  /// `auth-otp/verify`, then hands the session to Supabase.
  ResultVoid verifySignInCodeAndStartSession({
    required String phone,
    required String code,
  });

  /// True when a signed-in session was restored at start-up.
  bool get hasSavedSession;

  /// Emits whenever the person signs in or out (the router listens).
  Stream<void> watchSessionChanges();

  ResultVoid signOutCurrentStaff();
}
