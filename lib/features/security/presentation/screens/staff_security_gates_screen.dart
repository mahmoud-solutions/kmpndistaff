import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/gate_status_entity.dart';
import '../../domain/entities/security_gate_entity.dart';
import '../../domain/usecases/get_gates_status.dart';
import '../helpers/security_call.dart';
import '../widgets/security_gates/security_gates_body.dart';

/// «البوابات» with a backend (`gates_status`): entries in the last hour
/// and when each scanner last updated.
class StaffSecurityGatesScreen extends StatelessWidget {
  const StaffSecurityGatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.securityGatesTitle.tr());
    return AppLoadView<List<GateStatusEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetGatesStatus>()(compoundId)),
      backRow: backRow,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, gates, reload) {
        final rows = [
          for (final gate in gates)
            SecurityGateEntity(
              name: gate.name,
              officerName: gate.officerName ??
                  LocaleKeys.securityGatesNoOfficer.tr(),
              scannerState: gate.lastBundleAt == null
                  ? LocaleKeys.securityBackendScannerNever.tr()
                  : LocaleKeys.securityBackendScannerUpdated.tr(namedArgs: {
                      'time': formatClock(clockOf(gate.lastBundleAt!)),
                    }),
              entriesLastHour: gate.entriesLastHour,
            ),
        ];
        return AppScaffold(
          backRow: backRow,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SecurityGatesBody(
                gates: rows,
                onCallPressed: (row) => callSecurityContact(
                    context, gates[rows.indexOf(row)].officerPhone),
              ),
              if (gates.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.doorOpen,
                  title: LocaleKeys.securityBackendNoGates.tr(),
                  line: '',
                ),
            ],
          ),
        );
      },
    );
  }
}
