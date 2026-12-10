import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../domain/entities/gate_arrival_entity.dart';
import '../gate_shared/gate_person_facts_card_widget.dart';
import 'gate_arrival_hero_widget.dart';

class GateArrivalBody extends StatelessWidget {
  const GateArrivalBody({super.key, required this.arrival});

  final GateArrivalEntity arrival;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateArrivalHeroWidget(kind: arrival.kind, line: arrival.heroLine),
          Gap.h12,
          GatePersonFactsCardWidget(facts: arrival.facts),
        ],
      ),
    );
  }
}
