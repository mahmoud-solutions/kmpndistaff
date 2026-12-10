import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/admin_cover/admin_cover_body.dart';

class AdminCoverScreen extends StatelessWidget {
  const AdminCoverScreen({super.key, required this.shiftId});

  final String shiftId;

  List<AppChoiceData> get _people => [
        AppChoiceData(
          icon: AppIcons.user,
          title: LocaleKeys.adminSampleWaleedName.tr(),
          line: LocaleKeys.adminSampleWaleedLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.user,
          title: LocaleKeys.adminSampleSherifName.tr(),
          line: LocaleKeys.adminSampleSherifLine
              .tr(namedArgs: {'time': formatClock('14:00')}),
        ),
        AppChoiceData(
          icon: AppIcons.user,
          title: LocaleKeys.adminSampleAymanName.tr(),
          line: LocaleKeys.adminSampleAymanLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.adminCoverTitle.tr()),
      body: AdminCoverBody(
        gateName: LocaleKeys.adminShiftsServiceGate.tr(),
        when: LocaleKeys.adminCoverNightRange
            .tr(namedArgs: {'range': formatTimeRange('22:00', '06:00')}),
        people: _people,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.adminCoverHint
            .tr(namedArgs: {'name': LocaleKeys.adminSampleWaleedName.tr()}),
        primary: AppPrimaryButton(
          label: LocaleKeys.adminCoverSave.tr(),
          icon: AppIcons.check,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}
