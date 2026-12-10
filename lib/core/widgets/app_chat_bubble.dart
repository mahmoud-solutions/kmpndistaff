import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class AppChatBubble extends StatelessWidget {
  const AppChatBubble(
      {super.key,
      required this.text,
      required this.time,
      required this.isFromStaff});

  final String text;
  final String time;
  final bool isFromStaff;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final alignment = isFromStaff
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;
    return Column(
      crossAxisAlignment:
          isFromStaff ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Align(
          alignment: alignment,
          child: Container(
            constraints: BoxConstraints(maxWidth: AppSizes.chatBubbleMaxWidth),
            padding: EdgeInsets.symmetric(
                horizontal: AppSpace.s16, vertical: AppSpace.s12),
            decoration: BoxDecoration(
              color: isFromStaff
                  ? (palette.isDark ? AppColors.graphite : AppColors.ink)
                  : palette.card,
              borderRadius: AppRadii.tileAll,
            ),
            child: Text(text,
                style: AppTextStyles.body
                    .tint(isFromStaff ? AppColors.white : palette.text)),
          ),
        ),
        Gap.h4,
        Text(time, style: AppTextStyles.secondary.tint(palette.textSecondary)),
      ],
    );
  }
}
