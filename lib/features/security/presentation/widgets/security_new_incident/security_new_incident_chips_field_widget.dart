import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';

class SecurityNewIncidentChipsFieldWidget extends StatelessWidget {
  const SecurityNewIncidentChipsFieldWidget(
      {super.key, required this.label, required this.options, this.onSelected});

  final String label;
  final List<String> options;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Text(label,
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
        ),
        Gap.h8,
        AppSelectableFilterChipRow(labels: options, onSelected: onSelected),
      ],
    );
  }
}
