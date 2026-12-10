import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/finance_amount_row_entity.dart';
import '../../domain/entities/finance_backend_entities.dart';
import '../../domain/entities/finance_decision_entity.dart';
import '../../domain/entities/finance_decision_kind.dart';
import '../../domain/usecases/get_finance_home.dart';
import '../../domain/usecases/get_finance_rows.dart';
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
          decisions: [
            if (home.pendingRefunds > 0)
              FinanceDecisionEntity(
                id: 'refunds',
                kind: FinanceDecisionKind.refund,
                icon: AppIcons.undo2,
                title: LocaleKeys.financeBackendRefunds.tr(namedArgs: {
                  'count': ltrIsolate('${home.pendingRefunds}'),
                }),
                line: LocaleKeys.financeBackendDecide.tr(),
              ),
            if (home.pendingDisputes > 0)
              FinanceDecisionEntity(
                id: 'disputes',
                kind: FinanceDecisionKind.dispute,
                icon: AppIcons.messageSquare,
                title: LocaleKeys.financeBackendDisputes.tr(namedArgs: {
                  'count': ltrIsolate('${home.pendingDisputes}'),
                }),
                line: LocaleKeys.financeBackendDecide.tr(),
              ),
            if (home.pendingRegistrations > 0)
              FinanceDecisionEntity(
                id: 'registrations',
                kind: FinanceDecisionKind.registration,
                icon: AppIcons.userPlus,
                title: LocaleKeys.financeBackendRegistrations.tr(namedArgs: {
                  'count': ltrIsolate('${home.pendingRegistrations}'),
                }),
                line: LocaleKeys.financeBackendDecide.tr(),
              ),
          ],
          onOverduePressed: () => context.push(FinanceRoutes.overdue),
          onDecisionPressed: (decision) {
            switch (decision.kind) {
              case FinanceDecisionKind.refund:
                context.go(FinanceRoutes.refunds);
              case FinanceDecisionKind.dispute:
                context.push(FinanceRoutes.disputes);
              case FinanceDecisionKind.registration:
                context.go(FinanceRoutes.invoices);
            }
          },
          onIssuePressed: () => context.push(FinanceRoutes.issue),
        ),
      ),
    );
  }
}

/// Invoices, payments or refunds with a backend, with their filters.
class StaffFinanceListScreen extends StatefulWidget {
  const StaffFinanceListScreen({super.key, required this.kind});

  final FinanceListKind kind;

  @override
  State<StaffFinanceListScreen> createState() => _StaffFinanceListScreenState();
}

class _StaffFinanceListScreenState extends State<StaffFinanceListScreen> {
  late int _filterIndex = widget.kind == FinanceListKind.invoices ? 1 : 0;

  List<String> get _filterCodes => switch (widget.kind) {
        FinanceListKind.invoices => const ['due', 'overdue', 'paid'],
        FinanceListKind.payments => const ['today', 'week'],
        FinanceListKind.refunds => const ['pending', 'automatic', 'rejected'],
      };

  List<String> get _filterLabels => switch (widget.kind) {
        FinanceListKind.invoices => [
            LocaleKeys.financeInvoicesDue.tr(),
            LocaleKeys.financeInvoicesOverdue.tr(),
            LocaleKeys.financeInvoicesPaid.tr(),
          ],
        FinanceListKind.payments => [
            LocaleKeys.commonToday.tr(),
            LocaleKeys.financePaymentsWeek.tr(),
          ],
        FinanceListKind.refunds => [
            LocaleKeys.financeRefundsPending.tr(),
            LocaleKeys.financeRefundsAutomatic.tr(),
            LocaleKeys.financeRefundsRejected.tr(),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final filter = _filterCodes[_filterIndex];
    final (title, subtitle, icon) = switch (widget.kind) {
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
    return AppLoadView<List<FinanceRowEntity>>(
      key: ValueKey(filter),
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetFinanceRows>()(GetFinanceRowsParams(
          compoundId: compoundId,
          kind: widget.kind,
          filter: filter,
        )),
      ),
      hasTabBar: true,
      builder: (context, rows, reload) => AppScaffold(
        hasTabBar: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FinanceAmountListBodyWidget(
              title: title,
              subtitle: subtitle,
              filters: _filterLabels,
              initialFilterIndex: _filterIndex,
              onFilterSelected: (index) => setState(() => _filterIndex = index),
              onRowPressed: widget.kind == FinanceListKind.refunds
                  ? (row) => context.push(FinanceRoutes.refund(row.id))
                  : null,
              rows: [
                for (final row in rows)
                  FinanceAmountRowEntity(
                    id: row.id,
                    icon: icon,
                    title: row.title,
                    line: row.line,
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
      ),
    );
  }
}
