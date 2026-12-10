import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_arrival_entity.dart';
import '../../domain/entities/gate_arrival_kind.dart';
import '../../domain/entities/gate_fact_entity.dart';
import '../gate_routes.dart';
import '../widgets/gate_arrival/gate_arrival_actions_widget.dart';
import '../widgets/gate_arrival/gate_arrival_body.dart';

class GateArrivalScreen extends StatelessWidget {
  const GateArrivalScreen({super.key, required this.kind});

  final GateArrivalKind kind;

  List<GateFactEntity> get _rideFacts => [
        GateFactEntity(
            icon: AppIcons.car,
            label: LocaleKeys.gateArrivalCar.tr(),
            value: LocaleKeys.gateSampleElantra.tr()),
        GateFactEntity(
          icon: AppIcons.rectangleHorizontal,
          label: LocaleKeys.gateArrivalPlate.tr(),
          value: formatPlate(LocaleKeys.gateSamplePlateLettersC.tr(), '6612'),
        ),
        GateFactEntity(
          icon: AppIcons.user,
          label: LocaleKeys.gateArrivalDriver.tr(),
          value: LocaleKeys.gateSampleDriverName.tr(),
        ),
      ];

  GateArrivalEntity get _arrival {
    final omar = LocaleKeys.gateSampleOmarName.tr();
    final karim = LocaleKeys.gateSampleKarimName.tr();
    final rideWindow = formatTimeRange('18:30', '19:00');
    return switch (kind) {
      GateArrivalKind.rideOnTime => GateArrivalEntity(
          kind: kind,
          heroLine: LocaleKeys.gateSampleUberName.tr(),
          residentName: omar,
          explanation: LocaleKeys.gateArrivalRideHint
              .tr(namedArgs: {'minutes': ltrIsolate('4'), 'name': omar}),
          facts: [
            ..._rideFacts,
            GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateArrivalAllowedWindow.tr(),
                value: rideWindow),
          ],
        ),
      GateArrivalKind.rideOutsideWindow => GateArrivalEntity(
          kind: kind,
          heroLine: LocaleKeys.gateArrivalRideOutsideLine
              .tr(namedArgs: {'range': rideWindow}),
          residentName: omar,
          explanation:
              LocaleKeys.gateArrivalRideLateHint.tr(namedArgs: {'name': omar}),
          facts: _rideFacts,
        ),
      GateArrivalKind.truck => GateArrivalEntity(
          kind: kind,
          heroLine: LocaleKeys.gateSampleTruck1Name.tr(),
          residentName: karim,
          explanation: LocaleKeys.gateArrivalTruckHint.tr(),
          facts: [
            GateFactEntity(
              icon: AppIcons.rectangleHorizontal,
              label: LocaleKeys.gateArrivalPlate.tr(),
              value: formatPlate(
                  LocaleKeys.gateSampleTruckPlateLetters.tr(), '2277'),
            ),
            GateFactEntity(
              icon: AppIcons.mapPin,
              label: LocaleKeys.gateArrivalAllowedGate.tr(),
              value: LocaleKeys.gateSampleServiceGateOnly.tr(),
            ),
            GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateArrivalTime.tr(),
              value: formatTimeRange('10:00', '14:00'),
            ),
            GateFactEntity(
              icon: AppIcons.house,
              label: LocaleKeys.gateWaitingUnit.tr(),
              value: LocaleKeys.gateSampleFlat5bKarim.tr(),
            ),
          ],
        ),
      GateArrivalKind.delivery => GateArrivalEntity(
          kind: kind,
          heroLine: LocaleKeys.gateSampleDeliveryLine.tr(),
          residentName: karim,
          explanation:
              LocaleKeys.gateArrivalDeliveryHint.tr(namedArgs: {'name': karim}),
          facts: [
            GateFactEntity(
              icon: AppIcons.user,
              label: LocaleKeys.gateArrivalCourier.tr(),
              value: LocaleKeys.gateSampleEslamName.tr(),
            ),
            GateFactEntity(
              icon: AppIcons.house,
              label: LocaleKeys.gateWaitingUnit.tr(),
              value: LocaleKeys.gateSampleFlat5b.tr(),
            ),
            GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateArrivalTime.tr(),
                value: formatClock('18:30')),
            GateFactEntity(
              icon: AppIcons.doorOpen,
              label: LocaleKeys.gateArrivalHandover.tr(),
              value: LocaleKeys.gateSampleToTheDoor.tr(),
            ),
          ],
        ),
    };
  }

  String get _title => switch (kind) {
        GateArrivalKind.rideOnTime ||
        GateArrivalKind.rideOutsideWindow =>
          LocaleKeys.gateArrivalRideTitle.tr(),
        GateArrivalKind.truck => LocaleKeys.gateArrivalTruckTitle.tr(),
        GateArrivalKind.delivery => LocaleKeys.gateResultTitle.tr(),
      };

  @override
  Widget build(BuildContext context) {
    final arrival = _arrival;
    return AppScaffold(
      backRow: AppBackRow(title: _title),
      body: GateArrivalBody(arrival: arrival),
      pinned: GateArrivalActionsWidget(
        kind: kind,
        explanation: arrival.explanation,
        residentName: arrival.residentName,
        onAllowPressed: () => context.go(GateRoutes.home),
        onRefusePressed: () => context.go(GateRoutes.home),
        onCallPressed: () {},
      ),
    );
  }
}
