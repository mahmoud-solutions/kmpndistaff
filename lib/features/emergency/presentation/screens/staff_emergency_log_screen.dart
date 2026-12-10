import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../domain/entities/sos_case_entity.dart';
import '../../domain/usecases/get_emergency_cases.dart';
import '../backend/emergency_backend_texts.dart';
import '../widgets/emergency_log/emergency_log_body.dart';

/// «السجل» with a backend: finished cases with outcome and duration.
class StaffEmergencyLogScreen extends StatelessWidget {
  const StaffEmergencyLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<SosCaseEntity>>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetEmergencyCases>()(
          GetEmergencyCasesParams(compoundId: compoundId, openOnly: false),
        ),
      ),
      hasTabBar: true,
      builder: (context, cases, reload) => AppScaffold(
        hasTabBar: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EmergencyLogBody(cases: [
              for (final sos in cases)
                EmergencyBackendTexts.finishedCaseRow(sos)
            ]),
            if (cases.isEmpty)
              AppStatusBody.message(
                icon: AppIcons.history,
                title: LocaleKeys.emergencyBackendEmptyLog.tr(),
                line: LocaleKeys.emergencyBackendEmptyLogLine.tr(),
              ),
          ],
        ),
      ),
    );
  }
}
