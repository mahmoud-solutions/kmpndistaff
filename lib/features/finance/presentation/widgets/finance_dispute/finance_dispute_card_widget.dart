import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_document_row.dart';
import '../../../../../core/widgets/app_status_chip.dart';

class FinanceDisputeCardWidget extends StatelessWidget {
  const FinanceDisputeCardWidget({
    super.key,
    required this.title,
    required this.residentName,
    required this.residentText,
    this.onReceiptPressed,
  });

  final String title;
  final String residentName;
  final String residentText;
  final VoidCallback? onReceiptPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(
              icon: AppIcons.messageSquareWarning,
              label: LocaleKeys.financeDisputeNewDispute.tr()),
          Gap.h8,
          Text(title, style: AppTextStyles.navTitle.tint(palette.text)),
          Gap.h16,
          Text(
            LocaleKeys.financeDisputeWrote
                .tr(namedArgs: {'name': residentName}),
            style: AppTextStyles.label.tint(palette.textSecondary),
          ),
          Gap.h8,
          Text(residentText, style: AppTextStyles.body.tint(palette.text)),
          Gap.h12,
          AppDocumentRow(
            icon: AppIcons.receipt,
            name: LocaleKeys.financeDisputeReceipt.tr(),
            status: LocaleKeys.financeDisputeAttachedByResident.tr(),
            isAttached: true,
            viewLabel: LocaleKeys.commonView.tr(),
            captureLabel: LocaleKeys.commonCapture.tr(),
            onView: onReceiptPressed ?? () {},
          ),
        ],
      ),
    );
  }
}
