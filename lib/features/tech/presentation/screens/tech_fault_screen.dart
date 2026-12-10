import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../widgets/tech_fault/tech_fault_body.dart';

class TechFaultScreen extends StatelessWidget {
  const TechFaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techFaultTitle.tr()),
      body: TechFaultBody(
        types: [
          LocaleKeys.techFaultPipes.tr(),
          LocaleKeys.techFaultElectricity.tr(),
          LocaleKeys.techFaultDamage.tr()
        ],
        initialPlace: LocaleKeys.techSampleBuilding5Entrance.tr(),
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.techFaultHint.tr(),
        primary: AppPrimaryButton(
            label: LocaleKeys.techFaultSend.tr(),
            icon: AppIcons.send,
            onPressed: () => context.pop()),
      ),
    );
  }
}
