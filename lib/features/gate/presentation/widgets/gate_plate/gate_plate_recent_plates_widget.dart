import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_filter_chip.dart';
import '../../../domain/entities/gate_plate_entity.dart';

class GatePlateRecentPlatesWidget extends StatelessWidget {
  const GatePlateRecentPlatesWidget(
      {super.key, required this.plates, this.onPlateSelected});

  final List<GatePlateEntity> plates;
  final ValueChanged<GatePlateEntity>? onPlateSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        for (final plate in plates)
          AppFilterChip(
            label: formatPlate(plate.letters, plate.digits),
            icon: AppIcons.car,
            onTap:
                onPlateSelected == null ? null : () => onPlateSelected!(plate),
          ),
      ],
    );
  }
}
