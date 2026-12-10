import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_flashlight_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../domain/entities/gate_demo_pass_entity.dart';
import '../../domain/entities/gate_scan_status.dart';
import '../gate_routes.dart';
import '../widgets/gate_scanner/gate_scanner_body.dart';
import '../widgets/gate_scanner/gate_scanner_demo_passes_sheet_widget.dart';

class GateScannerScreen extends StatelessWidget {
  const GateScannerScreen({super.key});

  List<GateDemoPassEntity> get _demoPasses => [
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleAhmedLetter.tr(),
          name: LocaleKeys.gateSampleAhmedName.tr(),
          line: LocaleKeys.gateSampleOneTimeVilla.tr(),
          status: GateScanStatus.allowed,
        ),
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleTarekLetter.tr(),
          name: LocaleKeys.gateSampleTarekName.tr(),
          line: LocaleKeys.gateSampleTarekPassLine.tr(),
          status: GateScanStatus.refused,
        ),
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleDinaLetter.tr(),
          name: LocaleKeys.gateSampleDinaName.tr(),
          line: LocaleKeys.gateSampleDinaPassLine.tr(),
          status: GateScanStatus.refused,
        ),
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleLailaLetter.tr(),
          name: LocaleKeys.gateSampleLailaName.tr(),
          line: LocaleKeys.gateSampleLailaPassLine.tr(),
          status: GateScanStatus.refused,
        ),
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleRaniaLetter.tr(),
          name: LocaleKeys.gateSampleRaniaName.tr(),
          line: LocaleKeys.gateSampleRaniaPassLine.tr(),
          status: GateScanStatus.worker,
        ),
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleOmarLetter.tr(),
          name: LocaleKeys.gateSampleOmarName.tr(),
          line: LocaleKeys.gateSampleResidentVilla27.tr(),
          status: GateScanStatus.resident,
        ),
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleMazenLetter.tr(),
          name: LocaleKeys.gateSampleMazenName.tr(),
          line: LocaleKeys.gateSampleMazenPassLine.tr(),
          status: GateScanStatus.resident,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      backRow: AppBackRow(
        title: LocaleKeys.gateScannerTitle.tr(),
        trailingAction: const AppFlashlightButton(),
      ),
      body: GateScannerBody(
        onCodeScanned: () => showAppFloatingSheet<void>(
          context,
          builder: (sheetContext) => GateScannerDemoPassesSheetWidget(
            passes: _demoPasses,
            onPassSelected: (pass) {
              Navigator.pop(sheetContext);
              context.push(GateRoutes.result(pass.status));
            },
          ),
        ),
        onLockdownPreview: () =>
            context.push(GateRoutes.result(GateScanStatus.lockdown)),
      ),
    );
  }
}
