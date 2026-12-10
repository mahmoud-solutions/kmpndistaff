import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../domain/entities/admin_gate_shifts_entity.dart';
import 'admin_gate_shifts_card_widget.dart';

class AdminShiftsBody extends StatelessWidget {
  const AdminShiftsBody({
    super.key,
    required this.days,
    required this.gates,
    this.initialDayIndex = 0,
    this.onDaySelected,
    this.onCoverPressed,
  });

  final List<String> days;
  final List<AdminGateShiftsEntity> gates;
  final int initialDayIndex;
  final ValueChanged<int>? onDaySelected;
  final ValueChanged<AdminGateShiftsEntity>? onCoverPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
          labels: days,
          initialIndex: initialDayIndex,
          onSelected: onDaySelected,
        ),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < gates.length; i++) ...[
                if (i > 0) Gap.h12,
                AdminGateShiftsCardWidget(
                  gate: gates[i],
                  onCoverPressed: onCoverPressed == null
                      ? null
                      : () => onCoverPressed!(gates[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
