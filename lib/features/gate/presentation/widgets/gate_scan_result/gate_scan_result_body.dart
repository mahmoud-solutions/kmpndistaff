import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../domain/entities/gate_scan_result_entity.dart';
import '../gate_shared/gate_person_facts_card_widget.dart';
import 'gate_scan_result_hero_widget.dart';

class GateScanResultBody extends StatelessWidget {
  const GateScanResultBody({super.key, required this.result});

  final GateScanResultEntity result;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateScanResultHeroWidget(
              status: result.status, reason: result.reason),
          Gap.h12,
          GatePersonFactsCardWidget(
            letter: result.personLetter,
            name: result.personName,
            line: result.personLine,
            facts: result.facts,
          ),
        ],
      ),
    );
  }
}
