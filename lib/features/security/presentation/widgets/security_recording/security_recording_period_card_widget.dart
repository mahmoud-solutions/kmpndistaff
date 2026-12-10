import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../../../core/widgets/app_text_field.dart';

class SecurityRecordingPeriodCardWidget extends StatelessWidget {
  const SecurityRecordingPeriodCardWidget({
    super.key,
    required this.cameraName,
    required this.fromTime,
    required this.toTime,
  });

  final String cameraName;
  final String fromTime;
  final String toTime;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(icon: AppIcons.cctv, label: cameraName),
          Gap.h16,
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: LocaleKeys.securityRecordingFrom.tr(),
                  icon: AppIcons.clock,
                  initialValue: fromTime,
                  keyboardType: TextInputType.datetime,
                  isLeftToRight: true,
                ),
              ),
              Gap.w8,
              Expanded(
                child: AppTextField(
                  label: LocaleKeys.securityRecordingTo.tr(),
                  icon: AppIcons.clock,
                  initialValue: toTime,
                  keyboardType: TextInputType.datetime,
                  isLeftToRight: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
