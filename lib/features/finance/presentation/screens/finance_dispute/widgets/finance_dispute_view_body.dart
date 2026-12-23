import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/extensions/context_extensions.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/network/storage_files.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/theme/app_text_styles.dart';
import '../../../../../../core/widgets/app_card.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_ltr_text.dart';
import '../../../../../../core/widgets/app_section_header.dart';
import '../../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../../core/widgets/app_status_body.dart';
import '../../../../../../core/widgets/app_storage_photo.dart';
import '../../../../helpers/finance_helpers.dart';
import '../../../manger/cubits/finance_dispute_cubit/finance_dispute_cubit.dart';
import '../../../manger/cubits/finance_dispute_cubit/finance_dispute_state.dart';
import 'finance_dispute_decision_widget.dart';

class FinanceDisputeViewBody extends StatelessWidget {
  const FinanceDisputeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    return BlocBuilder<FinanceDisputeCubit, FinanceDisputeState>(
      builder: (context, state) {
        if (state is FinanceDisputeFailureState) {
          return AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.financeDisputeTitle.tr(),
            line: state.message,
          );
        }
        final detail = state.detail;
        if (detail == null) return const AppStatusBody.loading();
        final cubit = context.read<FinanceDisputeCubit>();
        return Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(LocaleKeys.financeDisputeV2Bill.tr(),
                        style:
                            AppTextStyles.label.tint(palette.textSecondary)),
                    Gap.h4,
                    AppLtrText(getMoneyText(detail.balancePiastres),
                        style: AppTextStyles.display.tint(palette.text)),
                    Text(
                      [
                        getLocalizedText(
                            arabic: detail.billTitleAr,
                            english: detail.billTitleEn,
                            languageCode: languageCode),
                        detail.unitName,
                        detail.billNumber,
                      ]
                          .whereType<String>()
                          .where((part) => part.isNotEmpty)
                          .join(' · '),
                      style: AppTextStyles.body.tint(palette.textSecondary),
                    ),
                  ],
                ),
              ),
              AppSectionHeader(
                  title: LocaleKeys.financeDisputeV2ResidentWrote.tr()),
              AppListRowCard(
                icon: AppIcons.user,
                title: [detail.submitterName, getDisputeReasonText(detail.reason)]
                    .whereType<String>()
                    .join(' · '),
                subtitle: detail.details,
                showsChevron: false,
              ),
              AppSectionHeader(
                  title: LocaleKeys.financeDisputeV2Attachments.tr()),
              if (detail.attachmentPaths.isEmpty)
                AppListRowCard(
                  icon: AppIcons.paperclip,
                  title: LocaleKeys.financeDisputeV2NoAttachments.tr(),
                  showsChevron: false,
                )
              else
                AppSpacedColumn(
                  children: [
                    for (final path in detail.attachmentPaths)
                      AppStoragePhoto(
                        bucket: StorageFiles.receipts,
                        path: path,
                        semanticLabel:
                            LocaleKeys.financeDisputeV2Attachments.tr(),
                        viewerPaths: detail.attachmentPaths,
                        aspectRatio: 3 / 4,
                      ),
                  ],
                ),
              if (getIsDisputeAnswered(detail)) ...[
                AppSectionHeader(title: LocaleKeys.financeDisputeV2Decision.tr()),
                AppListRowCard(
                  icon: getDisputeDecisionIcon(detail.decision ?? 'reject'),
                  title: getDisputeDecidedText(detail),
                  subtitle: detail.decisionNote,
                  showsChevron: false,
                ),
              ] else ...[
                AppSectionHeader(title: LocaleKeys.financeDisputeV2Decision.tr()),
                FinanceDisputeDecisionWidget(
                  selectedDecision: state.decision,
                  balancePiastres: detail.balancePiastres,
                  amountController: cubit.amountController,
                  noteController: cubit.noteController,
                  onDecisionSelected: cubit.selectDecision,
                ),
              ],
              Gap.h24,
            ],
          ),
        );
      },
    );
  }
}
