import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../domain/entities/residents_person_entity.dart';
import '../residents_routes.dart';
import '../widgets/residents_unit/residents_unit_body.dart';

class ResidentsUnitScreen extends StatelessWidget {
  const ResidentsUnitScreen({super.key, required this.unitId});

  final String unitId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsUnitTitle.tr()),
      body: ResidentsUnitBody(
        statusLabel: LocaleKeys.residentsUnitsRented.tr(),
        name: LocaleKeys.residentsSampleFlat5b.tr(),
        place: LocaleKeys.residentsSampleFlat5bPlace.tr(),
        owner: ResidentsPersonEntity(
          id: 'nader-selim',
          letter: LocaleKeys.residentsSampleNaderLetter.tr(),
          name: LocaleKeys.residentsUnitOwnerLine.tr(
              namedArgs: {'name': LocaleKeys.residentsSampleNaderName.tr()}),
          line: LocaleKeys.residentsSampleNaderUnitLine.tr(),
        ),
        tenant: ResidentsPersonEntity(
          id: 'karim-adel',
          letter: LocaleKeys.residentsSampleKarimLetter.tr(),
          name: LocaleKeys.residentsUnitTenantLine.tr(
              namedArgs: {'name': LocaleKeys.residentsSampleKarimName.tr()}),
          line: LocaleKeys.residentsSampleKarimUnitLine.tr(),
        ),
        facts: [
          AppInfoLineData(
            icon: AppIcons.users,
            label: LocaleKeys.residentsUnitRegisteredResidents.tr(),
            value: LocaleKeys.residentsSampleThreeMembers.tr(),
          ),
        ],
        onOwnerPressed: () => context.push(ResidentsRoutes.owner(unitId)),
        onTenantPressed: () => context.push(ResidentsRoutes.tenant(unitId)),
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.residentsUnitSuspend.tr(),
          icon: AppIcons.circlePause,
          onPressed: () => context.push(ResidentsRoutes.suspend(unitId)),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsUnitTransfer.tr(),
          icon: AppIcons.repeat,
          onPressed: () => context.push(ResidentsRoutes.transfer(unitId)),
        ),
      ),
    );
  }
}
