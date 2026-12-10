import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/phone/egyptian_mobile_phone.dart';
import '../../domain/usecases/send_staff_sign_in_code.dart';
import 'phone_sign_in_state.dart';

/// The phone screen: checks the number on the device, then asks the server
/// for a sign-in code.
class PhoneSignInCubit extends Cubit<PhoneSignInState> {
  PhoneSignInCubit(this._sendStaffSignInCode) : super(const PhoneSignInState());

  final SendStaffSignInCode _sendStaffSignInCode;

  Future<void> sendSignInCodeToTypedPhone(String typedPhone) async {
    if (state.isSending) return;
    final phone =
        EgyptianMobilePhone.normalizeToInternationalOrNull(typedPhone);
    if (phone == null) {
      // Back to editing first, so the same mistake twice still shows its
      // message (a Cubit ignores a state equal to the current one).
      emit(const PhoneSignInState());
      emit(const PhoneSignInState(
        status: PhoneSignInStatus.failure,
        failure: ValidationFailure(code: 'invalid_phone'),
      ));
      return;
    }
    emit(const PhoneSignInState(status: PhoneSignInStatus.sending));
    final result = await _sendStaffSignInCode(phone);
    if (isClosed) return;
    result.match(
      (failure) => emit(PhoneSignInState(
        status: PhoneSignInStatus.failure,
        failure: failure,
      )),
      (request) => emit(PhoneSignInState(
        status: PhoneSignInStatus.codeSent,
        phoneTheCodeWasSentTo: phone,
        resendAfterSeconds: request.resendAfterSeconds,
      )),
    );
  }

  /// After the code screen opened, so coming back allows sending again.
  void markCodeScreenOpened() => emit(const PhoneSignInState());
}
