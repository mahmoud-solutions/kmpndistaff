import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_home_header.dart';
import '../../../../../core/widgets/app_round_icon_button.dart';
import '../../../../../core/widgets/app_top_sheet.dart';
import '../../../domain/entities/gate_alert_kind.dart';
import '../../../domain/entities/gate_home_mode.dart';
import '../../gate_routes.dart';
import 'gate_home_counter_tiles_widget.dart';
import 'gate_home_quick_actions_row_widget.dart';
import 'gate_home_scan_hero_card_widget.dart';

class GateHomeTopSheetWidget extends StatelessWidget {
  const GateHomeTopSheetWidget({
    super.key,
    required this.mode,
    required this.staffName,
    required this.gateName,
    required this.shiftEndTime,
    required this.insideCount,
    required this.expectedCount,
    this.hasUnreadNotifications = false,
    this.onHeaderLongPressed,
  });

  final GateHomeMode mode;
  final String staffName;
  final String gateName;
  final String shiftEndTime;
  final int insideCount;
  final int expectedCount;
  final bool hasUnreadNotifications;
  final VoidCallback? onHeaderLongPressed;

  bool get _isOnBreak => mode == GateHomeMode.onBreak;

  String get _scanLine => switch (mode) {
        GateHomeMode.onBreak => LocaleKeys.gateHomeScanStoppedLine.tr(),
        GateHomeMode.offline => LocaleKeys.gateHomeScanLineOffline.tr(),
        GateHomeMode.normal => LocaleKeys.gateHomeScanLine.tr(),
      };

  @override
  Widget build(BuildContext context) {
    return AppTopSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onLongPress: onHeaderLongPressed,
            child: AppHomeHeader(
              letter: firstLetter(staffName),
              greeting: LocaleKeys.commonGoodMorning
                  .tr(namedArgs: {'name': staffName.split(' ').first}),
              line: LocaleKeys.gateHomeShiftLine.tr(namedArgs: {
                'gate': gateName,
                'time': formatClock(shiftEndTime)
              }),
              onNotificationsPressed: () =>
                  context.push(GateRoutes.notifications),
              onNotificationsLongPressed: () =>
                  context.push(GateRoutes.emergencyAccess),
              hasUnreadNotifications: hasUnreadNotifications,
              extraActions: [
                AppRoundIconButton(
                  icon: AppIcons.search,
                  semanticLabel: LocaleKeys.commonSearch.tr(),
                  isOnCard: true,
                  onPressed: () => context.push(GateRoutes.search),
                ),
              ],
            ),
          ),
          Gap.h16,
          GestureDetector(
            onLongPress: () =>
                context.push(GateRoutes.alert(GateAlertKind.lockdown)),
            child: GateHomeScanHeroCardWidget(
              title: _isOnBreak
                  ? LocaleKeys.gateHomeScanStopped.tr()
                  : LocaleKeys.gateHomeScanTitle.tr(),
              line: _scanLine,
              isDisabled: _isOnBreak,
              onTap: () => context.push(GateRoutes.scanner),
            ),
          ),
          Gap.h12,
          GateHomeQuickActionsRowWidget(
            areAllDisabled: _isOnBreak,
            isNewVisitorDisabled: mode == GateHomeMode.offline,
            onNewVisitorPressed: () => context.push(GateRoutes.walkIn),
            onDeliveryPressed: () => context.go(GateRoutes.expectedDeliveries),
            onPlatePressed: () => context.push(GateRoutes.plate),
          ),
          Gap.h12,
          GateHomeCounterTilesWidget(
            insideCount: insideCount,
            expectedCount: expectedCount,
            onInsidePressed: () => context.go(GateRoutes.inside),
            onExpectedPressed: () => context.go(GateRoutes.expected),
          ),
        ],
      ),
    );
  }
}
