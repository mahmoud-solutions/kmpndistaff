import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/helpers/helper_functions.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_text_styles.dart';
import '../../../../../../core/widgets/app_card.dart';
import '../../../../../../core/widgets/app_ltr_text.dart';
import '../../../../domain/entities/finance_issue_form_entity.dart';

class FinanceIssueSummaryWidget extends StatelessWidget {
  const FinanceIssueSummaryWidget({super.key, required this.form});

  final FinanceIssueFormEntity form;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final preview = form.preview;
    final secondary = AppTextStyles.secondary.tint(palette.textSecondary);
    final notes = <String>[
      if (!form.isAllOwners && form.unitIds.isEmpty)
        LocaleKeys.financeIssueV2PickUnitsFirst.tr(),
      if (form.isPreviewLoading) LocaleKeys.financeIssueV2Loading.tr(),
      if (preview != null && preview.count == 0)
        LocaleKeys.financeIssueV2NothingToIssue.tr(),
      if (preview != null && preview.alreadyBilled > 0)
        LocaleKeys.financeIssueV2AlreadyBilled
            .tr(namedArgs: {'count': ltrIsolate('${preview.alreadyBilled}')}),
      if (preview != null && preview.skipped > 0)
        LocaleKeys.financeIssueV2NoRateFor
            .tr(namedArgs: {'count': ltrIsolate('${preview.skipped}')}),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppLtrText('${preview?.count ?? 0}',
                  style: AppTextStyles.bigNumber.tint(palette.text)),
              Gap.w8,
              Text(LocaleKeys.financeIssueToIssue.tr(),
                  style: AppTextStyles.body.tint(palette.textSecondary)),
            ],
          ),
          Row(
            children: [
              AppLtrText(
                  formatThousands(((preview?.totalPiastres ?? 0) / 100).round()),
                  style: AppTextStyles.bigNumber.tint(palette.text)),
              Gap.w8,
              Text(LocaleKeys.financeIssueTotal.tr(),
                  style: AppTextStyles.body.tint(palette.textSecondary)),
            ],
          ),
          for (final note in notes) ...[
            Gap.h4,
            Text(note, style: secondary),
          ],
        ],
      ),
    );
  }
}
