import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/emergency_case_entity.dart';

class EmergencyLogBody extends StatelessWidget {
  const EmergencyLogBody({super.key, required this.cases});

  final List<EmergencyCaseEntity> cases;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.emergencyLogTitle.tr(),
            subtitle: LocaleKeys.emergencyLogSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final item in cases)
                AppListRowCard(
                  icon: item.icon,
                  title: item.title,
                  subtitle: item.line,
                  trailing: AppRowTimeTrailing(time: item.time),
                  onTap: () {},
                ),
            ],
          ),
        ),
      ],
    );
  }
}
