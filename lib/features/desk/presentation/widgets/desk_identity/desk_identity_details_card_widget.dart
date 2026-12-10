import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';

class DeskIdentityDetailsCardWidget extends StatelessWidget {
  const DeskIdentityDetailsCardWidget({super.key, required this.facts});

  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(LocaleKeys.deskIdentityQuestion.tr(),
              style: AppTextStyles.navTitle.tint(context.palette.text)),
          Gap.h12,
          AppInfoList(lines: facts),
        ],
      ),
    );
  }
}
