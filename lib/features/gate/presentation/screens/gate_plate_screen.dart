import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_plate_entity.dart';
import '../../domain/entities/gate_plate_result.dart';
import '../gate_routes.dart';
import '../widgets/gate_plate/gate_plate_body.dart';
import '../widgets/gate_plate/gate_plate_search_actions_widget.dart';

class GatePlateScreen extends StatelessWidget {
  const GatePlateScreen({super.key});

  List<GatePlateEntity> get _recentPlates => [
        GatePlateEntity(
            letters: LocaleKeys.gateSamplePlateLettersA.tr(), digits: '4821'),
        GatePlateEntity(
            letters: LocaleKeys.gateSamplePlateLettersB.tr(), digits: '1192'),
        GatePlateEntity(
            letters: LocaleKeys.gateSamplePlateLettersC.tr(), digits: '6612'),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gatePlateTitle.tr()),
      body: GatePlateBody(recentPlates: _recentPlates),
      pinned: GatePlateSearchActionsWidget(
        onSearchPressed: () =>
            context.push(GateRoutes.plateResult(GatePlateResult.registered)),
        onUnknownPreview: () =>
            context.push(GateRoutes.plateResult(GatePlateResult.unknown)),
      ),
    );
  }
}
