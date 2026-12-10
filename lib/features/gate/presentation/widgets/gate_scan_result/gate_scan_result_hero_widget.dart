import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_result_hero.dart';
import '../../../domain/entities/gate_scan_status.dart';

class GateScanResultHeroWidget extends StatelessWidget {
  const GateScanResultHeroWidget(
      {super.key, required this.status, required this.reason});

  final GateScanStatus status;
  final String reason;

  @override
  Widget build(BuildContext context) {
    return AppResultHero(
      isAllowed: status.isAllowed,
      icon: status == GateScanStatus.lockdown ? AppIcons.siren : null,
      line: reason,
      title: switch (status) {
        GateScanStatus.allowed ||
        GateScanStatus.worker =>
          LocaleKeys.gateResultAllowedTitle.tr(),
        GateScanStatus.resident => LocaleKeys.gateResultWelcomeBack.tr(),
        GateScanStatus.refused => LocaleKeys.gateResultRefusedTitle.tr(),
        GateScanStatus.lockdown => LocaleKeys.gateResultLockdownTitle.tr(),
      },
    );
  }
}
