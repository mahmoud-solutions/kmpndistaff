import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/emergency_case_entity.dart';
import '../../domain/entities/sos_case_entity.dart';

/// Texts for emergency values from the server.
abstract final class EmergencyBackendTexts {
  static const List<String> kindCodes = [
    'fire',
    'gas',
    'security_threat',
    'other',
  ];

  static String kindTitle(String? kind) => switch (kind) {
        'fire' => LocaleKeys.emergencyDeclareFire.tr(),
        'gas' => LocaleKeys.emergencyDeclareGas.tr(),
        'security_threat' => LocaleKeys.emergencyDeclareThreat.tr(),
        _ => LocaleKeys.emergencyDeclareOther.tr(),
      };

  static IconData kindIcon(String? kind) => switch (kind) {
        'fire' => AppIcons.flame,
        'gas' => AppIcons.wind,
        'security_threat' => AppIcons.shieldAlert,
        _ => AppIcons.siren,
      };

  static String outcome(String? code) => switch (code) {
        'handled_on_site' => LocaleKeys.emergencyBackendOutcomeHandled.tr(),
        'transferred_to_hospital' =>
          LocaleKeys.emergencyBackendOutcomeHospital.tr(),
        'false_alarm' => LocaleKeys.emergencyBackendOutcomeFalseAlarm.tr(),
        _ => '',
      };

  static String sosTitle(SosCaseEntity sos) =>
      LocaleKeys.emergencySosTitle.tr(namedArgs: {'unit': sos.unitName ?? ''});

  static String raisedBy(SosCaseEntity sos) {
    final name = sos.raisedByName ?? '';
    final phone = sos.raisedByPhone;
    if (phone == null) return name;
    return LocaleKeys.emergencyBackendRaisedBy
        .tr(namedArgs: {'name': name, 'phone': formatPhone(phone)});
  }

  static EmergencyCaseEntity openCaseRow(SosCaseEntity sos) =>
      EmergencyCaseEntity(
        icon: AppIcons.heartPulse,
        title: sosTitle(sos),
        line: raisedBy(sos),
        time: sos.raisedAt == null ? '' : formatClock(clockOf(sos.raisedAt!)),
      );

  static EmergencyCaseEntity finishedCaseRow(SosCaseEntity sos) {
    final minutes = ((sos.durationSeconds ?? 0) / 60).round();
    final at = sos.endedAt ?? sos.raisedAt;
    return EmergencyCaseEntity(
      icon:
          sos.outcome == 'false_alarm' ? AppIcons.circleX : AppIcons.heartPulse,
      title: sosTitle(sos),
      line: [
        outcome(sos.outcome),
        LocaleKeys.emergencyBackendDuration
            .tr(namedArgs: {'minutes': ltrIsolate('$minutes')}),
      ].where((part) => part.isNotEmpty).join('، '),
      time: at == null ? '' : formatClock(clockOf(at)),
    );
  }
}
