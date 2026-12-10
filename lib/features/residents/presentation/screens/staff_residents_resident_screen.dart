import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../domain/entities/residents_backend_entities.dart';
import '../../domain/usecases/get_resident_profile.dart';
import '../residents_routes.dart';
import '../widgets/residents_shared/residents_profile_body_widget.dart';

class StaffResidentsResidentScreen extends StatelessWidget {
  const StaffResidentsResidentScreen({super.key, required this.profileId});

  final int profileId;

  String _formatDues(int piastres) {
    if (piastres <= 0) return LocaleKeys.residentsRegistrationNone.tr();
    final egp = (piastres / 100).round();
    return LocaleKeys.residentsBackendProfileDuesAmount
        .tr(namedArgs: {'amount': ltrIsolate('$egp')});
  }

  List<AppInfoLineData> _factsOf(ResidentProfileEntity profile) {
    final phone = profile.phone;
    final phoneMasked = profile.phoneMasked;
    final nationalId = profile.maskedNationalId;
    return [
      AppInfoLineData(
        icon: AppIcons.users,
        label: LocaleKeys.residentsResidentFamily.tr(),
        value: LocaleKeys.residentsBackendProfileMembersCount.tr(
            namedArgs: {'count': ltrIsolate('${profile.totalHouseholdCount}')}),
      ),
      AppInfoLineData(
        icon: AppIcons.car,
        label: LocaleKeys.residentsResidentCars.tr(),
        value: LocaleKeys.residentsBackendProfileVehiclesCount
            .tr(namedArgs: {'count': ltrIsolate('${profile.vehicles.length}')}),
      ),
      AppInfoLineData(
        icon: AppIcons.ticket,
        label: LocaleKeys.residentsResidentPasses.tr(),
        value: LocaleKeys.residentsBackendProfileActivePassesCount
            .tr(namedArgs: {'count': ltrIsolate('${profile.activePasses}')}),
      ),
      if (phone != null && phone.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.phone,
          label: LocaleKeys.residentsRegistrationPhone.tr(),
          value: formatPhone(phone),
        )
      else if (phoneMasked != null && phoneMasked.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.phone,
          label: LocaleKeys.residentsRegistrationPhone.tr(),
          value: ltrIsolate(phoneMasked),
        ),
      if (nationalId != null && nationalId.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.idCard,
          label: LocaleKeys.residentsRegistrationNationalId.tr(),
          value: ltrIsolate(nationalId),
        ),
      AppInfoLineData(
        icon: AppIcons.wallet,
        label: LocaleKeys.residentsResidentDues.tr(),
        value: _formatDues(profile.totalOpenDuesPiastres),
      ),
      if (profile.totalRestrictionsCount > 0)
        AppInfoLineData(
          icon: AppIcons.circlePause,
          label: LocaleKeys.residentsBackendProfileRestrictions.tr(),
          value: ltrIsolate('${profile.totalRestrictionsCount}'),
        ),
      if (profile.totalSuspensionsCount > 0)
        AppInfoLineData(
          icon: AppIcons.ban,
          label: LocaleKeys.residentsBackendProfileSuspensions.tr(),
          value: ltrIsolate('${profile.totalSuspensionsCount}'),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.residentsResidentTitle.tr());
    return AppLoadView<ResidentProfileEntity>(
      load: () => serviceLocator<GetResidentProfile>()(profileId),
      backRow: backRow,
      builder: (context, profile, reload) {
        final name = profile.displayName(context.locale.languageCode);
        final primary = profile.primaryMembership;
        final line = [primary?.unitName, primary?.role]
            .whereType<String>()
            .where((part) => part.isNotEmpty)
            .join('، ');
        return AppScaffold(
          backRow: backRow,
          body: ResidentsProfileBodyWidget(
            letter: firstLetter(name),
            name: name,
            line: line,
            facts: _factsOf(profile),
          ),
          pinned: AppPinnedActions(
            secondary: AppSecondaryButton(
              label: LocaleKeys.residentsResidentRestrict.tr(),
              icon: AppIcons.circlePause,
              onPressed: () =>
                  context.push(ResidentsRoutes.restrict('$profileId')),
            ),
            primary: AppPrimaryButton(
              label: LocaleKeys.residentsResidentEditPermissions.tr(),
              icon: AppIcons.shield,
              onPressed: () =>
                  context.push(ResidentsRoutes.permissions('$profileId')),
            ),
          ),
        );
      },
    );
  }
}
