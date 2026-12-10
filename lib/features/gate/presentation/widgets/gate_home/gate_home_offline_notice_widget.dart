import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_notice_card.dart';
import '../../../../../core/widgets/app_notice_line_data.dart';

class GateHomeOfflineNoticeWidget extends StatelessWidget {
  const GateHomeOfflineNoticeWidget(
      {super.key, required this.pendingSyncCount});

  final int pendingSyncCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: AppSpace.s24),
      child: AppNoticeCard(
        icon: AppIcons.wifiOff,
        title: LocaleKeys.gateHomeOfflineTitle.tr(),
        line: LocaleKeys.gateHomeOfflineLine.tr(),
        extraLines: [
          AppNoticeLineData(
            icon: AppIcons.refreshCw,
            text: LocaleKeys.gateHomeOfflinePending
                .tr(namedArgs: {'count': '$pendingSyncCount'}),
          ),
          AppNoticeLineData(
              icon: AppIcons.phone,
              text: LocaleKeys.gateHomeOfflineCallHint.tr()),
        ],
      ),
    );
  }
}
