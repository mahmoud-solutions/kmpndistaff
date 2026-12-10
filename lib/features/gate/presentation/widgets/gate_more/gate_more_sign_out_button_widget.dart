import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class GateMoreSignOutButtonWidget extends StatelessWidget {
  const GateMoreSignOutButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppSecondaryButton(
        label: LocaleKeys.commonSignOut.tr(),
        icon: AppIcons.logOut,
        onPressed: () => context.go(AppRoutes.rolePicker),
      ),
    );
  }
}
