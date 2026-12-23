import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/send_staff_sign_in_code.dart';
import '../../domain/usecases/verify_staff_sign_in_code.dart';
import 'otp_verification_state.dart';

/// The code screen: checks the 6-digit code and can send a new one.
class OtpVerificationCubit extends Cubit<OtpVerificationState> {
  OtpVerificationCubit(this._verifyStaffSignInCode, this._sendStaffSignInCode)
      : super(const OtpVerificationState());

  static const codeLength = 6;

  final VerifyStaffSignInCode _verifyStaffSignInCode;
  final SendStaffSignInCode _sendStaffSignInCode;
  late String _phone;

  /// The last code the server refused, so the same code is not sent twice.
  String? _lastRejectedCode;

  void startVerificationForPhone({
    required String phone,
    required int resendAfterSeconds,
  }) {
    _phone = phone;
    emit(OtpVerificationState(resendAfterSeconds: resendAfterSeconds));
  }

  Future<void> verifyEnteredCode(String code) async {
    if (state.isBusy || state.status == OtpVerificationStatus.verified) return;
    if (code.length != codeLength || code == _lastRejectedCode) return;
    emit(state.copyWith(status: OtpVerificationStatus.verifying));
    final result = await _verifyStaffSignInCode(
      VerifyStaffSignInCodeParams(phone: _phone, code: code),
    );
    if (isClosed) return;
    result.match(
      (failure) {
        _lastRejectedCode = code;
        emit(state.copyWith(
          status: OtpVerificationStatus.failure,
          wrongCodeCount: state.wrongCodeCount + 1, //
          failure: failure,
        ));
      },
      (_) => emit(state.copyWith(status: OtpVerificationStatus.verified)),
    );
  }

  Future<void> resendSignInCode() async {
    if (state.isBusy) return;
    emit(state.copyWith(status: OtpVerificationStatus.resending));
    final result = await _sendStaffSignInCode(_phone);
    if (isClosed) return;
    result.match(
      (failure) => emit(state.copyWith(
        status: OtpVerificationStatus.failure,
        failure: failure,
      )),
      (request) {
        _lastRejectedCode = null;
        emit(OtpVerificationState(
          resendAfterSeconds: request.resendAfterSeconds,
          codeSendCount: state.codeSendCount + 1,
        ));
      },
    );
  }
}
