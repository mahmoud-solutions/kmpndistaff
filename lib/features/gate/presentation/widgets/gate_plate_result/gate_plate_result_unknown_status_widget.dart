import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class GatePlateResultUnknownStatusWidget extends StatelessWidget {
  const GatePlateResultUnknownStatusWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppStatusChip(
            icon: AppIcons.circleHelp, label: LocaleKeys.gatePlateUnknown.tr()),
        Gap.h8,
        Text(LocaleKeys.gatePlateUnknownLine.tr(),
            style: AppTextStyles.body.tint(context.palette.textSecondary)),
      ],
    );
  }
}
