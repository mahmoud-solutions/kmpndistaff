import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_result_hero.dart';
import '../../../domain/entities/gate_fact_entity.dart';
import '../gate_shared/gate_person_facts_card_widget.dart';

class GateEmergencyAccessBody extends StatelessWidget {
  const GateEmergencyAccessBody(
      {super.key, required this.heroLine, required this.facts});

  final String heroLine;
  final List<GateFactEntity> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppResultHero(
            isAllowed: false,
            icon: AppIcons.keyRound,
            title: LocaleKeys.gateEmergencyAccessHeroTitle.tr(),
            line: heroLine,
          ),
          Gap.h12,
          GatePersonFactsCardWidget(facts: facts),
        ],
      ),
    );
  }
}
