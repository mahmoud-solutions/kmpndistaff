import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_back_row.dart';
import '../../../../../core/widgets/app_messages.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../helpers/residents_helpers.dart';
import '../../manger/cubits/residents_inbox_category_cubit/residents_inbox_category_cubit.dart';
import '../../manger/cubits/residents_inbox_category_cubit/residents_inbox_category_state.dart';
import 'widgets/residents_inbox_category_view_body.dart';

class ResidentsInboxCategoryScreen extends StatelessWidget {
  const ResidentsInboxCategoryScreen({super.key, required this.kind});

  final String kind;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ResidentsInboxCategoryCubit,
        ResidentsInboxCategoryState>(
      listener: (context, state) {
        if (state is ResidentsInboxCategoryDecisionFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is ResidentsInboxCategoryDecisionSuccessState) {
          context.showAppMessage(state.isApproved
              ? LocaleKeys.residentsBackendHouseholdApproved.tr()
              : LocaleKeys.residentsBackendHouseholdRejected.tr());
          context.read<ResidentsInboxCategoryCubit>().getRows();
        }
      },
      child: AppScaffold(
        backRow: AppBackRow(title: getInboxCategoryTitle(kind)),
        body: ResidentsInboxCategoryViewBody(kind: kind),
      ),
    );
  }
}
