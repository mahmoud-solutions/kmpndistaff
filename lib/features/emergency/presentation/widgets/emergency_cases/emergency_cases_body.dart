import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_row_time_trailing.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/emergency_case_entity.dart';

class EmergencyCasesBody extends StatelessWidget {
  const EmergencyCasesBody(
      {super.key, required this.cases, this.onCasePressed});

  final List<EmergencyCaseEntity> cases;
  final ValueChanged<int>? onCasePressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.emergencyCasesTitle.tr(),
            subtitle: LocaleKeys.emergencyCasesSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (var i = 0; i < cases.length; i++)
                AppListRowCard(
                  icon: cases[i].icon,
                  title: cases[i].title,
                  subtitle: cases[i].line,
                  trailing: AppRowTimeTrailing(time: cases[i].time),
                  onTap: onCasePressed == null ? null : () => onCasePressed!(i),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
