import 'package:easy_localization/easy_localization.dart';

import '../localization/locale_keys.dart';
import 'failures.dart';

/// The text to show the staff member for a [Failure], in the app's language.
extension FailureMessageX on Failure {
  String toLocalizedMessage() {
    final specific = switch (code) {
      'not_registered' || 'not_staff' => LocaleKeys.errorsNotRegistered,
      'invalid_phone' => LocaleKeys.errorsInvalidPhone,
      'wrong_code' || 'invalid_code' => LocaleKeys.errorsWrongCode,
      'code_expired' => LocaleKeys.errorsCodeExpired,
      'locked' || 'rate_limited' => LocaleKeys.errorsTooManyTries,
      'account_suspended' => LocaleKeys.errorsAccountSuspended,
      'shift_not_running' => LocaleKeys.errorsShiftNotRunning,
      'break_running' => LocaleKeys.errorsBreakRunning,
      'already_ended' => LocaleKeys.errorsShiftAlreadyEnded,
      'shift_over' => LocaleKeys.errorsShiftOver,
      'not_on_duty' => LocaleKeys.errorsNotOnDuty,
      'no_gate_post' => LocaleKeys.errorsNoGatePost,
      'at_capacity' => LocaleKeys.errorsAtCapacity,
      'wrong_tag' => LocaleKeys.errorsWrongTag,
      _ => null,
    };
    if (specific != null) return specific.tr();
    return switch (this) {
      NetworkFailure() => LocaleKeys.errorsNetwork,
      UnauthenticatedFailure() => LocaleKeys.errorsSessionExpired,
      ForbiddenFailure() => LocaleKeys.errorsForbidden,
      NotFoundFailure() => LocaleKeys.errorsNotFound,
      ValidationFailure() => LocaleKeys.errorsValidation,
      ConflictFailure() => LocaleKeys.errorsConflict,
      _ => LocaleKeys.errorsGeneric,
    }
        .tr();
  }
}
