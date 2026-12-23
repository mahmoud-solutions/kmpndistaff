import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/helpers/load_all.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/presentation/selection_cubit.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/finance_amount_row_entity.dart';
import '../../domain/entities/finance_backend_entities.dart';
import '../../domain/entities/finance_decision_entity.dart';
import '../../domain/entities/finance_decision_kind.dart';
import '../../domain/usecases/get_finance_home.dart';
import '../../domain/usecases/get_finance_rows.dart';
import '../../helpers/finance_helpers.dart'; //
import '../finance_routes.dart';
import '../widgets/finance_home/finance_home_body.dart';
import '../widgets/finance_shared/finance_amount_list_body_widget.dart';

/// The finance home with a backend (`finance_home`): collection rate, late
/// units and what waits for a decision (opens the matching list).
class StaffFinanceHomeScreen extends StatelessWidget {
  const StaffFinanceHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<FinanceHomeEntity>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetFinanceHome>()(compoundId)),
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1), //
      builder: (context, home, reload) => AppScaffold(
        surface: AppSurface.dark,
        hasTabBar: true,
        extendsBehindStatusBar: true,
        body: FinanceHomeBody(
          staffName: StaffCompound.nameOr(
            LocaleKeys.rolesFinanceTitle.tr(),
            languageCode: context.locale.languageCode,
          ),
          roleLine: LocaleKeys.rolesFinanceTitle.tr(),
          collectionRate: ltrIsolate('${home.collectionPercent}%'),
          overdueUnits: home.lateUnits,
          decisions: [ //
            FinanceDecisionEntity( //
              id: 'refunds', //
              kind: FinanceDecisionKind.refund, //
              icon: AppIcons.undo2, //
              title: LocaleKeys.financeHomeTilesRefunds.tr(), //
              line: '', //
              count: home.pendingRefunds, //
            ), //
            FinanceDecisionEntity( //
              id: 'disputes', //
              kind: FinanceDecisionKind.dispute, //
              icon: AppIcons.messageSquareWarning, //
              title: LocaleKeys.financeHomeTilesDisputes.tr(), //
              line: '', //
              count: home.pendingDisputes, //
            ), //
            FinanceDecisionEntity( //
              id: 'registrations', //
              kind: FinanceDecisionKind.registration, //
              icon: AppIcons.userPlus, //
              title: LocaleKeys.financeHomeTilesRegistrations.tr(), //
              line: '', //
              count: home.pendingRegistrations, //
            ), //
          ], //
          onOverduePressed: () => context.push(FinanceRoutes.overdue),
          onDecisionPressed: (decision) async { //
            switch (decision.kind) {
              case FinanceDecisionKind.refund:
                context.go(FinanceRoutes.refunds);
              case FinanceDecisionKind.dispute:
                await context.push(FinanceRoutes.disputes); //
                await reload(); //
              case FinanceDecisionKind.registration:
                await context.push(FinanceRoutes.registrations); //
                await reload(); //
            }
          },
          onNotificationsPressed: () => //
              context.push(FinanceRoutes.notifications), //
          onCollectionPressed: () => context.push(FinanceRoutes.reports), //
          onIssuePressed: () => context.push(FinanceRoutes.issue),
        ),
      ),
    );
  }
}

/// Invoices, payments or refunds with a backend, with their filters.
class StaffFinanceListScreen extends StatelessWidget {
  const StaffFinanceListScreen({super.key, required this.kind});

  final FinanceListKind kind;

  static String _methodLabel(String? code) => switch (code) {
        'card' => LocaleKeys.financeBackendMethodCard.tr(),
        'wallet' => LocaleKeys.financeBackendMethodWallet.tr(),
        'apple_pay' => 'Apple Pay',
        'google_pay' => 'Google Pay',
        'deposit' => LocaleKeys.financeBackendMethodDeposit.tr(),
        _ => '',
      };

  static String _purposeLabel(String? code) => switch (code) {
        'bills' => LocaleKeys.financeBackendPurposeBills.tr(),
        'booking' => LocaleKeys.financeBackendPurposeBooking.tr(),
        'deposit_topup' => LocaleKeys.financeBackendPurposeTopup.tr(),
        _ => '',
      };

