import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../../core/helpers/call_contact.dart';
import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_round_icon_button.dart';
import '../../../../domain/entities/desk_lost_report_entity.dart';
import '../../../../helpers/desk_lost_helpers.dart';
import '../../../helpers/desk_found_item_texts.dart';

class DeskLostReportRowWidget extends StatelessWidget {
  const DeskLostReportRowWidget({
    super.key,
    required this.report,
    this.onPressed,
  });

  final DeskLostReportEntity report;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final kindText = DeskFoundItemTexts.kind(report.what);
    return AppListRowCard(
      icon: report.isLikelyMatch ? AppIcons.search : AppIcons.archive,
      title: getLostReportOwnerText(report),
      subtitle: getJoinedText([
        report.isLikelyMatch
            ? LocaleKeys.deskLostItemLikelyMatch
                .tr(namedArgs: {'item': kindText})
            : kindText,
        getLostReportLine(report),
      ]),
      showsChevron: false,
      trailing: AppRoundIconButton(
        icon: AppIcons.phone,
        semanticLabel: LocaleKeys.deskLostItemCallResident.tr(),
        isOnCard: true,
        onPressed: () => callContact(context, report.reporterPhone),
      ),
      onTap: onPressed,
    );
  }
}
