import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_selectable_selection_card_list.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../../../core/widgets/app_summary_card.dart';

class AdminCoverBody extends StatelessWidget {
  const AdminCoverBody({
    super.key,
    required this.gateName,
    required this.when,
    required this.people,
    this.initialPersonIndex = 0,
    this.onPersonSelected,
  });

  final String gateName;
  final String when;
  final List<AppChoiceData> people;
  final int initialPersonIndex;
  final ValueChanged<int>? onPersonSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(
            chip: AppStatusChip(
                icon: AppIcons.shieldAlert,
                label: LocaleKeys.adminShiftsUnguarded.tr()),
            title: gateName,
            line: when,
          ),
          Gap.h24,
          Text(LocaleKeys.adminCoverAvailable.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
            options: people,
            initialIndex: initialPersonIndex,
            onSelected: onPersonSelected,
          ),
        ],
      ),
    );
  }
}
