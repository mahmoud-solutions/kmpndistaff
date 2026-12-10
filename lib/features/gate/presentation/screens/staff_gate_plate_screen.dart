import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_plate_entity.dart';
import '../../domain/entities/gate_plate_result.dart';
import '../../domain/entities/gate_scan_decision.dart';
import '../../domain/entities/gate_scan_outcome_entity.dart';
import '../../domain/entities/gate_walkin_entities.dart';
import '../../domain/usecases/check_plate.dart';
import '../../domain/usecases/get_recent_plates.dart';
import '../backend/gate_backend_context.dart';
import '../gate_routes.dart';
import '../widgets/gate_plate/gate_plate_body.dart';
import '../widgets/gate_plate/gate_plate_search_actions_widget.dart';
import 'staff_gate_plate_result_screen.dart';
import 'staff_gate_scanner_screen.dart';

/// «لوحة سيارة» with a backend: recent plates as chips (`recent_plates`),
/// and the typed plate checked through `gate-scan` /plate. An unknown plate
/// opens the designed «لوحة غير مسجلة» screen (ask the resident).
class StaffGatePlateScreen extends StatefulWidget {
  const StaffGatePlateScreen({super.key});

  @override
  State<StaffGatePlateScreen> createState() => _StaffGatePlateScreenState();
}

class _StaffGatePlateScreenState extends State<StaffGatePlateScreen> {
  final TextEditingController _lettersController = TextEditingController();
  final TextEditingController _digitsController = TextEditingController();

  @override
  void dispose() {
    _lettersController.dispose();
    _digitsController.dispose();
    super.dispose();
  }

  void _openOutcome(
    BuildContext context,
    GateScanOutcomeEntity outcome,
    GatePlateEntity plate,
  ) {
    final isUnknown = outcome.decision == GateScanDecision.refused &&
        outcome.reasonCode == 'unknown_plate';
    if (isUnknown) {
      context.push(
        GateRoutes.plateResult(GatePlateResult.unknown),
        extra: StaffGatePlateResultArgs(
          outcome: outcome,
          plate: plate,
          result: GatePlateResult.unknown,
        ),
      );
      return;
    }
    if (outcome.decision == GateScanDecision.residentLogged ||
        (outcome.decision == GateScanDecision.valid &&
            outcome.passKind == 'resident')) {
      context.push(
        GateRoutes.plateResult(GatePlateResult.registered),
        extra: StaffGatePlateResultArgs(
          outcome: outcome,
          plate: plate,
          result: GatePlateResult.registered,
        ),
      );
      return;
    }
    openScanOutcome(context, outcome);
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.gatePlateTitle.tr());
    return AppLoadView<List<GateRecentPlateEntity>>(
      load: () => GateBackendContext.withGate(
          (gateId) => serviceLocator<GetRecentPlates>()(gateId)),
      backRow: backRow,
      builder: (context, plates, reload) => AppBackendAction(
        builder: (context, isBusy, send) => AppScaffold(
          backRow: backRow,
          body: GatePlateBody(
            recentPlates: [
              for (final plate in plates)
                GatePlateEntity(letters: plate.letters, digits: plate.digits),
            ],
            lettersController: _lettersController,
            digitsController: _digitsController,
          ),
          pinned: GatePlateSearchActionsWidget(
            onSearchPressed: () {
              final letters = _lettersController.text.trim();
              final digits = _digitsController.text.trim();
              if (letters.isEmpty || digits.isEmpty) {
                context.showAppMessage(LocaleKeys.gateBackendTypePlate.tr());
                return;
              }
              send(
                () => GateBackendContext.withGate(
                  (gateId) => serviceLocator<CheckPlate>()(CheckPlateParams(
                    gateId: gateId,
                    letters: letters,
                    digits: digits,
                  )),
                ),
                onSuccess: (GateScanOutcomeEntity outcome) => _openOutcome(
                  context,
                  outcome,
                  GatePlateEntity(letters: letters, digits: digits),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
