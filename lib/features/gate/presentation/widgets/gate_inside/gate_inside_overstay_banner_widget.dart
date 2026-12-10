import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_dark_card.dart';
import '../../../../../core/widgets/app_icon_circle.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';

class GateInsideOverstayBannerWidget extends StatelessWidget {
  const GateInsideOverstayBannerWidget(
      {super.key, required this.overstayedCount, this.onViewPressed});

  final int overstayedCount;
  final VoidCallback? onViewPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppDarkCard(
        child: Builder(
          builder: (context) => Row(
            children: [
              const AppIconCircle(icon: AppIcons.clockAlert),
              Gap.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.gateInsideOverstayTitle
                          .tr(namedArgs: {'count': '$overstayedCount'}),
                      style: AppTextStyles.rowTitle.tint(context.palette.text),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.fade,
                    ),
                    Text(
                      LocaleKeys.gateInsideOverstayLine.tr(),
                      style: AppTextStyles.secondary
                          .tint(context.palette.textSecondary),
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              Gap.w12,
              AppSmallPillButton(
                  label: LocaleKeys.commonView.tr(),
                  isFilled: false,
                  onPressed: onViewPressed ?? () {}),
            ],
          ),
        ),
      ),
    );
  }
}
