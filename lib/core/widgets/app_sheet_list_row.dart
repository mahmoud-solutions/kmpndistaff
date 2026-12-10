import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';
import '../extensions/context_extensions.dart';
import '../helpers/helper_functions.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';
import 'app_letter_avatar.dart';
import 'app_pressable.dart';

class AppSheetListRow extends StatelessWidget {
  const AppSheetListRow(
      {super.key,
      required this.letter,
      required this.title,
      required this.subtitle,
      this.onTap});

  final String letter;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onTap,
      semanticLabel: title,
      builder: (context, pressed) => Opacity(
        opacity: pressed ? AppConstants.pressedOpacity : 1,
        child: SizedBox(
          height: AppSizes.sheetListRow,
          child: Row(
            children: [
              AppLetterAvatar(letter: letter),
              Gap.w12,
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.rowTitle.tint(palette.text),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.fade,
                    ),
                    Text(
                      subtitle,
                      style:
                          AppTextStyles.secondary.tint(palette.textSecondary),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.fade,
                    ),
                  ],
                ),
              ),
              Gap.w12,
              Icon(listChevronIcon(context),
                  size: AppSizes.iconInCircle, color: palette.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
