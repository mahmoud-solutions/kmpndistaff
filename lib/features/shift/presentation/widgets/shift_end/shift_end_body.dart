import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../domain/entities/shift_fact_entity.dart';
import '../../../domain/entities/shift_handover_item_entity.dart';
import 'shift_end_items_card_widget.dart';
import 'shift_end_note_card_widget.dart';
import 'shift_end_summary_card_widget.dart';

class ShiftEndBody extends StatelessWidget {
  const ShiftEndBody({
    super.key,
    required this.startTime,
    required this.endTime,
    required this.facts,
    required this.items,
    this.noteController,
    this.voiceNote,
  });

  final String startTime;
  final String endTime;
  final List<ShiftFactEntity> facts;
  final List<ShiftHandoverItemEntity> items;
  final TextEditingController? noteController;

  /// The voice note recorder, shown under the note when given.
  final Widget? voiceNote;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShiftEndSummaryCardWidget(
              startTime: startTime, endTime: endTime, facts: facts),
          if (items.isNotEmpty) ...[
            AppSectionHeader(title: LocaleKeys.shiftHandingOverSection.tr()),
            ShiftEndItemsCardWidget(items: items),
          ],
          Gap.h12,
          ShiftEndNoteCardWidget(controller: noteController),
          if (voiceNote case final voiceNote?) ...[
            Gap.h12,
            AppCard(child: voiceNote),
          ],
        ],
      ),
    );
  }
}
