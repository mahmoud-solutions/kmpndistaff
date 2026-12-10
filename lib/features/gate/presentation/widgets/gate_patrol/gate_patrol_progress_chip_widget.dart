import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class GatePatrolProgressChipWidget extends StatelessWidget {
  const GatePatrolProgressChipWidget(
      {super.key, required this.doneCount, required this.totalCount});

  final int doneCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return AppStatusChip(
      icon: AppIcons.route,
      label: LocaleKeys.gatePatrolProgress.tr(
        namedArgs: {
          'done': ltrIsolate('$doneCount'),
          'total': ltrIsolate('$totalCount')
        },
      ),
    );
  }
}
