import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/gate_visit_entity.dart';
import 'gate_visit_row_card_widget.dart';

class GateVisitListWidget extends StatelessWidget {
  const GateVisitListWidget(
      {super.key,
      required this.visits,
      this.onVisitPressed,
      this.onVisitLongPressed});

  final List<GateVisitEntity> visits;
  final ValueChanged<int>? onVisitPressed;
  final ValueChanged<int>? onVisitLongPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppSpacedColumn(
        children: [
          for (var i = 0; i < visits.length; i++)
            GateVisitRowCardWidget(
              visit: visits[i],
              onTap: onVisitPressed == null ? null : () => onVisitPressed!(i),
              onLongPress: onVisitLongPressed == null
                  ? null
                  : () => onVisitLongPressed!(i),
            ),
        ],
      ),
    );
  }
}
