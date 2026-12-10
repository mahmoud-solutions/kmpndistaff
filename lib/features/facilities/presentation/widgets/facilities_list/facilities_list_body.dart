import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../domain/entities/facilities_facility_entity.dart';

class FacilitiesListBody extends StatelessWidget {
  const FacilitiesListBody(
      {super.key, required this.facilities, this.onFacilityPressed});

  final List<FacilitiesFacilityEntity> facilities;
  final ValueChanged<FacilitiesFacilityEntity>? onFacilityPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.facilitiesListTitle.tr(),
            subtitle: LocaleKeys.facilitiesListSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final facility in facilities)
                AppListRowCard(
                  icon: facility.icon,
                  title: facility.name,
                  subtitle: facility.line,
                  trailing: AppStatusChip(
                    icon:
                        facility.isOpen ? AppIcons.circleCheck : AppIcons.lock,
                    label: facility.isOpen
                        ? LocaleKeys.facilitiesListOpen.tr()
                        : LocaleKeys.facilitiesListClosed.tr(),
                  ),
                  onTap: onFacilityPressed == null
                      ? null
                      : () => onFacilityPressed!(facility),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
