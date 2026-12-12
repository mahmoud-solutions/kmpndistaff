import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/security_incident_entity.dart';
import '../../domain/entities/security_incident_records.dart';

abstract final class SecurityIncidentTexts {
  static const List<String> newIncidentTypes = [
    'security',
    'safety',
    'damage',
    'fire_risk',
    'other_problem',
  ];

  static const List<String> closeOutcomes = ['solved', 'not_solved'];

  static String typeTitle(String code) => switch (code) {
        'security' => LocaleKeys.securityTypesSecurity,
        'safety' => LocaleKeys.securityTypesSafety,
        'damage' => LocaleKeys.securityTypesDamage,
        'fire_risk' => LocaleKeys.securityTypesFireRisk,
        'parking' => LocaleKeys.securityTypesParking,
        'suspicious_person' => LocaleKeys.securityTypesSuspiciousPerson,
        'noise' => LocaleKeys.securityTypesNoise,
        'vehicle_report' => LocaleKeys.securityTypesVehicleReport,
        'emergency_access' => LocaleKeys.securityTypesEmergencyAccess,
        _ => LocaleKeys.securityTypesOtherProblem,
      }
          .tr();

  static IconData typeIcon(String code) => switch (code) {
        'security' => AppIcons.shieldAlert,
        'safety' => AppIcons.heartPulse,
        'damage' => AppIcons.hammer,
        'fire_risk' => AppIcons.flame,
        'parking' || 'vehicle_report' => AppIcons.car,
        'suspicious_person' => AppIcons.userSearch,
        'noise' => AppIcons.volume2,
        'emergency_access' => AppIcons.siren,
        _ => AppIcons.circleHelp,
      };

  static String outcomeTitle(String? code) => switch (code) {
        'solved' || 'resolved_on_site' => LocaleKeys.securityIncidentOutcomeSolved,
        'not_solved' => LocaleKeys.securityIncidentOutcomeNotSolved,
        'towed' => LocaleKeys.securityIncidentOutcomeTowed,
        'owner_contacted' => LocaleKeys.securityIncidentOutcomeOwner,
        'false_report' => LocaleKeys.securityIncidentOutcomeFalse,
        _ => LocaleKeys.securityIncidentClosedDone,
      }
          .tr();

  static (String?, String?) plateParts(String? plate) {
    final text = plate?.trim() ?? '';
    if (text.isEmpty) return (null, null);
    final digits = text.replaceAll(RegExp(r'[^0-9٠-٩]'), '');
    final letters = text.replaceAll(RegExp(r'[0-9٠-٩]'), '').trim();
    return (letters.isEmpty ? text : letters, digits);
  }

  static String photosLabel(int count) => count == 0
      ? LocaleKeys.securityIncidentNoPhotos.tr()
      : LocaleKeys.securityIncidentPhotosCount.tr(namedArgs: {'count': '$count'});

  static SecurityIncidentEntity entityOf(SecurityIncidentRowEntity row) {
    final (letters, digits) = plateParts(row.plate);
    return SecurityIncidentEntity(
      id: '${row.id}',
      icon: typeIcon(row.typeCode),
      title: typeTitle(row.typeCode),
      reporterName:
          row.reporterName ?? LocaleKeys.securityIncidentUnknownReporter.tr(),
      reportedAt: row.createdAt == null ? '' : clockOf(row.createdAt!),
      plateLetters: letters,
      plateDigits: digits,
    );
  }
}
