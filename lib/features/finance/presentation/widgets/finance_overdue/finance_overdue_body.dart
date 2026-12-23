import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_fact_data.dart';
import '../../../../../core/widgets/app_fact_list.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/finance_overdue_owner_entity.dart';

class FinanceOverdueBody extends StatelessWidget {
  const FinanceOverdueBody({
    super.key,
    required this.ranges,
    required this.facts,
    required this.owners,
    this.initialRangeIndex = 1,
    this.onRangeSelected,
    this.actionLabel,
    this.actionIcon,
    this.onRemindPressed,
    this.onLiftPressed, //
  });

  final List<String> ranges;
  final List<AppFactData> facts;
  final List<FinanceOverdueOwnerEntity> owners;
  final int initialRangeIndex;
  final ValueChanged<int>? onRangeSelected;
  final String? actionLabel;
  final IconData? actionIcon;
  final ValueChanged<FinanceOverdueOwnerEntity>? onRemindPressed;
  final ValueChanged<FinanceOverdueOwnerEntity>? onLiftPressed; //

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
          labels: ranges,
          initialIndex: initialRangeIndex,
          onSelected: onRangeSelected,
        ),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(child: AppFactList(facts: facts)),
              Gap.h12,
              AppSpacedColumn(
                children: [
                  for (final owner in owners)
                    AppListRowCard(
                      letter: owner.letter,
                      title: owner.title,
                      subtitle: owner.line,
                      trailing: owner.restrictionId != null //
                          ? AppSmallPillButton( //
                              label: LocaleKeys.financeOverdueV2Lift.tr(), //
                              icon: AppIcons.lockOpen, //
                              isFilled: false, //
                              onPressed: () => onLiftPressed?.call(owner), //
                            ) //
                          : AppSmallPillButton( //
                              label: actionLabel ?? //
                                  LocaleKeys.financeOverdueRemind.tr(), //
                              icon: actionIcon ?? AppIcons.bell, //
                              isFilled: true, //
                              onPressed: () => onRemindPressed?.call(owner), //
                            ), //
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
