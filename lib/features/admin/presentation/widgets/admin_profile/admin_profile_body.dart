import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_person_hero_card.dart';
import '../admin_staff/admin_shift_chip_widget.dart';

class AdminProfileBody extends StatelessWidget {
  const AdminProfileBody({
    super.key,
    required this.letter,
    required this.name,
    required this.role,
    required this.isOnShift,
    required this.facts,
  });

  final String letter;
  final String name;
  final String role;
  final bool isOnShift;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPersonHeroCard(
            letter: letter,
            name: name,
            line: role,
            chip: AdminShiftChipWidget(isOnShift: isOnShift),
          ),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}
