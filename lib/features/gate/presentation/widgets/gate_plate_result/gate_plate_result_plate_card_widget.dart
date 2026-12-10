import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_plate_field.dart';
import '../../../domain/entities/gate_plate_entity.dart';
import '../../../domain/entities/gate_plate_result.dart';
import 'gate_plate_result_registered_status_widget.dart';
import 'gate_plate_result_unknown_status_widget.dart';

class GatePlateResultPlateCardWidget extends StatelessWidget {
  const GatePlateResultPlateCardWidget({
    super.key,
    required this.result,
    required this.plate,
    required this.carName,
  });

  final GatePlateResult result;
  final GatePlateEntity plate;
  final String carName;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPlateField(letters: plate.letters, digits: plate.digits),
          Gap.h12,
          switch (result) {
            GatePlateResult.registered =>
              GatePlateResultRegisteredStatusWidget(carName: carName),
            GatePlateResult.unknown =>
              const GatePlateResultUnknownStatusWidget(),
          },
        ],
      ),
    );
  }
}
