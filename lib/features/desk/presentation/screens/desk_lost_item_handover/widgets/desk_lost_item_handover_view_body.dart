import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/helpers/helper_functions.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_filter_chip_row.dart';
import '../../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../../core/widgets/app_status_body.dart';
import '../../../../domain/entities/desk_backend_entities.dart';
import '../../../../domain/entities/desk_lost_report_entity.dart';
import '../../../../helpers/desk_lost_helpers.dart';
import '../../../helpers/desk_found_item_texts.dart';
import '../../../manger/cubits/desk_lost_item_handover_cubit/desk_lost_item_handover_cubit.dart';
import '../../../manger/cubits/desk_lost_item_handover_cubit/desk_lost_item_handover_state.dart';
import 'desk_lost_item_handover_confirm_sheet_widget.dart';
import 'desk_lost_report_row_widget.dart';

class DeskLostItemHandoverViewBody extends StatelessWidget {
  const DeskLostItemHandoverViewBody({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  Future<void> _confirmHandover(
      BuildContext context, DeskLostReportEntity report) async {
    final cubit = context.read<DeskLostItemHandoverCubit>();
    final isConfirmed = await showAppFloatingSheet<bool>(
      context,
      builder: (sheetContext) => DeskLostItemHandoverConfirmSheetWidget(
        itemName: DeskFoundItemTexts.kind(item.what),
        report: report,
        onConfirm: () => Navigator.pop(sheetContext, true),
        onCancel: () => Navigator.pop(sheetContext, false),
      ),
    );
    if (isConfirmed == true) await cubit.putFoundItemHandedOver(report);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeskLostItemHandoverCubit, DeskLostItemHandoverState>(
      builder: (context, state) => switch (state) {
        DeskLostItemHandoverInitialState() ||
        DeskLostItemHandoverLoadingState() =>
          const AppStatusBody.loading(),
        DeskLostItemHandoverFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.deskLostItemReportsFailed.tr(),
            line: message,
          ),
        DeskLostItemHandoverEmptyState() ||
        DeskLostItemHandoverHandOverSuccessState() =>
          AppStatusBody.message(
            icon: AppIcons.inbox,
            title: LocaleKeys.deskLostItemNoReports.tr(),
            line: LocaleKeys.deskLostItemNoReportsLine.tr(),
          ),
        _ => _buildReports(context, state),
      },
    );
  }

  Widget _buildReports(BuildContext context, DeskLostItemHandoverState state) {
    final cubit = context.read<DeskLostItemHandoverCubit>();
    final likelyReports = getLikelyLostReports(state.reports);
    final shownReports = getShownLostReports(
        reports: state.reports, isLikelyOnly: state.isLikelyOnly);
    final isBusy = state is DeskLostItemHandoverHandOverLoadingState;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFilterChipRow(
          labels: [
            LocaleKeys.deskLostItemFilterLikely
                .tr(namedArgs: {'count': '${likelyReports.length}'}),
            LocaleKeys.deskLostItemFilterAll
                .tr(namedArgs: {'count': '${state.reports.length}'}),
          ],
          selectedIndex: state.isLikelyOnly ? 0 : 1,
          onSelected: (index) => cubit.selectFilter(index == 0),
        ),
        Gap.h16,
        if (shownReports.isEmpty)
          AppStatusBody.message(
            icon: AppIcons.searchX,
            title: LocaleKeys.deskLostItemNoLikelyReports.tr(),
            line: LocaleKeys.deskLostItemNoLikelyReportsLine.tr(),
          )
        else
          Padding(
            padding: AppSpace.screenHorizontal,
            child: AppSpacedColumn(
              children: [
                for (final report in shownReports)
                  DeskLostReportRowWidget(
                    report: report,
                    onPressed:
                        isBusy ? null : () => _confirmHandover(context, report),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
