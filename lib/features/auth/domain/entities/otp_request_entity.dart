import 'package:equatable/equatable.dart';

/// The answer to "send me a sign-in code" (`auth-otp/send`).
class OtpRequestEntity extends Equatable {
  const OtpRequestEntity({required this.resendAfterSeconds});

  /// How long to wait before "Resend code" is allowed.
  final int resendAfterSeconds;

  @override
  List<Object?> get props => [resendAfterSeconds];
}
