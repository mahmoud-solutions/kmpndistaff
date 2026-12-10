import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_fact_entity.dart';
import '../../domain/entities/gate_plate_entity.dart';
import '../../domain/entities/gate_plate_result.dart';
import '../../domain/entities/gate_resident_entity.dart';
import '../gate_routes.dart';
import '../widgets/gate_plate_result/gate_plate_result_actions_widget.dart';
import '../widgets/gate_plate_result/gate_plate_result_body.dart';

class GatePlateResultScreen extends StatelessWidget {
  const GatePlateResultScreen({super.key, required this.result});

  final GatePlateResult result;

  bool get _isRegistered => result == GatePlateResult.registered;

  GatePlateEntity get _plate => _isRegistered
      ? GatePlateEntity(
          letters: LocaleKeys.gateSamplePlateLettersA.tr(), digits: '4821')
      : GatePlateEntity(
          letters: LocaleKeys.gateSamplePlateLettersUnknown.tr(),
          digits: '3051');

  GateResidentEntity get _owner => GateResidentEntity(
        letter: LocaleKeys.gateSampleOmarLetter.tr(),
        name: LocaleKeys.gateSampleOmarName.tr(),
        line: LocaleKeys.gateSampleOmarUnitLine.tr(),
      );

  List<GateFactEntity> get _facts => [
        GateFactEntity(
          icon: AppIcons.squareParking,
          label: LocaleKeys.gateResultParkingSpot.tr(),
          value: LocaleKeys.gateSampleGarageSpot.tr(),
        ),
        GateFactEntity(
          icon: AppIcons.car,
          label: LocaleKeys.gateResultUnitCarsInside.tr(),
          value: LocaleKeys.gateResultCarsCount.tr(
              namedArgs: {'inside': ltrIsolate('2'), 'total': ltrIsolate('3')}),
        ),
        GateFactEntity(
          icon: AppIcons.logOut,
          label: LocaleKeys.gatePlateLastExit.tr(),
          value: LocaleKeys.gatePlateTodayAt
              .tr(namedArgs: {'time': formatClock('07:55')}),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final owner = _owner;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gatePlateResultTitle.tr()),
      body: GatePlateResultBody(
        result: result,
        plate: _plate,
        carName: LocaleKeys.gateSampleCorolla.tr(),
        owner: owner,
        facts: _facts,
      ),
      pinned: GatePlateResultActionsWidget(
        result: result,
        ownerName: owner.name,
        onPrimaryPressed: _isRegistered
            ? () => context.go(GateRoutes.home)
            : () => context.pushReplacement(GateRoutes.walkIn),
        onSecondaryPressed: () {},
      ),
    );
  }
}
