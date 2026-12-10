import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../domain/entities/gate_home_mode.dart';
import '../../../domain/entities/gate_waiting_request_entity.dart';
import 'gate_home_break_notice_widget.dart';
import 'gate_home_offline_notice_widget.dart';
import 'gate_home_top_sheet_widget.dart';
import 'gate_home_waiting_requests_section_widget.dart';

class GateHomeBody extends StatelessWidget {
  const GateHomeBody({
    super.key,
    required this.mode,
    required this.staffName,
    required this.gateName,
    required this.shiftEndTime,
    required this.insideCount,
    required this.expectedCount,
    required this.waitingRequests,
    required this.breakEndTime,
    required this.coverName,
    required this.pendingSyncCount,
    this.hasUnreadNotifications = false,
    this.onHeaderLongPressed,
    this.onEndBreakPressed,
    this.onWaitingRequestPressed,
    this.onWaitingRequestCancelled,
  });

  final GateHomeMode mode;
  final String staffName;
  final String gateName;
  final String shiftEndTime;
  final int insideCount;
  final int expectedCount;
  final List<GateWaitingRequestEntity> waitingRequests;
  final String breakEndTime;
  final String? coverName;
  final int pendingSyncCount;
  final bool hasUnreadNotifications;
  final VoidCallback? onHeaderLongPressed;
  final VoidCallback? onEndBreakPressed;
  final ValueChanged<GateWaitingRequestEntity>? onWaitingRequestPressed;
  final ValueChanged<GateWaitingRequestEntity>? onWaitingRequestCancelled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GateHomeTopSheetWidget(
          mode: mode,
          staffName: staffName,
          gateName: gateName,
          shiftEndTime: shiftEndTime,
          insideCount: insideCount,
          expectedCount: expectedCount,
          hasUnreadNotifications: hasUnreadNotifications,
          onHeaderLongPressed: onHeaderLongPressed,
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: switch (mode) {
            GateHomeMode.onBreak => GateHomeBreakNoticeWidget(
                breakEndTime: breakEndTime,
                coverName: coverName,
                onEndBreakPressed: onEndBreakPressed),
            GateHomeMode.offline =>
              GateHomeOfflineNoticeWidget(pendingSyncCount: pendingSyncCount),
            GateHomeMode.normal => GateHomeWaitingRequestsSectionWidget(
                requests: waitingRequests,
                onCallPressed: onWaitingRequestPressed,
                onCancelPressed: onWaitingRequestCancelled,
              ),
          },
        ),
      ],
    );
  }
}
