import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:fpdart/fpdart.dart' show Left, Right;
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/result/result.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_flashlight_button.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_qr_camera.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/gate_scan_outcome_entity.dart';
import '../../domain/usecases/check_pass_code.dart';
import '../../domain/usecases/scan_pass_token.dart';
import '../backend/gate_backend_context.dart';
import '../backend/gate_scan_status_of.dart';
import '../gate_routes.dart';
import '../widgets/gate_backend/gate_manual_code_sheet_widget.dart';
import '../widgets/gate_scanner/gate_scanner_body.dart';

/// The scanner with a backend. A QR read by the camera goes to
/// `gate-scan/scan`; a typed code goes to `gate-scan/code`.
class StaffGateScannerScreen extends StatefulWidget {
  const StaffGateScannerScreen({super.key});

  @override
  State<StaffGateScannerScreen> createState() => _StaffGateScannerScreenState();
}

class _StaffGateScannerScreenState extends State<StaffGateScannerScreen> {
  final MobileScannerController _camera = AppQrCamera.newController();
  bool _isChecking = false;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      backRow: AppBackRow(
        title: LocaleKeys.gateScannerTitle.tr(),
        trailingAction:
            AppFlashlightButton(onChanged: (_) => _camera.toggleTorch()),
      ),
      body: GateScannerBody(
        camera: AppQrCamera(controller: _camera, onCode: _onTokenScanned),
        onManualEntryPressed: _openManualEntry,
      ),
    );
  }

  void _openManualEntry() {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GateManualCodeSheetWidget(
        onCodeSubmitted: (code) {
          Navigator.pop(sheetContext);
          _check(() => GateBackendContext.withGate(
                (gateId) => serviceLocator<CheckPassCode>()(
                    CheckPassCodeParams(gateId: gateId, code: code)),
              ));
        },
      ),
    );
  }

  void _onTokenScanned(String token) {
    _check(() => GateBackendContext.withGate(
          (gateId) => serviceLocator<ScanPassToken>()(
              ScanPassTokenParams(gateId: gateId, token: token)),
        ));
  }

  /// Checks one scan at a time, with the camera paused until the guard
  /// comes back from the result screen.
  Future<void> _check(
      ResultFuture<GateScanOutcomeEntity> Function() scan) async {
    if (_isChecking) return;
    _isChecking = true;
    await _camera.stop();
    final result = await scan();
    if (!mounted) return;
    switch (result) {
      case Left(value: final failure):
        context.showFailureMessage(failure);
      case Right(value: final outcome):
        await context.push<void>(GateRoutes.result(gateScanStatusOf(outcome)),
            extra: outcome);
    }
    if (!mounted) return;
    _isChecking = false;
    await _camera.start();
  }
}

/// Opens the result screen of a scan, a code or a plate.
void openScanOutcome(BuildContext context, GateScanOutcomeEntity outcome) {
  context.push(GateRoutes.result(gateScanStatusOf(outcome)), extra: outcome);
}
