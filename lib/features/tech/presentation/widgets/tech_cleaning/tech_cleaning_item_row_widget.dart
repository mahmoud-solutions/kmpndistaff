import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_route_point_marker.dart';
import '../../../../../core/widgets/app_route_point_state.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../domain/entities/tech_cleaning_item_entity.dart';

class TechCleaningItemRowWidget extends StatelessWidget {
  const TechCleaningItemRowWidget({super.key, required this.item, this.onDone});

  final TechCleaningItemEntity item;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    return AppListRowCard(
      leading: AppRoutePointMarker(
        state:
            item.isDone ? AppRoutePointState.done : AppRoutePointState.remaining,
        number: item.number,
        size: AppSizes.avatar,
      ),
      title: item.title,
      subtitle: item.line,
      showsChevron: false,
      trailing: item.isPostponed
          ? AppStatusChip(
              icon: AppIcons.clock,
              label: LocaleKeys.techCleaningPostponed.tr())
          : item.isDone
              ? AppStatusChip(
                  icon: AppIcons.check,
                  label: LocaleKeys.techCleaningMarkDone.tr())
              : AppSmallPillButton(
                  label: LocaleKeys.techCleaningMarkDone.tr(),
                  icon: AppIcons.check,
                  onPressed: onDone ?? () {}),
    );
  }
}
