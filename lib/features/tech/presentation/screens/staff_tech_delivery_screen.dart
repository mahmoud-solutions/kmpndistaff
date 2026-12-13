import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/call_contact.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../desk/domain/entities/desk_backend_entities.dart';
import '../../../desk/domain/usecases/get_parcels.dart';
import '../../domain/entities/tech_work_order_entity.dart';
import '../../domain/usecases/finish_work_order.dart';
import '../../domain/usecases/get_tech_task.dart';
import '../../domain/usecases/mark_parcel_picked_up.dart';
import '../cubit/tech_refresh_cubit.dart';
import '../tech_routes.dart';
import '../widgets/tech_delivery/tech_delivery_body.dart';

class StaffTechDeliveryScreen extends StatefulWidget {
  const StaffTechDeliveryScreen({super.key, required this.taskId});

  final String taskId;

  @override
  State<StaffTechDeliveryScreen> createState() =>
      _StaffTechDeliveryScreenState();
}

class _StaffTechDeliveryScreenState extends State<StaffTechDeliveryScreen> {
  bool _pickedUp = false;

  ResultFuture<(TechWorkOrderEntity, List<DeskParcelRowEntity>)> _load() async {
    final taskResult = await serviceLocator<GetTechTask>()(widget.taskId);
    final parcelsResult = await StaffCompound.run(
      (compoundId) => serviceLocator<GetParcels>()(
        GetParcelsParams(
          compoundId: compoundId,
          status: DeskParcelStatus.onTheWay,
        ),
      ),
    );
    return taskResult.map(
      (order) => (order, parcelsResult.getOrElse((_) => const [])),
    );
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techDeliveryTitle.tr());
    return AppLoadView<(TechWorkOrderEntity, List<DeskParcelRowEntity>)>(
      load: _load,
      backRow: backRow,
      builder: (context, data, reload) {
        final (order, parcels) = data;
        final parcel = parcels.firstOrNull;
        final residentName = order.residentName ??
            order.unitName ??
            LocaleKeys.techDeliveryTitle.tr();
        final destination =
            order.unitName ?? order.place ?? LocaleKeys.techDeliveryTitle.tr();
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: TechDeliveryBody(
              title: LocaleKeys.techDeliveryParcelFor
                  .tr(namedArgs: {'name': residentName}),
              line: order.description ?? order.title ?? '',
              facts: [
                AppInfoLineData(
                  icon: AppIcons.inbox,
                  label: LocaleKeys.techDeliveryFrom.tr(),
                  value: LocaleKeys.rolesDeskPost.tr(),
                ),
                AppInfoLineData(
                  icon: AppIcons.house,
                  label: LocaleKeys.techDeliveryTo.tr(),
                  value: destination,
                ),
              ],
              residentLetter: firstLetter(residentName),
              residentName: residentName,
              onCallPressed: () =>
                  callContact(context, order.residentPhone),
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.techDeliveryHint
                  .tr(namedArgs: {'name': residentName}),
              secondary: parcel != null && !_pickedUp
                  ? AppSecondaryButton(
                      label: LocaleKeys.techDeliveryPickedUp.tr(),
                      icon: AppIcons.packageCheck,
                      onPressed: isBusy
                          ? null
                          : () => send(
                                () => serviceLocator<MarkParcelPickedUp>()(
                                    parcel.id),
                                onSuccess: (_) {
                                  setState(() => _pickedUp = true);
                                  context.showAppMessage(LocaleKeys
                                      .techBackendParcelPickedUp
                                      .tr());
                                },
                              ),
                    )
                  : null,
              primary: AppPrimaryButton(
                label: _pickedUp || parcel == null
                    ? LocaleKeys.techBackendDeliverDone.tr()
                    : LocaleKeys.techDeliveryPickedUp.tr(),
                icon: AppIcons.check,
                isLoading: isBusy,
                onPressed: () {
                  if (!_pickedUp && parcel != null) {
                    send(
                      () => serviceLocator<MarkParcelPickedUp>()(parcel.id),
                      onSuccess: (_) {
                        setState(() => _pickedUp = true);
                        context.showAppMessage(
                            LocaleKeys.techBackendParcelPickedUp.tr());
                      },
                    );
                    return;
                  }
                  send(
                    () => serviceLocator<FinishWorkOrder>()(
                      FinishWorkOrderParams(
                        id: order.id,
                        solved: true,
                        note: '',
                        version: order.version,
                      ),
                    ),
                    onSuccess: (_) {
                      context.showAppMessage(
                          LocaleKeys.techBackendDeliverDone.tr());
                      serviceLocator<TechRefreshCubit>().tasksChanged();
                      context.go(TechRoutes.tasks);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
