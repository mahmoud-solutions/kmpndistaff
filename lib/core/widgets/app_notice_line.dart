import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_notice_line_data.dart';

class AppNoticeLine extends StatelessWidget {
  const AppNoticeLine({super.key, required this.data});

  final AppNoticeLineData data;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Icon(data.icon, size: AppSizes.iconSmall, color: palette.icon),
        Gap.w8,
        Expanded(
            child:
                Text(data.text, style: AppTextStyles.label.tint(palette.text))),
      ],
    );
  }
}
