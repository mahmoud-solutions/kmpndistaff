import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/result/result.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/gate_patrol_point_entity.dart';
import '../../domain/entities/gate_patrol_progress_entity.dart';
import '../../domain/usecases/scan_patrol_point.dart';
import '../../domain/usecases/start_patrol.dart';
import '../gate_routes.dart';
import '../widgets/gate_backend/gate_manual_code_sheet_widget.dart';
import '../widgets/gate_backend/gate_patrol_qr_sheet_widget.dart';
import '../widgets/gate_patrol/gate_patrol_actions_widget.dart';
import '../widgets/gate_patrol/gate_patrol_body.dart';
import '../widgets/gate_patrol/gate_patrol_progress_chip_widget.dart';
import 'staff_gate_patrol_recorded_screen.dart';

/// The night patrol with a backend: `start_patrol` (or the run already
/// going), then one `scan_patrol_point` per tag, with `my_patrol` showing
/// the next point. The tag's code is typed until NFC reading is built.
class StaffGatePatrolScreen extends StatefulWidget {
  const StaffGatePatrolScreen({super.key});

  /// The only route on the dev compound.
  static const String routeKey = 'night';

  @override
  State<StaffGatePatrolScreen> createState() => _StaffGatePatrolScreenState();
}

class _StaffGatePatrolScreenState extends State<StaffGatePatrolScreen> {
  GatePatrolProgressEntity? _progress;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _run(() => serviceLocator<StartPatrol>()(StaffGatePatrolScreen.routeKey));
  }

  /// Runs one call; its new progress replaces the old one.
  Future<void> _run(
      ResultFuture<GatePatrolProgressEntity> Function() call) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final result = await call();
    if (!mounted) return;
    setState(() => _isBusy = false);
    result.match(
      context.showFailureMessage,
      (progress) {
        final previous = _progress;
        setState(() => _progress = progress);
        if (progress.isFinished) {
          context.showAppMessage(LocaleKeys.gateBackendPatrolDone.tr());
          context.pop();
        } else if (previous != null) {
          context.push(
            GateRoutes.patrolRecorded,
            extra: StaffGatePatrolRecordedArgs(
              pointNumber: progress.doneCount,
              pointName: previous.nextPointName ?? '',
              recordedAt: clockOf(DateTime.now()),
              nextPointName: progress.nextPointName ?? '',
              doneCount: progress.doneCount,
              totalCount: progress.totalCount,
            ),
          );
        }
      },
    );
  }

  void _submitTagCode(GatePatrolProgressEntity progress, String tagCode) {
    _run(() => serviceLocator<ScanPatrolPoint>()(
          ScanPatrolPointParams(runId: progress.runId, tagCode: tagCode),
        ));
  }

  void _openQrScanner(GatePatrolProgressEntity progress) {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GatePatrolQrSheetWidget(
        onCodeScanned: (tagCode) {
          Navigator.pop(sheetContext);
          _submitTagCode(progress, tagCode);
        },
        onManualEntryPressed: () {
          Navigator.pop(sheetContext);
          _openTagEntry(progress);
        },
      ),
    );
  }

  void _openTagEntry(GatePatrolProgressEntity progress) {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GateManualCodeSheetWidget(
        onCodeSubmitted: (tagCode) {
          Navigator.pop(sheetContext);
          _submitTagCode(progress, tagCode);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    final backRow = AppBackRow(
      title: LocaleKeys.gatePatrolTitle.tr(),
      trailingAction: progress == null
          ? null
          : GatePatrolProgressChipWidget(
              doneCount: progress.doneCount,
              totalCount: progress.totalCount,
            ),
    );
    if (progress == null || progress.isFinished) {
      return AppScaffold(
        surface: AppSurface.light,
        backRow: backRow,
        body: const AppStatusBody.loading(),
      );
    }
    return AppScaffold(
      surface: AppSurface.light,
      backRow: backRow,
      body: GatePatrolBody(
        point: GatePatrolPointEntity(
          number: progress.doneCount + 1,
          name: progress.nextPointName ?? '',
          checkFor: progress.nextPointCheck ?? '',
          doneCount: progress.doneCount,
          totalCount: progress.totalCount,
        ),
      ),
      pinned: GatePatrolActionsWidget(
        onScanPressed: _isBusy ? null : () => _openQrScanner(progress),
        onCantFindPressed: null,
      ),
    );
  }
}
