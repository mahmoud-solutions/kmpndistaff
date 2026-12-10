import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_pinned_actions.dart';
import '../../../../../core/widgets/app_primary_button.dart';

class GatePlateSearchActionsWidget extends StatelessWidget {
  const GatePlateSearchActionsWidget(
      {super.key, this.onSearchPressed, this.onUnknownPreview});

  final VoidCallback? onSearchPressed;
  final VoidCallback? onUnknownPreview;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      primary: GestureDetector(
        onLongPress: onUnknownPreview,
        child: AppPrimaryButton(
          label: LocaleKeys.gatePlateSearch.tr(),
          icon: AppIcons.search,
          onPressed: onSearchPressed,
        ),
      ),
    );
  }
}
