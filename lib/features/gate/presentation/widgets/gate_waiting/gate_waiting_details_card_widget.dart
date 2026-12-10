import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../domain/entities/gate_visit_request_entity.dart';

class GateWaitingDetailsCardWidget extends StatelessWidget {
  const GateWaitingDetailsCardWidget({super.key, required this.request});

  final GateVisitRequestEntity request;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AppInfoList(
        lines: [
          AppInfoLineData(
              icon: AppIcons.user,
              label: LocaleKeys.gateWaitingVisitor.tr(),
              value: request.visitorName),
          AppInfoLineData(
              icon: AppIcons.house,
              label: LocaleKeys.gateWaitingUnit.tr(),
              value: request.unit),
          AppInfoLineData(
              icon: AppIcons.pencil,
              label: LocaleKeys.gateWaitingNote.tr(),
              value: request.note),
        ],
      ),
    );
  }
}
