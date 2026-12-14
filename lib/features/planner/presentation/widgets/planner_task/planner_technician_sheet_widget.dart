import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_sheet_list_row.dart';

class PlannerTechnicianSheetOption {
  const PlannerTechnicianSheetOption({
    required this.letter,
    required this.name,
    required this.line,
  });

  final String letter;
  final String name;
  final String line;
}

class PlannerTechnicianSheetWidget extends StatelessWidget {
  const PlannerTechnicianSheetWidget({
    super.key,
    required this.options,
    this.onSelected,
  });

  final List<PlannerTechnicianSheetOption> options;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.plannerBackendChooseTechnician.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(
          options.isEmpty
              ? LocaleKeys.plannerBackendTechniciansEmpty.tr()
              : LocaleKeys.plannerBackendChooseTechnicianLine.tr(),
          style: AppTextStyles.secondary.tint(palette.textSecondary),
        ),
        Gap.h16,
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < options.length; i++)
                  AppSheetListRow(
                    letter: options[i].letter,
                    title: options[i].name,
                    subtitle: options[i].line,
                    onTap: onSelected == null ? null : () => onSelected!(i),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