  static String _refundReasonLabel(String? code) => switch (code) {
        'booking_free_cancel' =>
          LocaleKeys.financeBackendRefundFreeCancel.tr(),
        'facility_closed' => LocaleKeys.financeBackendRefundFacilityClosed.tr(),
        'booking_expired' => LocaleKeys.financeBackendRefundExpired.tr(),
        'exception_approved' || 'other' =>
          LocaleKeys.financeBackendRefundException.tr(),
        'dispute' => LocaleKeys.financeBackendRefundDispute.tr(),
        _ => '',
      };

  String _lineOf(FinanceRowEntity row) {
    final at = row.happenedAt;
    final parts = switch (kind) {
      FinanceListKind.invoices => [row.line],
      FinanceListKind.payments => [
          if (row.status == 'failed') LocaleKeys.financeBackendPaymentFailed.tr(),
          _purposeLabel(row.purpose),
          _methodLabel(row.method),
          if (at != null) formatClock(clockOf(at)),
        ],
      FinanceListKind.refunds => [
          _refundReasonLabel(row.reason),
          row.line,
        ],
    };
    return parts.where((part) => part.isNotEmpty).join(' · ');
  }

  List<String> get _filterCodes => switch (kind) {
        FinanceListKind.invoices => const ['due', 'overdue', 'paid'],
        FinanceListKind.payments => financePaymentRangeCodes, //
        FinanceListKind.refunds => const ['pending', 'automatic', 'rejected'],
      };

  List<String> get _filterLabels => switch (kind) {
        FinanceListKind.invoices => [
            LocaleKeys.financeInvoicesDue.tr(),
            LocaleKeys.financeInvoicesOverdue.tr(),
            LocaleKeys.financeInvoicesPaid.tr(),
          ],
        FinanceListKind.payments => [
            LocaleKeys.commonToday.tr(),
            LocaleKeys.financePaymentsWeek.tr(),
            LocaleKeys.financePaymentV2Month.tr(), //
            LocaleKeys.commonAll.tr(), //
          ],
        FinanceListKind.refunds => [
            LocaleKeys.financeRefundsPending.tr(),
            LocaleKeys.financeRefundsAutomatic.tr(),
            LocaleKeys.financeRefundsRejected.tr(),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, icon) = switch (kind) {
      FinanceListKind.invoices => (
          LocaleKeys.financeInvoicesTitle.tr(),
          LocaleKeys.financeInvoicesSubtitle.tr(),
          AppIcons.fileText,
        ),
      FinanceListKind.payments => (
          LocaleKeys.financePaymentsTitle.tr(),
          LocaleKeys.financePaymentsSubtitle.tr(),
          AppIcons.creditCard,
        ),
      FinanceListKind.refunds => (
          LocaleKeys.financeRefundsTitle.tr(),
          LocaleKeys.financeRefundsSubtitle.tr(),
          AppIcons.undo2,
        ),
    };
    final codes = _filterCodes;
    final labels = _filterLabels;
    return AppLoadView<List<List<FinanceRowEntity>>>(
      load: () => StaffCompound.run(
        (compoundId) => loadAll([
          for (final filter in codes)
            serviceLocator<GetFinanceRows>()(GetFinanceRowsParams(
              compoundId: compoundId,
              kind: kind,
              filter: filter,
            )),
        ]),
      ),
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) =>
            SelectionCubit(kind == FinanceListKind.invoices ? 1 : 0),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
        final rows = lists[filterIndex];
        return AppScaffold(
        hasTabBar: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FinanceAmountListBodyWidget(
              title: title,
              subtitle: subtitle,
              filters: [
                for (var i = 0; i < labels.length; i++)
                  '${labels[i]} ${ltrIsolate('${lists[i].length}')}',
              ],
              initialFilterIndex: filterIndex,
              onFilterSelected: context.read<SelectionCubit>().select,
              onRowPressed: (row) async { //
                await context.push(switch (kind) { //
                  FinanceListKind.invoices => FinanceRoutes.invoice(row.id), //
                  FinanceListKind.payments => FinanceRoutes.payment(row.id), //
                  FinanceListKind.refunds => FinanceRoutes.refund(row.id), //
                }); //
                await reload(); //
              }, //
              rows: [
                for (final row in rows)
                  FinanceAmountRowEntity(
                    id: row.id,
                    icon: icon,
                    title: row.title,
                    line: _lineOf(row),
                    amount: formatMoney(row.amountPiastres / 100),
                  ),
              ],
            ),
            if (rows.isEmpty)
              AppStatusBody.message(
                icon: icon,
                title: LocaleKeys.financeBackendNone.tr(),
                line: '',
              ),
          ],
        ),
      );
          },
        ),
      ),
    );
  }
}
