import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_round_icon_button.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../domain/entities/gate_visit_entity.dart';
import '../gate_shared/gate_visit_list_widget.dart';
import 'gate_shift_log_summary_widget.dart';

class GateShiftLogBody extends StatelessWidget {
  const GateShiftLogBody({
    super.key,
    required this.entriesCount,
    required this.refusalsCount,
    required this.shiftStartTime,
    required this.filters,
    required this.entries,
  });

  final int entriesCount;
  final int refusalsCount;
  final String shiftStartTime;
  final List<String> filters;
  final List<GateVisitEntity> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.gateLogTitle.tr(),
          trailingAction: AppRoundIconButton(
            icon: AppIcons.download,
            semanticLabel: LocaleKeys.gateLogDownload.tr(),
            onPressed: () {},
          ),
        ),
        AppSelectableFilterChipRow(labels: filters),
        Gap.h16,
        GateShiftLogSummaryWidget(
          entriesCount: entriesCount,
          refusalsCount: refusalsCount,
          shiftStartTime: shiftStartTime,
        ),
        Gap.h12,
        GateVisitListWidget(visits: entries),
      ],
    );
  }
}
