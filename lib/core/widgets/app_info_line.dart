import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_info_line_data.dart';

class AppInfoLine extends StatelessWidget {
  const AppInfoLine({super.key, required this.data});

  final AppInfoLineData data;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      height: AppSizes.infoLine,
      child: Row(
        children: [
          Icon(data.icon, size: AppSizes.iconInCircle, color: palette.icon),
          Gap.w8,
          Text(data.label,
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
          Gap.w12,
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: data.trailing ??
                  Text(
                    data.value,
                    style: AppTextStyles.rowTitle.tint(palette.text),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.fade,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
