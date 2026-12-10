import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class GateReportIssueLocationCardWidget extends StatelessWidget {
  const GateReportIssueLocationCardWidget(
      {super.key, required this.locationName});

  final String locationName;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(icon: AppIcons.mapPin, label: locationName),
          Gap.h8,
          Text(
            LocaleKeys.gateReportAutoLocation.tr(),
            style: AppTextStyles.secondary.tint(context.palette.textSecondary),
          ),
        ],
      ),
    );
  }
}
