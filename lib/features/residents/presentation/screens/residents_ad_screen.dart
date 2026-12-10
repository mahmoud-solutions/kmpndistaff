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
import '../residents_routes.dart';
import '../widgets/residents_ad/residents_ad_body.dart';

class ResidentsAdScreen extends StatelessWidget {
  const ResidentsAdScreen({super.key, required this.adId});

  final String adId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsAdTitle.tr()),
      body: ResidentsAdBody(
        title: LocaleKeys.residentsSampleBikeTitle.tr(),
        description: LocaleKeys.residentsSampleBikeDescription.tr(),
        facts: [
          AppInfoLineData(
              icon: AppIcons.banknote,
              label: LocaleKeys.residentsAdPrice.tr(),
              value: formatMoney(1500)),
          AppInfoLineData(
            icon: AppIcons.user,
            label: LocaleKeys.residentsAdAdvertiser.tr(),
            value: LocaleKeys.residentsSampleLostCardLine.tr(),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.residentsAdHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.residentsAdRejectWithReason.tr(),
          icon: AppIcons.x,
          onPressed: () => context.pop(),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsAdPublish.tr(),
          icon: AppIcons.check,
          onPressed: () => context.go(ResidentsRoutes.inbox),
        ),
      ),
    );
  }
}
