import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_result_hero.dart';
import '../../../domain/entities/gate_arrival_kind.dart';

class GateArrivalHeroWidget extends StatelessWidget {
  const GateArrivalHeroWidget(
      {super.key, required this.kind, required this.line});

  final GateArrivalKind kind;
  final String line;

  @override
  Widget build(BuildContext context) {
    return AppResultHero(
      isAllowed: kind.isAllowed,
      line: line,
      icon: switch (kind) {
        GateArrivalKind.rideOnTime => AppIcons.car,
        GateArrivalKind.rideOutsideWindow => AppIcons.clockAlert,
        GateArrivalKind.truck => AppIcons.truck,
        GateArrivalKind.delivery => AppIcons.package,
      },
      title: switch (kind) {
        GateArrivalKind.rideOnTime => LocaleKeys.gateArrivalRideOnTime.tr(),
        GateArrivalKind.rideOutsideWindow =>
          LocaleKeys.gateArrivalRideOutside.tr(),
        GateArrivalKind.truck => LocaleKeys.gateArrivalTruckOnTime.tr(),
        GateArrivalKind.delivery => LocaleKeys.gateArrivalDeliveryExpected.tr(),
      },
    );
  }
}
