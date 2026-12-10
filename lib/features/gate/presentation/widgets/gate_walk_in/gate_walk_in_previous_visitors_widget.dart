import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_filter_chip.dart';

class GateWalkInPreviousVisitorsWidget extends StatelessWidget {
  const GateWalkInPreviousVisitorsWidget(
      {super.key, required this.names, this.onNameSelected});

  final List<String> names;
  final ValueChanged<String>? onNameSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        for (final name in names)
          AppFilterChip(
            label: name,
            icon: AppIcons.history,
            onTap: onNameSelected == null ? null : () => onNameSelected!(name),
          ),
      ],
    );
  }
}
