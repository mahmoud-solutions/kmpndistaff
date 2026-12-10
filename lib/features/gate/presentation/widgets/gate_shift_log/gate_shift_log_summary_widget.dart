import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_summary_card.dart';

class GateShiftLogSummaryWidget extends StatelessWidget {
  const GateShiftLogSummaryWidget({
    super.key,
    required this.entriesCount,
    required this.refusalsCount,
    required this.shiftStartTime,
  });

  final int entriesCount;
  final int refusalsCount;
  final String shiftStartTime;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppSummaryCard(
        title: '$entriesCount',
        line: LocaleKeys.gateLogSummary.tr(
          namedArgs: {
            'entries': '$entriesCount',
            'refusals': '$refusalsCount',
            'time': formatClock(shiftStartTime),
          },
        ),
      ),
    );
  }
}
