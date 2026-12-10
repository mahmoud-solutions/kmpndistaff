import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_note_field.dart';

class ShiftEndNoteCardWidget extends StatelessWidget {
  const ShiftEndNoteCardWidget({super.key, this.controller});

  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AppNoteField(
        label: LocaleKeys.shiftNoteLabel.tr(),
        hint: LocaleKeys.shiftNoteHint.tr(),
        controller: controller,
        isOnCard: true,
      ),
    );
  }
}
