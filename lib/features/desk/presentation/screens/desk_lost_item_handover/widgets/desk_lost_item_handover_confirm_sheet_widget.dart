import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_confirm_sheet_content.dart';
import '../../../../domain/entities/desk_lost_report_entity.dart';
import '../../../../helpers/desk_lost_helpers.dart';

class DeskLostItemHandoverConfirmSheetWidget extends StatelessWidget {
  const DeskLostItemHandoverConfirmSheetWidget({
    super.key,
    required this.itemName,
    required this.report,
    required this.onConfirm,
    required this.onCancel,
  });

  final String itemName;
  final DeskLostReportEntity report;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return AppConfirmSheetContent(
      icon: AppIcons.handshake,
      title: LocaleKeys.deskLostItemConfirmTitle.tr(namedArgs: {
        'item': itemName,
        'name': getLostReportOwnerText(report),
      }),
      message: LocaleKeys.deskLostItemConfirmLine.tr(),
      confirmLabel: LocaleKeys.deskLostItemConfirmDone.tr(),
      confirmIcon: AppIcons.packageCheck,
      cancelLabel: LocaleKeys.commonCancel.tr(),
      onConfirm: onConfirm,
      onCancel: onCancel,
    );
  }
}
