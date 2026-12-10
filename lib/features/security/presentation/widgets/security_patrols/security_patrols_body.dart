import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_dark_notice_row.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../domain/entities/security_patrol_entity.dart';
import 'security_patrols_list_widget.dart';

class SecurityPatrolsBody extends StatelessWidget {
  const SecurityPatrolsBody(
      {super.key,
      required this.current,
      required this.today,
      this.onPatrolPressed});

  final SecurityPatrolEntity current;
  final List<SecurityPatrolEntity> today;
  final ValueChanged<SecurityPatrolEntity>? onPatrolPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.securityPatrolsTitle.tr(),
            subtitle: LocaleKeys.securityPatrolsSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDarkNoticeRow(
                icon: AppIcons.nfc,
                title: LocaleKeys.securityPatrolsHowTitle.tr(),
                line: LocaleKeys.securityPatrolsHowLine.tr(),
              ),
              AppSectionHeader(title: LocaleKeys.securityPatrolsNow.tr()),
              SecurityPatrolsListWidget(
                  patrols: [current], onPatrolPressed: onPatrolPressed),
              AppSectionHeader(title: LocaleKeys.commonToday.tr()),
              SecurityPatrolsListWidget(
                  patrols: today, onPatrolPressed: onPatrolPressed),
            ],
          ),
        ),
      ],
    );
  }
}
