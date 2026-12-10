import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_progress_ring.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class FacilitiesCounterBody extends StatelessWidget {
  const FacilitiesCounterBody(
      {super.key,
      required this.count,
      required this.capacity,
      required this.lastEntry});

  final int count;
  final int capacity;
  final String lastEntry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        children: [
          Gap.h32,
          AppProgressRing(
              progress: capacity == 0 ? 0 : count / capacity, label: '$count'),
          Gap.h16,
          Text(
            LocaleKeys.facilitiesCounterInsideOf
                .tr(namedArgs: {'count': '$capacity'}),
            textAlign: TextAlign.center,
            style: AppTextStyles.body.tint(context.palette.textSecondary),
          ),
          Gap.h24,
          AppStatusChip(icon: AppIcons.clock, label: lastEntry),
        ],
      ),
    );
  }
}
