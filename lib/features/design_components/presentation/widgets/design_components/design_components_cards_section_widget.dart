import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_dark_card.dart';
import '../../../../../core/widgets/app_fact_list.dart';
import '../../../../../core/widgets/app_lime_tile.dart';
import '../../../../../core/widgets/app_lime_tile_pair.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../../../core/widgets/app_fact_data.dart';

class DesignComponentsCardsSectionWidget extends StatelessWidget {
  const DesignComponentsCardsSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: LocaleKeys.componentsCards.tr()),
        AppListRowCard(
          icon: AppIcons.route,
          title: LocaleKeys.gateMorePatrol.tr(),
          subtitle:
              LocaleKeys.gateMorePatrolLine.tr(namedArgs: {'time': '15:00'}),
          onTap: () {},
        ),
        Gap.h12,
        AppLimeTilePair(
          startTile: AppLimeTile(
              number: '42',
              label: LocaleKeys.gateHomeInsideNow.tr(),
              onTap: () {}),
          endTile: AppLimeTile(
              number: '9',
              label: LocaleKeys.gateHomeExpectedHour.tr(),
              onTap: () {}),
        ),
        Gap.h12,
        AppDarkCard(
          child: AppFactList(
            facts: [
              AppFactData(
                  number: '42', words: LocaleKeys.gateHomeInsideNow.tr()),
              AppFactData(
                  number: '9', words: LocaleKeys.gateHomeExpectedHour.tr()),
            ],
          ),
        ),
      ],
    );
  }
}
