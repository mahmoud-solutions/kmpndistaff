import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_selectable_filter_chip_row.dart';
import '../../../domain/entities/gate_visit_entity.dart';
import '../gate_shared/gate_visit_list_widget.dart';
import 'gate_inside_overstay_banner_widget.dart';

class GateInsideBody extends StatelessWidget {
  const GateInsideBody({
    super.key,
    required this.totalCount,
    required this.overstayedCount,
    required this.filters,
    required this.visits,
  });

  final int totalCount;
  final int overstayedCount;
  final List<String> filters;
  final List<GateVisitEntity> visits;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.gateInsideTitle.tr(),
          subtitle: LocaleKeys.gateInsideSubtitle
              .tr(namedArgs: {'count': '$totalCount'}),
        ),
        AppSelectableFilterChipRow(labels: filters),
        Gap.h16,
        GateInsideOverstayBannerWidget(overstayedCount: overstayedCount),
        Gap.h12,
        GateVisitListWidget(visits: visits),
      ],
    );
  }
}
