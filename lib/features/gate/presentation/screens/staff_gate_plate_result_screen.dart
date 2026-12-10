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
import '../../domain/entities/gate_scan_outcome_entity.dart';
import '../gate_routes.dart';
import '../widgets/gate_plate_result/gate_plate_result_actions_widget.dart';
import '../widgets/gate_plate_result/gate_plate_result_body.dart';

class StaffGatePlateResultArgs {
  const StaffGatePlateResultArgs({
    required this.outcome,
    required this.plate,
    required this.result,
  });

  final GateScanOutcomeEntity outcome;
  final GatePlateEntity plate;
  final GatePlateResult result;
}

class StaffGatePlateResultScreen extends StatelessWidget {
  const StaffGatePlateResultScreen({super.key, required this.args});

  final StaffGatePlateResultArgs args;

  @override
  Widget build(BuildContext context) {
    final isRegistered = args.result == GatePlateResult.registered;
    final outcome = args.outcome;
    final ownerName = outcome.personName ?? '';
    final owner = GateResidentEntity(
      letter: firstLetter(ownerName.isEmpty ? '#' : ownerName),
      name: ownerName,
      line: outcome.unitName ?? '',
    );
    final facts = <GateFactEntity>[
      if (outcome.parkingBay case final bay?)
        GateFactEntity(
          icon: AppIcons.squareParking,
          label: LocaleKeys.gateResultParkingSpot.tr(),
          value: bay,
        ),
      if (outcome.otherCarsToday.isNotEmpty)
        GateFactEntity(
          icon: AppIcons.car,
          label: LocaleKeys.gateBackendOtherCarsToday.tr(),
          value: outcome.otherCarsToday.join(' · '),
        ),
    ];
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gatePlateResultTitle.tr()),
      body: GatePlateResultBody(
        result: args.result,
        plate: args.plate,
        carName: outcome.unitName ?? '',
        owner: owner,
        facts: facts,
      ),
      pinned: GatePlateResultActionsWidget(
        result: args.result,
        ownerName: owner.name,
        onPrimaryPressed: isRegistered
            ? () => context.go(GateRoutes.home)
            : () => context.pushReplacement(GateRoutes.walkIn),
        onSecondaryPressed: () => context.pop(),
      ),
    );
  }
}
