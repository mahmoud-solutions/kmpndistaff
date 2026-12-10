import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_pressable.dart';
import 'app_text_link.dart';

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader(
      {super.key, required this.title, this.linkLabel, this.onLinkPressed});

  final String title;
  final String? linkLabel;
  final VoidCallback? onLinkPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: EdgeInsets.only(top: AppSpace.s24, bottom: AppSpace.s12),
      child: Row(
        children: [
          Expanded(
              child:
                  Text(title, style: AppTextStyles.section.tint(palette.text))),
          if (linkLabel != null)
            palette.isDark
                ? AppPressable(
                    onTap: onLinkPressed,
                    semanticLabel: linkLabel,
                    builder: (context, pressed) => Text(linkLabel!,
                        style: AppTextStyles.label.tint(AppColors.grey400)),
                  )
                : AppTextLink(label: linkLabel!, onPressed: onLinkPressed),
        ],
      ),
    );
  }
}
