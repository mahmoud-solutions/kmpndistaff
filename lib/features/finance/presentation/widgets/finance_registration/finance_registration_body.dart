import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_list_row_card.dart';

class FinanceRegistrationBody extends StatelessWidget {
  const FinanceRegistrationBody({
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
          AppListRowCard(
              letter: letter, title: name, subtitle: line, showsChevron: false),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}
