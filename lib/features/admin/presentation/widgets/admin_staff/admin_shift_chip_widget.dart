import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class AdminShiftChipWidget extends StatelessWidget {
  const AdminShiftChipWidget({super.key, required this.isOnShift});

  final bool isOnShift;

  @override
  Widget build(BuildContext context) {
    return AppStatusChip(
      icon: isOnShift ? AppIcons.circleCheck : AppIcons.moon,
      label: isOnShift
          ? LocaleKeys.adminStaffOnShift.tr()
          : LocaleKeys.adminStaffOffShift.tr(),
    );
  }
}
