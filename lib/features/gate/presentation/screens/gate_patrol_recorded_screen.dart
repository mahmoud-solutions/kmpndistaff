import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../gate_routes.dart';
import '../widgets/gate_patrol/gate_patrol_progress_chip_widget.dart';
import '../widgets/gate_patrol_recorded/gate_patrol_recorded_actions_widget.dart';
import '../widgets/gate_patrol_recorded/gate_patrol_recorded_body.dart';

class GatePatrolRecordedScreen extends StatelessWidget {
  const GatePatrolRecordedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.light,
      backRow: AppBackRow(
        title: LocaleKeys.gatePatrolTitle.tr(),
        trailingAction:
            const GatePatrolProgressChipWidget(doneCount: 5, totalCount: 9),
      ),
      body: GatePatrolRecordedBody(
        pointNumber: 5,
        pointName: LocaleKeys.gateSampleStairs5.tr(),
        recordedAt: '22:39',
        nextPointName: LocaleKeys.gateSampleZoneBWall.tr(),
        distanceMeters: 240,
        remainingPoints: 4,
      ),
      pinned: GatePatrolRecordedActionsWidget(
        onNextPressed: () => context.pushReplacement(GateRoutes.patrol),
        onIssuePressed: () => context.push(GateRoutes.reportIssue),
      ),
    );
  }
}
