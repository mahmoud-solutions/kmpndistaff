import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_takeover_hero.dart';
import '../../../domain/entities/gate_fact_entity.dart';
import '../gate_shared/gate_person_facts_card_widget.dart';

class GateAlertBody extends StatelessWidget {
  const GateAlertBody({
    super.key,
    required this.icon,
    required this.title,
    required this.line,
    required this.facts,
  });

  final IconData icon;
  final String title;
  final String line;
  final List<GateFactEntity> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
          AppSpace.s16, AppSizes.takeoverTop, AppSpace.s16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTakeoverHero(icon: icon, title: title, line: line),
          Gap.h32,
          GatePersonFactsCardWidget(facts: facts),
        ],
      ),
    );
  }
}
