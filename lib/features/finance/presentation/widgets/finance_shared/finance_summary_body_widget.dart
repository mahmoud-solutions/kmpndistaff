import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../../../core/widgets/app_summary_card.dart';

class FinanceSummaryBodyWidget extends StatelessWidget {
  const FinanceSummaryBodyWidget({
    super.key,
    required this.statusIcon,
    required this.statusLabel,
    required this.amount,
    required this.line,
    required this.facts,
  });

  final IconData statusIcon;
  final String statusLabel;
  final String amount;
  final String line;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(
            chip: AppStatusChip(icon: statusIcon, label: statusLabel),
            title: amount,
            line: line,
          ),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}
