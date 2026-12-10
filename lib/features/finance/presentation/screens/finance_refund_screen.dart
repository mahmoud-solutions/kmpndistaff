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
import '../widgets/finance_shared/finance_summary_body_widget.dart';

class FinanceRefundScreen extends StatelessWidget {
  const FinanceRefundScreen({super.key, required this.refundId});

  final String refundId;

  Future<void> _accept(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.undo2,
      title: LocaleKeys.financeRefundConfirmTitle.tr(),
      message: LocaleKeys.financeRefundConfirmLine.tr(),
      confirmLabel: LocaleKeys.financeRefundConfirm.tr(),
      confirmIcon: AppIcons.undo2,
    );
    if (isConfirmed && context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.financeRefundTitle.tr()),
      body: FinanceSummaryBodyWidget(
        statusIcon: AppIcons.clockAlert,
        statusLabel: LocaleKeys.financeRefundAwaitingYou.tr(),
        amount: formatMoney(1500),
        line: LocaleKeys.financeSampleHallNov2.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.calendar,
            label: LocaleKeys.financeRefundBooking.tr(),
            value: LocaleKeys.financeSampleDelta.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.financeRefundCancellation.tr(),
            value: LocaleKeys.financeSampleThreeHoursBefore.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.messageSquareWarning,
            label: LocaleKeys.financeRefundReason.tr(),
            value: LocaleKeys.financeSamplePostponed.tr(),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.financeRefundHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.financeRefundRejectWithReason.tr(),
          icon: AppIcons.ban,
          onPressed: () => context.pop(),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.financeRefundAccept.tr(),
          icon: AppIcons.circleCheck,
          onPressed: () => _accept(context),
        ),
      ),
    );
  }
}
