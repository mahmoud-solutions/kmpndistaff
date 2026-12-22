import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_card.dart';
import '../../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../../core/widgets/app_info_list.dart';
import '../../../../../../core/widgets/app_status_chip.dart';
import '../../../../../../core/widgets/app_summary_card.dart';
import '../../../../domain/entities/residents_backend_entities.dart';
import '../../../../helpers/residents_helpers.dart';

class ResidentsCardDetailViewBody extends StatelessWidget {
  const ResidentsCardDetailViewBody({super.key, required this.card});

  final ResidentCardRowEntity card;

  @override
  Widget build(BuildContext context) {
    final lines = [
      AppInfoLineData(
        icon: getCardIcon(card.kind),
        label: LocaleKeys.residentsBackendCardKind.tr(),
        value: getCardKindText(card.kind),
      ),
      if (card.serial case final serial? when serial.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.hash,
          label: LocaleKeys.residentsBackendCardSerial.tr(),
          value: serial,
        ),
      AppInfoLineData(
        icon: AppIcons.user,
        label: LocaleKeys.residentsBackendCardHolder.tr(),
        value: card.holderName,
      ),
      if (card.unitName case final unitName? when unitName.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.building,
          label: LocaleKeys.residentsBackendCardUnit.tr(),
          value: unitName,
        ),
      if (card.issuedAt case final issuedAt?)
        AppInfoLineData(
          icon: AppIcons.calendar,
          label: LocaleKeys.residentsBackendCardIssuedAt.tr(),
          value: getDateText(issuedAt),
        ),
      if (card.lastUsedAt case final lastUsedAt?)
        AppInfoLineData(
          icon: AppIcons.clock,
          label: LocaleKeys.residentsBackendCardLastUsed.tr(),
          value: getDateText(lastUsedAt),
        ),
      if (card.blockReason case final reason? when reason.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.ban,
          label: LocaleKeys.residentsBackendCardBlockReason.tr(),
          value: reason,
        ),
    ];
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(
            chip: AppStatusChip(
              icon: getCardIcon(card.kind),
              label: getCardStatusText(card.status),
            ),
            title: card.holderName,
            line: getCardLine(card),
          ),
          Gap.h12,
          AppCard(child: AppInfoList(lines: lines)),
        ],
      ),
    );
  }
}
