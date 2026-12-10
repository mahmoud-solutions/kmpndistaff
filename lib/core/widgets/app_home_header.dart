import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../extensions/context_extensions.dart';
import '../localization/locale_keys.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_icons.dart';
import '../theme/app_text_styles.dart';
import 'app_letter_avatar.dart';
import 'app_round_icon_button.dart';

class AppHomeHeader extends StatelessWidget {
  const AppHomeHeader({
    super.key,
    required this.letter,
    required this.greeting,
    required this.line,
    this.onNotificationsPressed,
    this.onNotificationsLongPressed,
    this.hasUnreadNotifications = false,
    this.trailingAction,
    this.extraActions = const [],
  });

  final String letter;
  final String greeting;
  final String line;
  final VoidCallback? onNotificationsPressed;
  final VoidCallback? onNotificationsLongPressed;
  final bool hasUnreadNotifications;
  final Widget? trailingAction;
  final List<Widget> extraActions;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        AppLetterAvatar(letter: letter),
        Gap.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: AppTextStyles.navTitle.tint(palette.text),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
              ),
              Text(
                line,
                style: AppTextStyles.secondary.tint(palette.textSecondary),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
              ),
            ],
          ),
        ),
        for (final action in extraActions) ...[action, Gap.w8],
        if (trailingAction != null)
          trailingAction!
        else
          GestureDetector(
            onLongPress: onNotificationsLongPressed,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AppRoundIconButton(
                  icon: AppIcons.bell,
                  semanticLabel: LocaleKeys.commonNotifications.tr(),
                  onPressed: onNotificationsPressed,
                  isOnCard: true,
                ),
                if (hasUnreadNotifications)
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: Container(
                      width: AppSizes.unreadDot,
                      height: AppSizes.unreadDot,
                      decoration: BoxDecoration(
                          color: palette.iconPlain, shape: BoxShape.circle),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
