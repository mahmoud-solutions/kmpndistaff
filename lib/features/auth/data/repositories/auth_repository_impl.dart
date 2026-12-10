import '../../../../core/result/result.dart';
import '../../domain/entities/otp_request_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  ResultFuture<OtpRequestEntity> sendStaffSignInCodeToPhone(String phone) =>
      runAndCatchFailure(() => _remote.sendStaffSignInCodeToPhone(phone));

  @override
  ResultVoid verifySignInCodeAndStartSession({
    required String phone,
    required String code,
  }) =>
      runAndCatchFailure(
        () => _remote.verifySignInCodeAndStartSession(phone: phone, code: code),
      );

  @override
  bool get hasSavedSession => _remote.hasSavedSession;

  @override
  Stream<void> watchSessionChanges() => _remote.watchSessionChanges();

  @override
  ResultVoid signOutCurrentStaff() =>
      runAndCatchFailure(_remote.signOutCurrentStaff);
}
