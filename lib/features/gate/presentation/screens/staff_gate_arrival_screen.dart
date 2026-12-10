import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/gate_arrival_entity.dart';
import '../../domain/entities/gate_arrival_kind.dart';
import '../../domain/entities/gate_courier_entities.dart';
import '../../domain/entities/gate_fact_entity.dart';
import '../../domain/usecases/get_expected_couriers.dart';
import '../../domain/usecases/record_courier_exit.dart';
import '../backend/gate_backend_context.dart';
import '../gate_routes.dart';
import '../widgets/gate_arrival/gate_arrival_actions_widget.dart';
import '../widgets/gate_arrival/gate_arrival_body.dart';

class StaffGateArrivalScreen extends StatelessWidget {
  const StaffGateArrivalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.gateResultTitle.tr());
    return AppLoadView<List<GateExpectedCourierEntity>>(
      load: () => GateBackendContext.withCompound(
        (compoundId) => serviceLocator<GetExpectedCouriers>()(compoundId),
      ),
      backRow: backRow,
      builder: (context, couriers, reload) {
        final courier = couriers.firstOrNull;
        if (courier == null) {
          return AppScaffold(
            backRow: backRow,
            body: AppStatusBody.message(
              icon: AppIcons.package,
              title: LocaleKeys.gateBackendNoExpectedCouriers.tr(),
              line: '',
            ),
          );
        }
        final windowEnd = courier.windowEndsAt == null
            ? '--'
            : formatClock(clockOf(courier.windowEndsAt!));
        final arrival = GateArrivalEntity(
          kind: GateArrivalKind.delivery,
          heroLine: courier.shopName ?? courier.courierName,
          residentName: courier.courierName,
          explanation: LocaleKeys.gateArrivalDeliveryHint
              .tr(namedArgs: {'name': courier.courierName}),
          facts: [
            GateFactEntity(
              icon: AppIcons.user,
              label: LocaleKeys.gateArrivalCourier.tr(),
              value: courier.courierName,
            ),
            if (courier.shopName case final shop?)
              GateFactEntity(
                icon: AppIcons.store,
                label: LocaleKeys.deskNewParcelCarrier.tr(),
                value: shop,
              ),
            GateFactEntity(
              icon: AppIcons.package,
              label: LocaleKeys.gateArrivalHandover.tr(),
              value: LocaleKeys.gateBackendCourierDeliveriesCount.tr(
                  namedArgs: {
                    'count': ltrIsolate('${courier.deliveriesCount}')
                  }),
            ),
            GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateArrivalTime.tr(),
              value: windowEnd,
            ),
          ],
        );
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: GateArrivalBody(arrival: arrival),
            pinned: GateArrivalActionsWidget(
              kind: GateArrivalKind.delivery,
              explanation: arrival.explanation,
              residentName: arrival.residentName,
              onAllowPressed: isBusy
                  ? null
                  : () => send(
                        () => GateBackendContext.withGate(
                          (gateId) => serviceLocator<RecordCourierExit>()(
                            RecordCourierExitParams(
                              gateId: gateId,
                              courierId: courier.courierId,
                            ),
                          ),
                        ),
                        onSuccess: (_) {
                          context.showAppMessage(
                              LocaleKeys.gateBackendCourierExitDone.tr());
                          context.go(GateRoutes.home);
                        },
                      ),
              onRefusePressed: () => context.pop(),
              onCallPressed: () {},
            ),
          ),
        );
      },
    );
  }
}
