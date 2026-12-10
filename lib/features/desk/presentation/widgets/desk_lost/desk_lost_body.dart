import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_dark_info_card.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/desk_lost_item_entity.dart';

class DeskLostBody extends StatelessWidget {
  const DeskLostBody({
    super.key,
    required this.requestTitle,
    required this.requestLine,
    required this.filters,
    required this.items,
    this.onMatchPressed,
    this.onItemPressed,
  });

  final String requestTitle;
  final String requestLine;
  final List<String> filters;
  final List<DeskLostItemEntity> items;
  final VoidCallback? onMatchPressed;
  final ValueChanged<DeskLostItemEntity>? onItemPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.deskLostTitle.tr(),
            subtitle: LocaleKeys.deskLostSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppDarkInfoCard(
            icon: AppIcons.search,
            title: requestTitle,
            line: requestLine,
            buttonLabel: LocaleKeys.deskLostMatch.tr(),
            buttonIcon: forwardArrowIcon(context),
            onButtonPressed: onMatchPressed,
          ),
        ),
        Gap.h24,
        AppSelectableFilterChipRow(labels: filters),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final item in items)
                AppListRowCard(
                  icon: item.icon,
                  title: item.title,
                  subtitle: item.line,
                  trailing: AppRowTimeTrailing(time: item.foundWhen),
                  onTap:
                      onItemPressed == null ? null : () => onItemPressed!(item),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
