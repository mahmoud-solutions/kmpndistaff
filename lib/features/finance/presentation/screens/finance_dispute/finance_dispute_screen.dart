import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_back_row.dart';
import '../../../../../core/widgets/app_messages.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../helpers/finance_helpers.dart';
import '../../manger/cubits/finance_dispute_cubit/finance_dispute_cubit.dart';
import '../../manger/cubits/finance_dispute_cubit/finance_dispute_state.dart';
import 'widgets/finance_dispute_view_body.dart';

class FinanceDisputeScreen extends StatelessWidget {
  const FinanceDisputeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FinanceDisputeCubit>();
    return BlocConsumer<FinanceDisputeCubit, FinanceDisputeState>(
      listener: (context, state) {
        if (state is FinanceDisputeSendFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is FinanceDisputeSendSuccessState) {
          context.showAppMessage(LocaleKeys.financeBackendDisputeSent.tr());
          context.pop(true);
        }
      },
      builder: (context, state) {
        final detail = state.detail;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.financeDisputeTitle.tr()),
          body: const FinanceDisputeViewBody(),
          pinned: detail == null || getIsDisputeAnswered(detail)
              ? null
              : AppPinnedActions(
                  explanation: LocaleKeys.financeDisputeHint.tr(namedArgs: {
                    'name': detail.submitterName ?? detail.unitName ?? '',
                  }),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.financeDisputeSend.tr(),
                    icon: AppIcons.send,
                    isLoading: state is FinanceDisputeSendLoadingState,
                    onPressed: cubit.postDecision,
                  ),
                ),
        );
      },
    );
  }
}
