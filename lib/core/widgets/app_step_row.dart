import 'package:flutter/widgets.dart';

import '../theme/app_dimensions.dart';
import 'app_step_chip.dart';
import 'app_step_data.dart';

class AppStepRow extends StatelessWidget {
  const AppStepRow({super.key, required this.steps});

  final List<AppStepData> steps;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [for (final step in steps) AppStepChip(step: step)],
    );
  }
}
