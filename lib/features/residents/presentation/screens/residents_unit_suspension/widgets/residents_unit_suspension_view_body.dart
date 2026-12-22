import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_choice_data.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_status_body.dart';
import '../../../../domain/entities/residents_backend_entities.dart';
import '../../../../helpers/residents_helpers.dart';
import '../../../manger/cubits/residents_unit_suspension_cubit/residents_unit_suspension_cubit.dart';
import '../../../manger/cubits/residents_unit_suspension_cubit/residents_unit_suspension_state.dart';
import '../../../widgets/residents_suspend/residents_suspend_body.dart';

class ResidentsUnitSuspensionViewBody extends StatelessWidget {
  const ResidentsUnitSuspensionViewBody(
      {super.key, required this.unitId, this.unitRow});

  final int unitId;
  final UnitRowEntity? unitRow;

  Future<void> _pickStartsOn(BuildContext context) async {
    final cubit = context.read<ResidentsUnitSuspensionCubit>();
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: cubit.state.startsOn,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today.add(const Duration(days: 365 * 3)),
    );
    if (picked != null) cubit.putStartsOn(picked);
  }

  Future<void> _pickEndsOn(BuildContext context) async {
    final cubit = context.read<ResidentsUnitSuspensionCubit>();
    final startsOn = cubit.state.startsOn;
    final picked = await showDatePicker(
      context: context,
      initialDate: cubit.state.endsOn ?? startsOn,
      firstDate: startsOn,
      lastDate: startsOn.add(const Duration(days: 365 * 5)),
    );
    cubit.putEndsOn(picked);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ResidentsUnitSuspensionCubit>();
    return BlocBuilder<ResidentsUnitSuspensionCubit,
        ResidentsUnitSuspensionState>(
      builder: (context, state) => switch (state) {
        ResidentsUnitSuspensionInitialState() ||
        ResidentsUnitSuspensionLoadingState() =>
          const AppStatusBody.loading(),
        ResidentsUnitSuspensionFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.residentsUnitSuspend.tr(),
            line: message,
          ),
        _ => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.activeSuspension case final suspension?) ...[
                Padding(
                  padding: AppSpace.screenHorizontal,
                  child: AppListRowCard(
                    icon: AppIcons.circlePause,
                    title: getUnitSuspensionLine(suspension),
                    showsChevron: false,
                  ),
                ),
                Gap.h12,
              ],
              ResidentsSuspendBody(
                unitName: unitRow?.name ?? '#$unitId',
                unitLine: unitRow?.primaryResident ?? '',
                reasons: [
                  AppChoiceData(
                    icon: AppIcons.paintRoller,
                    title: LocaleKeys.residentsSuspendFinishing.tr(),
                    line: LocaleKeys.residentsSuspendFinishingLine.tr(),
                  ),
                  AppChoiceData(
                    icon: AppIcons.scale,
                    title: LocaleKeys.residentsSuspendDispute.tr(),
                    line: LocaleKeys.residentsSuspendDisputeLine.tr(),
                  ),
                  AppChoiceData(
                    icon: AppIcons.building2,
                    title: LocaleKeys.residentsSuspendUnsold.tr(),
                    line: LocaleKeys.residentsSuspendUnsoldLine.tr(),
                  ),
                ],
                fromDate: cubit.fromController.text,
                toDate: cubit.toController.text,
                initialReasonIndex: state.kindIndex,
                onReasonSelected: cubit.selectKind,
                fromController: cubit.fromController,
                toController: cubit.toController,
                toHint: LocaleKeys.residentsBackendSuspendOpenEnded.tr(),
                onFromPressed: () => _pickStartsOn(context),
                onToPressed: () => _pickEndsOn(context),
              ),
            ],
          ),
      },
    );
  }
}
