import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_icon_label.dart';

class FollowupAverageWidget extends StatelessWidget {
  const FollowupAverageWidget({super.key, required this.average});

  final String average;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppIconLabel(
      label: ltrIsolate(average),
      icon: AppIcons.star,
      style: AppTextStyles.rowTitle,
      color: palette.text,
      iconColor: palette.iconPlain,
      iconSize: AppSizes.iconSmall,
      gap: Gap.w4,
    );
  }
}
