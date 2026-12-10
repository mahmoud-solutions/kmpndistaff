import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';

enum PhoneSignInStatus { editing, sending, codeSent, failure }

class PhoneSignInState extends Equatable {
  const PhoneSignInState({
    this.status = PhoneSignInStatus.editing,
    this.phoneTheCodeWasSentTo,
    this.resendAfterSeconds = 0,
    this.failure,
  });

  final PhoneSignInStatus status;

  /// `201xxxxxxxxx`, set once the code is sent.
  final String? phoneTheCodeWasSentTo;
  final int resendAfterSeconds;
  final Failure? failure;

  bool get isSending => status == PhoneSignInStatus.sending;

  @override
  List<Object?> get props =>
      [status, phoneTheCodeWasSentTo, resendAfterSeconds, failure];
}
