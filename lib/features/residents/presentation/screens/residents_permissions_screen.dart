import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/residents_permission_entity.dart';
import '../widgets/residents_permissions/residents_permissions_body.dart';

class ResidentsPermissionsScreen extends StatelessWidget {
  const ResidentsPermissionsScreen({super.key, required this.residentId});

  final String residentId;

  List<ResidentsPermissionEntity> get _permissions => [
        ResidentsPermissionEntity(
          title: LocaleKeys.residentsPermissionsIssuePasses.tr(),
          line: LocaleKeys.residentsPermissionsIssuePassesLine.tr(),
          isAllowed: true,
        ),
        ResidentsPermissionEntity(
          title: LocaleKeys.residentsRestrictAddFamily.tr(),
          line: LocaleKeys.residentsPermissionsAddFamilyLine.tr(),
          isAllowed: true,
        ),
        ResidentsPermissionEntity(
          title: LocaleKeys.residentsRestrictFacilityBooking.tr(),
          line: LocaleKeys.residentsPermissionsBookingLine.tr(),
          isAllowed: true,
        ),
        ResidentsPermissionEntity(
          title: LocaleKeys.residentsRestrictRegisterCars.tr(),
          line: LocaleKeys.residentsPermissionsCarsLine.tr(),
          isAllowed: false,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final name = LocaleKeys.residentsSampleOmarName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsPermissionsTitle.tr()),
      body: ResidentsPermissionsBody(
        letter: LocaleKeys.residentsSampleOmarLetter.tr(),
        name: name,
        line: LocaleKeys.residentsSampleOmarLine.tr(),
        permissions: _permissions,
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.residentsPermissionsHint.tr(namedArgs: {'name': name}),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsPermissionsSave.tr(),
          icon: AppIcons.check,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
