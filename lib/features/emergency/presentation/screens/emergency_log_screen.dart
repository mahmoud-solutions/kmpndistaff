import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/emergency_case_entity.dart';
import '../widgets/emergency_log/emergency_log_body.dart';

class EmergencyLogScreen extends StatelessWidget {
  const EmergencyLogScreen({super.key});

  List<EmergencyCaseEntity> get _cases => [
        EmergencyCaseEntity(
          icon: AppIcons.heartPulse,
          title: LocaleKeys.emergencySampleLog1Title.tr(),
          line: LocaleKeys.emergencySampleLog1Line.tr(),
          time: LocaleKeys.emergencySampleYesterday.tr(),
        ),
        EmergencyCaseEntity(
          icon: AppIcons.circleX,
          title: LocaleKeys.emergencySampleLog2Title.tr(),
          line: LocaleKeys.emergencySampleLog2Line.tr(),
          time: LocaleKeys.emergencySampleSunday.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(hasTabBar: true, body: EmergencyLogBody(cases: _cases));
  }
}
