import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppPageHeader extends StatelessWidget {
  const AppPageHeader(
      {super.key, required this.title, this.subtitle, this.trailingAction});

  final String title;
  final String? subtitle;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
          AppSpace.s16, AppSizes.pageHeaderTop, AppSpace.s16, AppSpace.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: Text(title,
                      style: AppTextStyles.display.tint(palette.text))),
              if (trailingAction != null) trailingAction!,
            ],
          ),
          if (subtitle != null) ...[
            Gap.h4,
            Text(subtitle!,
                style: AppTextStyles.body.tint(palette.textSecondary))
          ],
        ],
      ),
    );
  }
}
