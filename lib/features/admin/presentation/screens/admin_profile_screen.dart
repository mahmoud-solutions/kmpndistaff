import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../admin_routes.dart';
import '../widgets/admin_profile/admin_profile_body.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key, required this.memberId});

  final String memberId;

  String get _name => LocaleKeys.adminSampleMahmoudName.tr();

  Future<void> _stop(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.ban,
      title: LocaleKeys.adminProfileStopTitle.tr(namedArgs: {'name': _name}),
      message: LocaleKeys.adminProfileStopLine.tr(),
      confirmLabel: LocaleKeys.adminProfileStop.tr(),
      confirmIcon: AppIcons.ban,
      cancelLabel: LocaleKeys.commonBack.tr(),
    );
    if (isConfirmed && context.mounted) context.go(AdminRoutes.staff);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminProfileTitle.tr()),
      body: AdminProfileBody(
        letter: LocaleKeys.adminSampleMahmoudLetter.tr(),
        name: _name,
        role: LocaleKeys.adminSampleMahmoudRole.tr(),
        isOnShift: true,
        facts: [
          AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.adminProfileShift.tr(),
            value: formatTimeRange('06:00', '14:00'),
          ),
          AppInfoLineData(
            icon: AppIcons.calendarCheck,
            label: LocaleKeys.adminProfileAttendance.tr(),
            value: LocaleKeys.adminProfileDaysOf.tr(namedArgs: {
              'done': ltrIsolate('24'),
              'total': ltrIsolate('24')
            }),
          ),
          AppInfoLineData(
            icon: AppIcons.idCard,
            label: LocaleKeys.adminProfileNationalId.tr(),
            value: ltrIsolate('29001011234567'),
          ),
          AppInfoLineData(
            icon: AppIcons.phone,
            label: LocaleKeys.adminProfilePhone.tr(),
            value: formatPhone('01012345601'),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.adminProfileStop.tr(),
          icon: AppIcons.ban,
          onPressed: () => _stop(context),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.adminProfileEditRole.tr(),
          icon: AppIcons.userCog,
          onPressed: () {},
        ),
      ),
    );
  }
}
