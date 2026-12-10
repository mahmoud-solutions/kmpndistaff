import '../../../../core/utils/json_x.dart';
import '../../domain/entities/otp_request_entity.dart';

/// `auth-otp/send` data: `{"sent": true, "resend_after_seconds": 60}`.
abstract final class OtpRequestModel {
  static const _defaultResendAfterSeconds = 60;

  static OtpRequestEntity fromJson(DataMap json) => OtpRequestEntity(
        resendAfterSeconds: json.readIntOrNull('resend_after_seconds') ??
            _defaultResendAfterSeconds,
      );
}
