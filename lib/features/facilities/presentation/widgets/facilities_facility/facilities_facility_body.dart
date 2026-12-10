import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../../../core/widgets/app_summary_card.dart';

class FacilitiesFacilityBody extends StatelessWidget {
  const FacilitiesFacilityBody({
    super.key,
    required this.isOpen,
    required this.peopleInside,
    required this.capacity,
    required this.facts,
    this.onSummaryPressed,
  });

  final bool isOpen;
  final String peopleInside;
  final String capacity;
  final List<AppInfoLineData> facts;
  final VoidCallback? onSummaryPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onSummaryPressed,
            child: AppSummaryCard(
              chip: AppStatusChip(
                icon: isOpen ? AppIcons.circleCheck : AppIcons.lock,
                label: isOpen
                    ? LocaleKeys.facilitiesListOpen.tr()
                    : LocaleKeys.facilitiesListClosed.tr(),
              ),
              title: peopleInside,
              line: capacity,
            ),
          ),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}
