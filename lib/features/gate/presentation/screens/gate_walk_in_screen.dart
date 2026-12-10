import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_resident_entity.dart';
import '../gate_routes.dart';
import '../widgets/gate_walk_in/gate_walk_in_body.dart';
import '../widgets/gate_walk_in/gate_walk_in_send_actions_widget.dart';

class GateWalkInScreen extends StatelessWidget {
  const GateWalkInScreen({super.key});

  GateResidentEntity get _resident => GateResidentEntity(
        letter: LocaleKeys.gateSampleOmarLetter.tr(),
        name: LocaleKeys.gateSampleOmarName.tr(),
        line: LocaleKeys.gateSampleOmarUnitLine.tr(),
      );

  List<String> get _previousVisitors =>
      [LocaleKeys.gateSampleAhmedName.tr(), LocaleKeys.gateSampleDinaName.tr()];

  @override
  Widget build(BuildContext context) {
    final resident = _resident;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gateWalkInTitle.tr()),
      body: GateWalkInBody(
          resident: resident, previousVisitors: _previousVisitors),
      pinned: GateWalkInSendActionsWidget(
        residentName: resident.name,
        onSendPressed: () => context.pushReplacement(GateRoutes.waiting),
      ),
    );
  }
}
