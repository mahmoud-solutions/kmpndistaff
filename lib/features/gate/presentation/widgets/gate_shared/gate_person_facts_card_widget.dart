import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../domain/entities/gate_fact_entity.dart';
import 'gate_person_header_widget.dart';

class GatePersonFactsCardWidget extends StatelessWidget {
  const GatePersonFactsCardWidget(
      {super.key, required this.facts, this.letter, this.name, this.line});

  final List<GateFactEntity> facts;
  final String? letter;
  final String? name;
  final String? line;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (letter != null && name != null && line != null) ...[
            GatePersonHeaderWidget(letter: letter!, name: name!, line: line!),
            Gap.h12,
          ],
          AppInfoList(
            lines: [
              for (final fact in facts)
                AppInfoLineData(
                    icon: fact.icon, label: fact.label, value: fact.value),
            ],
          ),
        ],
      ),
    );
  }
}
