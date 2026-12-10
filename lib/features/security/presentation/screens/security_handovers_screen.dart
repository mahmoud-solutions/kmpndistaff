import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/security_handover_entity.dart';
import '../widgets/security_handovers/security_handovers_body.dart';

class SecurityHandoversScreen extends StatelessWidget {
  const SecurityHandoversScreen({super.key});

  String _readLine(String place) =>
      LocaleKeys.securityHandoversReadLine.tr(namedArgs: {'place': place});

  List<SecurityHandoverEntity> get _handovers => [
        SecurityHandoverEntity(
          letter: LocaleKeys.securitySampleEmadLetter.tr(),
          fromName: LocaleKeys.securitySampleWaleedName.tr(),
          toName: LocaleKeys.securitySampleEmadName.tr(),
          line: LocaleKeys.securitySampleMapServiceGate.tr(),
          time: formatClock('06:15'),
          isUnread: true,
        ),
        SecurityHandoverEntity(
          letter: LocaleKeys.securitySampleSayedLetter.tr(),
          fromName: LocaleKeys.securitySampleHossamName.tr(),
          toName: LocaleKeys.securitySampleSayedName.tr(),
          line: _readLine(LocaleKeys.securitySampleMapGate2.tr()),
          time: formatClock('06:10'),
        ),
        SecurityHandoverEntity(
          letter: LocaleKeys.securitySampleMahmoudLetter.tr(),
          fromName: LocaleKeys.securitySampleHossamName.tr(),
          toName: LocaleKeys.securitySampleMahmoudName.tr(),
          line: _readLine(LocaleKeys.securitySampleMapMainGate.tr()),
          time: formatClock('06:04'),
        ),
        SecurityHandoverEntity(
          letter: LocaleKeys.securitySampleHossamLetter.tr(),
          fromName: LocaleKeys.securitySampleEmadName.tr(),
          toName: LocaleKeys.securitySampleHossamName.tr(),
          line: _readLine(LocaleKeys.securitySampleNightShift.tr()),
          time: LocaleKeys.securityHandoversYesterday.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityHandoversTitle.tr()),
      body: SecurityHandoversBody(todayCount: 3, handovers: _handovers),
    );
  }
}
