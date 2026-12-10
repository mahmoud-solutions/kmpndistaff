import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_arrival_kind.dart';
import '../../domain/entities/gate_visit_entity.dart';
import '../gate_routes.dart';
import '../widgets/gate_expected/gate_expected_body.dart';

class GateExpectedScreen extends StatelessWidget {
  const GateExpectedScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.gateExpectedFilterVisitors.tr(),
        LocaleKeys.gateExpectedFilterWorkers.tr(),
        LocaleKeys.gateExpectedFilterRides.tr(),
        LocaleKeys.gateExpectedFilterDeliveries.tr(),
        LocaleKeys.gateExpectedFilterTrucks.tr(),
      ];

  List<GateVisitEntity> get _upcomingVisits => [
        GateVisitEntity(
          letter: LocaleKeys.gateSampleAhmedLetter.tr(),
          title: LocaleKeys.gateSampleAhmedName.tr(),
          subtitle: LocaleKeys.gateSampleAhmedLine.tr(),
          time: '16:00',
        ),
        GateVisitEntity(
          icon: AppIcons.car,
          title: LocaleKeys.gateSampleUberName.tr(),
          subtitle: LocaleKeys.gateSampleUberLine.tr(),
          time: '18:30',
        ),
        GateVisitEntity(
          icon: AppIcons.package,
          title: LocaleKeys.gateSampleMarketName.tr(),
          subtitle: LocaleKeys.gateSampleMarketLine.tr(),
          time: '18:30',
        ),
      ];

  List<GateVisitEntity> get _trucks => [
        GateVisitEntity(
          icon: AppIcons.truck,
          title: LocaleKeys.gateSampleTruck1Name.tr(),
          subtitle: LocaleKeys.gateSampleTruck1Line.tr(),
          time: '10:00',
        ),
        GateVisitEntity(
          icon: AppIcons.truck,
          title: LocaleKeys.gateSampleTruck2Name.tr(),
          subtitle: LocaleKeys.gateSampleTruck2Line.tr(),
          time: '14:00',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: GateExpectedBody(
        filters: _filters,
        upcomingVisits: _upcomingVisits,
        trucks: _trucks,
        onUpcomingPressed: (index) {
          if (index == 1) {
            context.push(GateRoutes.arrival(GateArrivalKind.rideOnTime));
          }
          if (index == 2) {
            context.push(GateRoutes.arrival(GateArrivalKind.delivery));
          }
        },
        onUpcomingLongPressed: (index) {
          if (index == 1) {
            context.push(GateRoutes.arrival(GateArrivalKind.rideOutsideWindow));
          }
        },
        onTruckPressed: (index) =>
            context.push(GateRoutes.arrival(GateArrivalKind.truck)),
      ),
    );
  }
}
