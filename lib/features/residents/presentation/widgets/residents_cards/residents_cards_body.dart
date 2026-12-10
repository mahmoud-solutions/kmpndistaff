import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../domain/entities/residents_card_entity.dart';

class ResidentsCardsBody extends StatelessWidget {
  const ResidentsCardsBody({
    super.key,
    required this.filters,
    required this.cards,
    this.onCardPressed,
    this.initialFilterIndex = 0,
    this.onFilterSelected,
    this.statusLabel,
  });

  final List<String> filters;
  final List<ResidentsCardEntity> cards;
  final ValueChanged<ResidentsCardEntity>? onCardPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;
  final String? statusLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
          labels: filters,
          initialIndex: initialFilterIndex,
          onSelected: onFilterSelected,
        ),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final card in cards)
                AppListRowCard(
                  icon: card.icon,
                  title: card.residentName,
                  subtitle: card.line,
                  trailing: AppStatusChip(
                      icon: AppIcons.circleCheck,
                      label:
                          statusLabel ?? LocaleKeys.residentsCardsActive.tr()),
                  onTap:
                      onCardPressed == null ? null : () => onCardPressed!(card),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
