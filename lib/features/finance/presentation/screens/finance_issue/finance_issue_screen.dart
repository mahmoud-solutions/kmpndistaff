import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_back_row.dart';
import '../../../../../core/widgets/app_messages.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../finance_routes.dart';
import '../../manger/cubits/finance_issue_cubit/finance_issue_cubit.dart';
import '../../manger/cubits/finance_issue_cubit/finance_issue_state.dart';
import 'widgets/finance_issue_view_body.dart';

class FinanceIssueScreen extends StatelessWidget {
  const FinanceIssueScreen({super.key});

  Future<void> _confirmIssue(BuildContext context, int count) async {
    final cubit = context.read<FinanceIssueCubit>();
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.filePlus,
      title: LocaleKeys.financeIssueConfirmTitle
          .tr(namedArgs: {'count': ltrIsolate('$count')}),
      message: LocaleKeys.financeIssueConfirmLine.tr(),
      confirmLabel: LocaleKeys.financeIssueConfirm.tr(),
      confirmIcon: AppIcons.check,
      cancelLabel: LocaleKeys.commonBack.tr(),
    );
    if (isConfirmed) cubit.postIssue();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FinanceIssueCubit, FinanceIssueState>(
      listener: (context, state) {
        if (state is FinanceIssueFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is FinanceIssueIssueSuccessState) {
          context.showAppMessage(LocaleKeys.financeBackendInvoicesIssued.tr());
          context.go(FinanceRoutes.invoices);
        }
      },
      builder: (context, state) {
        final count = state.form.preview?.count ?? 0;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.financeHomeIssueInvoices.tr()),
          body: const FinanceIssueViewBody(),
          pinned: AppPinnedActions(
            primary: AppPrimaryButton(
              label: LocaleKeys.financeIssueIssueCount
                  .tr(namedArgs: {'count': ltrIsolate('$count')}),
              icon: AppIcons.filePlus,
              isLoading: state is FinanceIssueIssueLoadingState,
              onPressed: count == 0 || state.form.isPreviewLoading
                  ? null
                  : () => _confirmIssue(context, count),
            ),
          ),
        );
      },
    );
  }
}
