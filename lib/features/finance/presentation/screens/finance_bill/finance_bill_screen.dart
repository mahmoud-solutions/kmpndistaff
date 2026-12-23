import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_back_row.dart';
import '../../../../../core/widgets/app_messages.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../helpers/finance_helpers.dart';
import '../../manger/cubits/finance_bill_cubit/finance_bill_cubit.dart';
import '../../manger/cubits/finance_bill_cubit/finance_bill_state.dart';
import 'widgets/finance_bill_view_body.dart';

class FinanceBillScreen extends StatelessWidget {
  const FinanceBillScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FinanceBillCubit>();
    return BlocConsumer<FinanceBillCubit, FinanceBillState>(
      listener: (context, state) {
        if (state is FinanceBillRemindFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is FinanceBillRemindSuccessState) {
          context.showAppMessage(LocaleKeys.financeBillV2RemindedDone.tr());
          cubit.getBill();
        }
      },
      builder: (context, state) {
        final bill = state.bill;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.financeBillV2Title.tr()),
          body: const FinanceBillViewBody(),
          pinned: bill == null || !getCanRemindBill(bill)
              ? null
              : AppPinnedActions(
                  primary: AppPrimaryButton(
                    label: LocaleKeys.financeBillV2Remind.tr(),
                    icon: AppIcons.bell,
                    isLoading: state is FinanceBillRemindLoadingState,
                    onPressed: cubit.postReminder,
                  ),
                ),
        );
      },
    );
  }
}
