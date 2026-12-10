import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../domain/entities/gate_visit_entity.dart';
import '../gate_shared/gate_visit_list_widget.dart';

class GateExpectedSectionWidget extends StatelessWidget {
  const GateExpectedSectionWidget({
    super.key,
    required this.title,
    required this.visits,
    this.onVisitPressed,
    this.onVisitLongPressed,
  });

  final String title;
  final List<GateVisitEntity> visits;
  final ValueChanged<int>? onVisitPressed;
  final ValueChanged<int>? onVisitLongPressed;

  @override
  Widget build(BuildContext context) {
    if (visits.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSectionHeader(title: title),
        ),
        GateVisitListWidget(
            visits: visits,
            onVisitPressed: onVisitPressed,
            onVisitLongPressed: onVisitLongPressed),
      ],
    );
  }
}
