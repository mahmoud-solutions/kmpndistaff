import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_photo_placeholder.dart';

class ResidentsAdBody extends StatelessWidget {
  const ResidentsAdBody(
      {super.key,
      required this.title,
      required this.description,
      required this.facts});

  final String title;
  final String description;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPhotoPlaceholder(
              icon: AppIcons.image,
              semanticLabel: LocaleKeys.residentsAdTitle.tr()),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.section.tint(palette.text)),
                Gap.h8,
                Text(description,
                    style: AppTextStyles.body.tint(palette.textSecondary)),
                Gap.h16,
                AppInfoList(lines: facts),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
