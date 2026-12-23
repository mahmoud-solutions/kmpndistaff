import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../../core/widgets/app_status_body.dart';
import '../../../../helpers/finance_helpers.dart';
import '../../../finance_routes.dart';
import '../../../manger/cubits/finance_registrations_cubit/finance_registrations_cubit.dart';
import '../../../manger/cubits/finance_registrations_cubit/finance_registrations_state.dart';

class FinanceRegistrationsViewBody extends StatelessWidget {
  const FinanceRegistrationsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FinanceRegistrationsCubit>();
    return BlocBuilder<FinanceRegistrationsCubit, FinanceRegistrationsState>(
      builder: (context, state) => switch (state) {
        FinanceRegistrationsInitialState() ||
        FinanceRegistrationsLoadingState() =>
          const AppStatusBody.loading(),
        FinanceRegistrationsEmptyState() => AppStatusBody.message(
            icon: AppIcons.userPlus,
            title: LocaleKeys.financeRegistrationsEmpty.tr(),
            line: LocaleKeys.financeRegistrationsSubtitle.tr(),
          ),
        FinanceRegistrationsFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.financeRegistrationsTitle.tr(),
            line: message,
          ),
        FinanceRegistrationsSuccessState(:final rows) => Padding(
            padding: AppSpace.screenHorizontal,
            child: AppSpacedColumn(
              children: [
                for (final row in rows)
                  AppListRowCard(
                    icon: AppIcons.userPlus,
                    title: row.profileName ?? row.unitName ?? '',
                    subtitle: [
                      row.unitName,
                      getRelationshipText(row.relationship),
                      getRegistrationDuesText(row.openDuesPiastres),
                    ].whereType<String>().join(' · '),
                    onTap: () async {
                      await context.push(
                          FinanceRoutes.registration(row.registrationId));
                      await cubit.getRegistrations();
                    },
                  ),
              ],
            ),
          ),
      },
    );
  }
}
