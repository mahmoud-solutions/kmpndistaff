import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class GatePlateResultRegisteredStatusWidget extends StatelessWidget {
  const GatePlateResultRegisteredStatusWidget(
      {super.key, required this.carName});

  final String carName;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppStatusChip(
            icon: AppIcons.badgeCheck,
            label: LocaleKeys.gatePlateRegistered.tr()),
        Gap.w12,
        Expanded(
          child: Text(
            carName,
            textAlign: TextAlign.end,
            style: AppTextStyles.rowTitle.tint(context.palette.text),
          ),
        ),
      ],
    );
  }
}
