import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/help_contact_entity.dart';
import '../widgets/help/help_body.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  List<HelpContactEntity> get _contacts => [
        HelpContactEntity(
          icon: AppIcons.headset,
          title: LocaleKeys.helpControlRoom.tr(),
          hours: LocaleKeys.helpAllDay.tr(),
        ),
        HelpContactEntity(
          icon: AppIcons.building,
          title: LocaleKeys.helpManagement.tr(),
          hours: formatTimeRange('9:00', '17:00'),
        ),
        HelpContactEntity(
          icon: AppIcons.wrench,
          title: LocaleKeys.helpMaintenancePlanner.tr(),
          hours: formatTimeRange('8:00', '16:00'),
        ),
      ];

  List<String> get _questions =>
      [LocaleKeys.helpQ1.tr(), LocaleKeys.helpQ2.tr(), LocaleKeys.helpQ3.tr()];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      backRow: AppBackRow(title: LocaleKeys.helpTitle.tr()),
      body: HelpBody(contacts: _contacts, questions: _questions),
    );
  }
}
