import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class AnnouncementsMoreBody extends StatelessWidget {
  const AnnouncementsMoreBody({super.key, this.onSignOutPressed});

  final VoidCallback? onSignOutPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(title: LocaleKeys.commonMore.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSecondaryButton(
            label: LocaleKeys.commonSignOut.tr(),
            icon: AppIcons.logOut,
            onPressed: onSignOutPressed,
          ),
        ),
      ],
    );
  }
}
