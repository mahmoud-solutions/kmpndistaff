import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../domain/entities/gate_fact_entity.dart';
import '../../../domain/entities/gate_plate_entity.dart';
import '../../../domain/entities/gate_plate_result.dart';
import '../../../domain/entities/gate_resident_entity.dart';
import '../gate_shared/gate_person_facts_card_widget.dart';
import 'gate_plate_result_plate_card_widget.dart';
import 'gate_plate_result_visitor_hint_card_widget.dart';

class GatePlateResultBody extends StatelessWidget {
  const GatePlateResultBody({
    super.key,
    required this.result,
    required this.plate,
    required this.carName,
    required this.owner,
    required this.facts,
  });

  final GatePlateResult result;
  final GatePlateEntity plate;
  final String carName;
  final GateResidentEntity owner;
  final List<GateFactEntity> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GatePlateResultPlateCardWidget(
              result: result, plate: plate, carName: carName),
          Gap.h12,
          switch (result) {
            GatePlateResult.registered => GatePersonFactsCardWidget(
                letter: owner.letter,
                name: owner.name,
                line: owner.line,
                facts: facts,
              ),
            GatePlateResult.unknown =>
              const GatePlateResultVisitorHintCardWidget(),
          },
        ],
      ),
    );
  }
}
