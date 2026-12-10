import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';

/// Texts and icons for values the gate calls return.
abstract final class GateBackendTexts {
  static String reason(String? code) => switch (code) {
        'expired' ||
        'pass_expired' ||
        'window_ended' =>
          LocaleKeys.gateReasonsExpired.tr(),
        'used' ||
        'already_used' ||
        'pass_used' =>
          LocaleKeys.gateReasonsUsed.tr(),
        'not_started' ||
        'too_early' ||
        'window_not_started' =>
          LocaleKeys.gateReasonsNotStarted.tr(),
        'services_restricted' ||
        'restricted' =>
          LocaleKeys.gateReasonsServicesRestricted.tr(),
        'compound_lockdown' => LocaleKeys.gateReasonsCompoundLockdown.tr(),
        'unknown_plate' => LocaleKeys.gateReasonsUnknownPlate.tr(),
        'revoked' || 'pass_revoked' => LocaleKeys.gateReasonsRevoked.tr(),
        'blocked' || 'credential_blocked' => LocaleKeys.gateReasonsBlocked.tr(),
        'not_on_duty' => LocaleKeys.gateReasonsNotOnDuty.tr(),
        'invalid_token' ||
        'invalid_code' ||
        'not_found' ||
        'unknown_code' =>
          LocaleKeys.gateReasonsInvalid.tr(),
        'visitor_rules' ||
        'outside_hours' ||
        'blocked_day' =>
          LocaleKeys.gateReasonsOutsideRules.tr(),
        'unit_suspended' => LocaleKeys.gateReasonsUnitSuspended.tr(),
        _ => LocaleKeys.gateReasonsOther.tr(),
      };

  static String kind(String? code) => switch (code) {
        'worker' => LocaleKeys.gateKindsWorker.tr(),
        'delivery' => LocaleKeys.gateKindsDelivery.tr(),
        'visitor_vehicle' || 'vehicle' => LocaleKeys.gateKindsVehicle.tr(),
        'ride' => LocaleKeys.gateKindsRide.tr(),
        'truck' => LocaleKeys.gateKindsTruck.tr(),
        'resident' ||
        'app_qr' ||
        'nfc' ||
        'card' ||
        'rfid_fob' ||
        'plate' =>
          LocaleKeys.gateKindsResident.tr(),
        'courier' => LocaleKeys.gateKindsCourier.tr(),
        'visitor' || 'guest' => LocaleKeys.gateKindsGuest.tr(),
        _ => LocaleKeys.gateKindsGuest.tr(),
      };

  static IconData kindIcon(String? code) => switch (code) {
        'worker' => AppIcons.wrench,
        'delivery' || 'courier' => AppIcons.package,
        'visitor_vehicle' || 'vehicle' || 'ride' || 'plate' => AppIcons.car,
        'truck' => AppIcons.truck,
        _ => AppIcons.user,
      };

  /// «زائر، فيلا 27» — whatever is known.
  static String kindAndUnit(String? kindCode, String? unitName) =>
      unitName == null
          ? kind(kindCode)
          : LocaleKeys.gateBackendUnitLine
              .tr(namedArgs: {'kind': kind(kindCode), 'unit': unitName});

  /// «من 16:00 إلى 20:00».
  static String window(DateTime? from, DateTime? to) {
    if (from == null || to == null) return '--';
    return formatTimeRange(clockOf(from), clockOf(to));
  }

  /// «منذ 5 د», «منذ 3 س».
  static String timeAgo(DateTime? moment) {
    if (moment == null) return '';
    final minutes = DateTime.now().difference(moment).inMinutes;
    if (minutes < 1) return LocaleKeys.commonJustNow.tr();
    if (minutes < 60) {
      return LocaleKeys.commonMinutesAgo
          .tr(namedArgs: {'count': ltrIsolate('$minutes')});
    }
    return LocaleKeys.commonHoursAgo
        .tr(namedArgs: {'count': ltrIsolate('${minutes ~/ 60}')});
  }
}
