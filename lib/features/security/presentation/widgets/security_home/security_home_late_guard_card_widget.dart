import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';
import '../../../domain/entities/security_late_guard_entity.dart';

class SecurityHomeLateGuardCardWidget extends StatelessWidget {
  const SecurityHomeLateGuardCardWidget(
      {super.key, required this.guard, this.onCallPressed});

  final SecurityLateGuardEntity guard;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return AppListRowCard(
      icon: AppIcons.userX,
      title:
          LocaleKeys.securityHomeLateTitle.tr(namedArgs: {'name': guard.name}),
      subtitle: LocaleKeys.securityHomeLateLine.tr(
        namedArgs: {
          'minutes': ltrIsolate('${guard.minutesLate}'),
          'post': guard.postName
        },
      ),
      trailing: AppSmallPillButton(
        label: LocaleKeys.commonCall.tr(),
        icon: AppIcons.phone,
        onPressed: onCallPressed ?? () {},
      ),
    );
  }
}
