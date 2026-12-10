import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../domain/entities/desk_lost_item_entity.dart';
import 'desk_match_request_card_widget.dart';

class DeskMatchBody extends StatelessWidget {
  const DeskMatchBody({
    super.key,
    required this.residentName,
    required this.description,
    required this.facts,
    required this.storedItem,
    this.onStoredItemPressed,
  });

  final String residentName;
  final String description;
  final List<AppInfoLineData> facts;
  final DeskLostItemEntity storedItem;
  final VoidCallback? onStoredItemPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DeskMatchRequestCardWidget(
            label: LocaleKeys.deskMatchDescribed
                .tr(namedArgs: {'name': residentName}),
            description: description,
            facts: facts,
          ),
          Gap.h24,
          Text(LocaleKeys.deskMatchStoredItem.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppListRowCard(
            icon: storedItem.icon,
            title: storedItem.title,
            subtitle: storedItem.line,
            onTap: onStoredItemPressed,
          ),
        ],
      ),
    );
  }
}
