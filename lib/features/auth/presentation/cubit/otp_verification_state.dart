import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';

enum OtpVerificationStatus { idle, verifying, resending, verified, failure }

class OtpVerificationState extends Equatable {
  const OtpVerificationState({
    this.status = OtpVerificationStatus.idle,
    this.resendAfterSeconds = 0,
    this.codeSendCount = 1,
    this.wrongCodeCount = 0, //
    this.failure,
  });

  final OtpVerificationStatus status;

  /// From the server; changes after every resend.
  final int resendAfterSeconds;

  /// 1 for the first code, +1 for every resend: the screen restarts its
  /// countdowns and clears the boxes when this changes.
  final int codeSendCount;
  final int wrongCodeCount; //
  final Failure? failure;

  bool get isBusy =>
      status == OtpVerificationStatus.verifying ||
      status == OtpVerificationStatus.resending;

  OtpVerificationState copyWith({
    OtpVerificationStatus? status,
    int? resendAfterSeconds,
    int? codeSendCount,
    int? wrongCodeCount, //
    Failure? failure,
  }) {
    return OtpVerificationState(
      status: status ?? this.status,
      resendAfterSeconds: resendAfterSeconds ?? this.resendAfterSeconds,
      codeSendCount: codeSendCount ?? this.codeSendCount,
      wrongCodeCount: wrongCodeCount ?? this.wrongCodeCount, //
      failure: failure,
    );
  }

  @override
  List<Object?> get props =>
      [status, resendAfterSeconds, codeSendCount, wrongCodeCount, failure]; //
}
