import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_page_header.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../domain/entities/shift_handover_entity.dart';
import 'shift_start_handover_card_widget.dart';
import 'shift_start_summary_card_widget.dart';

class ShiftStartBody extends StatelessWidget {
  const ShiftStartBody({
    super.key,
    required this.greeting,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.postName,
    required this.roleName,
    this.handover,
  });

  /// For example «صباح الخير، محمود».
  final String greeting;
  final String date;
  final String startTime;
  final String endTime;
  final String postName;
  final String roleName;

  /// Hidden when the previous shift left nothing.
  final ShiftHandoverEntity? handover;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: greeting,
          subtitle: LocaleKeys.shiftReadyLine.tr(),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ShiftStartSummaryCardWidget(
                date: date,
                startTime: startTime,
                endTime: endTime,
                postName: postName,
                roleName: roleName,
              ),
              if (handover case final handover?) ...[
                AppSectionHeader(title: LocaleKeys.shiftHandoverSection.tr()),
                ShiftStartHandoverCardWidget(handover: handover),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
