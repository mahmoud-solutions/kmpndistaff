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
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../domain/entities/residents_backend_entities.dart';
import '../../manger/cubits/residents_unit_suspension_cubit/residents_unit_suspension_cubit.dart';
import '../../manger/cubits/residents_unit_suspension_cubit/residents_unit_suspension_state.dart';
import 'widgets/residents_unit_suspension_view_body.dart';

class ResidentsUnitSuspensionScreen extends StatelessWidget {
  const ResidentsUnitSuspensionScreen(
      {super.key, required this.unitId, this.unitRow});

  final int unitId;
  final UnitRowEntity? unitRow;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ResidentsUnitSuspensionCubit>();
    return BlocConsumer<ResidentsUnitSuspensionCubit,
        ResidentsUnitSuspensionState>(
      listener: (context, state) {
        if (state is ResidentsUnitSuspensionSaveFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is ResidentsUnitSuspensionSaveSuccessState) {
          context.showAppMessage(state.isLifted
              ? LocaleKeys.residentsBackendSuspensionLifted.tr()
              : LocaleKeys.residentsBackendUnitSuspended.tr());
          context.pop(true);
        }
      },
      builder: (context, state) {
        final activeSuspension = state.activeSuspension;
        final isBusy = state is ResidentsUnitSuspensionSaveLoadingState;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.residentsUnitSuspend.tr()),
          body: ResidentsUnitSuspensionViewBody(unitId: unitId, unitRow: unitRow),
          pinned: state is ResidentsUnitSuspensionSuccessState ||
                  state is ResidentsUnitSuspensionSaveLoadingState ||
                  state is ResidentsUnitSuspensionSaveFailureState
              ? AppPinnedActions(
                  explanation: LocaleKeys.residentsSuspendHint.tr(),
                  secondary: activeSuspension == null
                      ? null
                      : AppSecondaryButton(
                          label: LocaleKeys.residentsBackendLiftSuspension.tr(),
                          icon: AppIcons.check,
                          onPressed: isBusy
                              ? null
                              : () => cubit
                                  .deleteUnitSuspension(activeSuspension.id),
                        ),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.residentsUnitSuspend.tr(),
                    icon: AppIcons.circlePause,
                    isLoading: isBusy,
                    onPressed: cubit.postUnitSuspension,
                  ),
                )
              : null,
        );
      },
    );
  }
}
