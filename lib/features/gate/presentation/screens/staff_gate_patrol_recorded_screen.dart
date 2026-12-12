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

class StaffGatePatrolRecordedArgs {
  const StaffGatePatrolRecordedArgs({
    required this.pointNumber,
    required this.pointName,
    required this.recordedAt,
    required this.nextPointName,
    required this.doneCount,
    required this.totalCount,
  });

  final int pointNumber;
  final String pointName;
  final String recordedAt;
  final String nextPointName;
  final int doneCount;
  final int totalCount;
}

class StaffGatePatrolRecordedScreen extends StatelessWidget {
  const StaffGatePatrolRecordedScreen({super.key, required this.args});

  final StaffGatePatrolRecordedArgs args;

  @override
  Widget build(BuildContext context) {
    final remaining = args.totalCount - args.doneCount;
    return AppScaffold(
      surface: AppSurface.light,
      backRow: AppBackRow(
        title: LocaleKeys.gatePatrolTitle.tr(),
        trailingAction: GatePatrolProgressChipWidget(
          doneCount: args.doneCount,
          totalCount: args.totalCount,
        ),
      ),
      body: GatePatrolRecordedBody(
        pointNumber: args.pointNumber,
        pointName: args.pointName,
        recordedAt: args.recordedAt,
        nextPointName: args.nextPointName,
        distanceMeters: 0,
        remainingPoints: remaining < 0 ? 0 : remaining,
      ),
      pinned: GatePatrolRecordedActionsWidget(
        onNextPressed: () => context.pop(),
        onIssuePressed: () => context.push(GateRoutes.reportIssue),
      ),
    );
  }
}
