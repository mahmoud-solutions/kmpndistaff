import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';

class AdminUncoveredShiftWidget extends StatelessWidget {
  const AdminUncoveredShiftWidget({super.key, this.onCoverPressed});

  final VoidCallback? onCoverPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(LocaleKeys.adminShiftsUnguarded.tr(),
            style: AppTextStyles.secondary.tint(context.palette.textSecondary)),
        Gap.w8,
        AppSmallPillButton(
          label: LocaleKeys.adminShiftsCover.tr(),
          icon: AppIcons.userPlus,
          isFilled: true,
          height: AppSizes.documentPill,
          onPressed: onCoverPressed ?? () {},
        ),
      ],
    );
  }
}
