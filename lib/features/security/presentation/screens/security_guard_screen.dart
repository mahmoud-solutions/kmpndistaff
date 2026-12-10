import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../security_routes.dart';
import '../widgets/security_guard/security_guard_actions_widget.dart';
import '../widgets/security_guard/security_guard_body.dart';

class SecurityGuardScreen extends StatelessWidget {
  const SecurityGuardScreen({super.key, required this.guardId});

  final String guardId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityGuardTitle.tr()),
      body: SecurityGuardBody(
        letter: LocaleKeys.securitySampleSherifLetter.tr(),
        name: LocaleKeys.securitySampleSherifName.tr(),
        line: LocaleKeys.securitySamplePatrolGuardLine.tr(),
        shiftStart: '22:00',
        shiftEnd: '06:00',
        doneCount: 4,
        totalCount: 9,
        lastPoint: LocaleKeys.securitySampleP4.tr(),
        nextPoint: LocaleKeys.securitySampleP5.tr(),
      ),
      pinned: SecurityGuardActionsWidget(
        firstName: LocaleKeys.securitySampleSherifShort.tr(),
        onShowOnMapPressed: () =>
            context.push(SecurityRoutes.guardPatrol('night')),
        onCallPressed: () {},
      ),
    );
  }
}
