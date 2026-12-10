import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/security_gate_entity.dart';
import '../widgets/security_gates/security_gates_body.dart';

class SecurityGatesScreen extends StatelessWidget {
  const SecurityGatesScreen({super.key});

  List<SecurityGateEntity> get _gates => [
        SecurityGateEntity(
          name: LocaleKeys.securitySampleMapMainGate.tr(),
          officerName: LocaleKeys.securitySampleMahmoudName.tr(),
          scannerState: LocaleKeys.securityGatesScannerOk.tr(),
          entriesLastHour: 34,
        ),
        SecurityGateEntity(
          name: LocaleKeys.securitySampleMapGate2.tr(),
          officerName: LocaleKeys.securitySampleSayedName.tr(),
          scannerState: LocaleKeys.securitySampleScannerCutAtNight.tr(),
          entriesLastHour: 12,
        ),
        SecurityGateEntity(
          name: LocaleKeys.securitySampleMapServiceGate.tr(),
          officerName: LocaleKeys.securitySampleEmadName.tr(),
          scannerState: LocaleKeys.securityGatesScannerOk.tr(),
          entriesLastHour: 6,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityGatesTitle.tr()),
      body: SecurityGatesBody(gates: _gates),
    );
  }
}
