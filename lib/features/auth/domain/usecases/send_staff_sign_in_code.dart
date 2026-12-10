import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/otp_request_entity.dart';
import '../repositories/auth_repository.dart';

/// [call] takes the phone, already normalised to `201xxxxxxxxx`.
class SendStaffSignInCode extends UseCase<OtpRequestEntity, String> {
  const SendStaffSignInCode(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<OtpRequestEntity> call(String params) =>
      _repository.sendStaffSignInCodeToPhone(params);
}
