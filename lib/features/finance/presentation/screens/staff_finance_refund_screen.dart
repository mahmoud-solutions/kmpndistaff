import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/finance_backend_entities.dart';
import '../../domain/usecases/accept_refund_exception.dart';
import '../../domain/usecases/get_refund_detail.dart';
import '../../domain/usecases/reject_refund_exception.dart';
import '../widgets/finance_shared/finance_summary_body_widget.dart';

class StaffFinanceRefundScreen extends StatelessWidget {
  const StaffFinanceRefundScreen({super.key, required this.refundId});

  final String refundId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.financeRefundTitle.tr());
    final languageCode = context.locale.languageCode;
    return AppLoadView<FinanceRefundDetailEntity>(
      load: () => serviceLocator<GetRefundDetail>()(refundId),
      backRow: backRow,
      builder: (context, refund, reload) => AppBackendAction(
        builder: (context, isBusy, send) => AppScaffold(
          backRow: backRow,
          body: FinanceSummaryBodyWidget(
            statusIcon: switch (refund.status) {
              'rejected' => AppIcons.ban,
              'completed' || 'approved' => AppIcons.circleCheck,
              _ => AppIcons.clockAlert,
            },
            statusLabel: switch (refund.status) {
              'rejected' => LocaleKeys.financeBackendRefundRejected.tr(),
              'completed' => LocaleKeys.financeBackendRefundCompleted.tr(),
              'approved' => LocaleKeys.financeBackendRefundApproved.tr(),
              _ => LocaleKeys.financeRefundAwaitingYou.tr(),
            },
            amount: formatMoney(refund.amountPiastres / 100),
            line: [refund.requestedByName, refund.receiptNumber]
                .whereType<String>()
                .join(' · '),
            facts: [
              if (refund.facilityTitle case final facility?)
                AppInfoLineData(
                  icon: AppIcons.calendar,
                  label: LocaleKeys.financeRefundBooking.tr(),
                  value: [
                    facility,
                    if (refund.bookingStartsAt case final startsAt?)
                      dayAndDateOf(startsAt, languageCode),
                  ].join(' · '),
                ),
              if (refund.cancelledAt case final cancelledAt?)
                AppInfoLineData(
                  icon: AppIcons.clock,
                  label: LocaleKeys.financeRefundCancellation.tr(),
                  value: formatClock(clockOf(cancelledAt)),
                ),
              if (refund.customerReason ?? refund.reason case final reason?)
                AppInfoLineData(
                  icon: AppIcons.messageSquareWarning,
                  label: LocaleKeys.financeRefundReason.tr(),
                  value: reason,
                ),
            ],
          ),
          pinned: refund.status == 'pending' || refund.status == 'requested' //
              ? AppPinnedActions(
                  secondary: AppSecondaryButton(
                    label: LocaleKeys.financeBackendRejectRefund.tr(),
                    icon: AppIcons.ban,
                    onPressed: isBusy
                        ? null
                        : () => send(
                              () => serviceLocator<RejectRefundException>()(
                                RejectRefundExceptionParams(
                                  refundId: refund.refundId,
                                  reason: LocaleKeys
                                      .financeBackendRefundRejectReason
                                      .tr(),
                                ),
                              ),
                              onSuccess: (_) {
                                context.showAppMessage(LocaleKeys
                                    .financeBackendRefundRejectedDone
                                    .tr());
                                context.pop();
                              },
                            ),
                  ),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.financeBackendAcceptRefund.tr(),
                    icon: AppIcons.check,
                    isLoading: isBusy,
                    onPressed: () => send(
                      () => serviceLocator<AcceptRefundException>()(
                        refund.refundId,
                      ),
                      onSuccess: (_) {
                        context.showAppMessage(
                            LocaleKeys.financeBackendRefundAccepted.tr());
                        context.pop();
                      },
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
