import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/emergency_contact_entity.dart';
import '../emergency_routes.dart';
import '../widgets/emergency_sos/emergency_sos_body.dart';

class EmergencySosScreen extends StatelessWidget {
  const EmergencySosScreen({super.key});

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
          icon: AppIcons.doorOpen,
          label: LocaleKeys.emergencySosNearestGate.tr(),
          value: LocaleKeys.emergencySampleMainGate.tr(),
        ),
        AppInfoLineData(
          icon: AppIcons.footprints,
          label: LocaleKeys.emergencySosDistance.tr(),
          value: LocaleKeys.emergencySosDistanceValue.tr(namedArgs: {
            'meters': ltrIsolate('180'),
            'minutes': ltrIsolate('3')
          }),
        ),
      ];

  List<EmergencyContactEntity> get _contacts => [
        EmergencyContactEntity(
          icon: AppIcons.phone,
          title: LocaleKeys.emergencySosResidentPhone.tr(),
          number: formatPhone('01012345627'),
        ),
        EmergencyContactEntity(
            icon: AppIcons.ambulance,
            title: LocaleKeys.emergencySosAmbulance.tr(),
            number: ltrIsolate('123')),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      body: EmergencySosBody(
        timeLabel: LocaleKeys.emergencySampleAMinuteAgo.tr(),
        title: LocaleKeys.emergencySosTitle
            .tr(namedArgs: {'unit': LocaleKeys.emergencySampleVilla27.tr()}),
        line: LocaleKeys.emergencySampleSosLine.tr(),
        facts: _facts,
        contacts: _contacts,
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.emergencySosOpenGate.tr(),
          icon: AppIcons.doorOpen,
          onPressed: () {},
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.emergencySosOnMyWay.tr(),
          icon: AppIcons.navigation,
          onPressed: () => context.go(EmergencyRoutes.home),
        ),
      ),
    );
  }
}
