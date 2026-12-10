import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_notice_card.dart';
import '../../gate_routes.dart';

class GateHomeBreakNoticeWidget extends StatelessWidget {
  const GateHomeBreakNoticeWidget(
      {super.key,
      required this.breakEndTime,
      this.coverName,
      this.onEndBreakPressed});

  final String breakEndTime;

  /// Left out of the line when the cover is not known.
  final String? coverName;

  /// Defaults to going back to the normal home (design build).
  final VoidCallback? onEndBreakPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: AppSpace.s24),
      child: AppNoticeCard(
        icon: AppIcons.coffee,
        title: LocaleKeys.gateHomeBreakTitle.tr(),
        line: coverName == null
            ? LocaleKeys.gateHomeBreakLineNoCover
                .tr(namedArgs: {'time': formatClock(breakEndTime)})
            : LocaleKeys.gateHomeBreakLine.tr(namedArgs: {
                'time': formatClock(breakEndTime),
                'name': coverName!
              }),
        buttonLabel: LocaleKeys.gateHomeEndBreak.tr(),
        buttonIcon: AppIcons.play,
        onButtonPressed: onEndBreakPressed ?? () => context.go(GateRoutes.home),
      ),
    );
  }
}
