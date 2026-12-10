import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_dark_info_card.dart';
import '../../../../../core/widgets/app_selectable_segmented_control.dart';
import '../../../../../core/widgets/app_selectable_toggle_row.dart';

class AdminPolicyBody extends StatelessWidget {
  const AdminPolicyBody({
    super.key,
    required this.limits,
    required this.initialLimitIndex,
    required this.impactLine,
  });

  final List<String> limits;
  final int initialLimitIndex;
  final String impactLine;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(LocaleKeys.adminPolicyFullRefund.tr(),
                    style: AppTextStyles.label
                        .tint(context.palette.textSecondary)),
                Gap.h8,
                AppSelectableSegmentedControl(
                    labels: limits,
                    initialIndex: initialLimitIndex,
                    isOnCard: true),
                Gap.h16,
                AppSelectableToggleRow(
                  title: LocaleKeys.adminPolicyAllowException.tr(),
                  line: LocaleKeys.adminPolicyAllowExceptionLine.tr(),
                  initialValue: true,
                ),
              ],
            ),
          ),
          Gap.h12,
          AppDarkInfoCard(
              icon: AppIcons.info,
              title: LocaleKeys.adminPolicyImpact.tr(),
              line: impactLine),
        ],
      ),
    );
  }
}
