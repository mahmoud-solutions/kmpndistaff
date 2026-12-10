import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/finance_decision_entity.dart';
import '../../domain/entities/finance_decision_kind.dart';
import '../finance_routes.dart';
import '../widgets/finance_home/finance_home_body.dart';

class FinanceHomeScreen extends StatelessWidget {
  const FinanceHomeScreen({super.key});

  List<FinanceDecisionEntity> get _decisions => [
        FinanceDecisionEntity(
          id: 'delta-hall',
          kind: FinanceDecisionKind.refund,
          icon: AppIcons.undo2,
          title: LocaleKeys.financeSampleRefundTitle
              .tr(namedArgs: {'amount': formatMoney(1500)}),
          line: LocaleKeys.financeSampleRefundLine.tr(),
        ),
        FinanceDecisionEntity(
          id: 'flat-6b-late-fee',
          kind: FinanceDecisionKind.dispute,
          icon: AppIcons.messageSquareWarning,
          title: LocaleKeys.financeSampleDisputeTitle
              .tr(namedArgs: {'amount': formatMoney(200)}),
          line: LocaleKeys.financeSampleDisputeLine.tr(),
        ),
        FinanceDecisionEntity(
          id: 'youssef-nabil',
          kind: FinanceDecisionKind.registration,
          icon: AppIcons.badgeCheck,
          title: LocaleKeys.financeSampleRegistrationTitle.tr(),
          line: LocaleKeys.financeSampleRegistrationLine.tr(),
        ),
      ];

  void _open(BuildContext context, FinanceDecisionEntity decision) {
    switch (decision.kind) {
      case FinanceDecisionKind.refund:
        context.push(FinanceRoutes.homeRefund(decision.id));
      case FinanceDecisionKind.dispute:
        context.push(FinanceRoutes.homeDispute(decision.id));
      case FinanceDecisionKind.registration:
        context.push(FinanceRoutes.registration(decision.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: FinanceHomeBody(
        staffName: LocaleKeys.rolesFinanceStaff.tr(),
        roleLine: LocaleKeys.rolesFinanceTitle.tr(),
        collectionRate: ltrIsolate('77%'),
        overdueUnits: 31,
        decisions: _decisions,
        onOverduePressed: () => context.go(FinanceRoutes.invoices),
        onDecisionPressed: (decision) => _open(context, decision),
        onIssuePressed: () => context.push(FinanceRoutes.issue),
      ),
    );
  }
}
