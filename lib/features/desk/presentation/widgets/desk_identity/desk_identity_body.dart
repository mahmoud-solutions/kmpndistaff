import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_person_hero_card.dart';
import 'desk_identity_details_card_widget.dart';

class DeskIdentityBody extends StatelessWidget {
  const DeskIdentityBody({
    super.key,
    required this.letter,
    required this.name,
    required this.line,
    required this.facts,
  });

  final String letter;
  final String name;
  final String line;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPersonHeroCard(letter: letter, name: name, line: line),
          Gap.h12,
          DeskIdentityDetailsCardWidget(facts: facts),
        ],
      ),
    );
  }
}
