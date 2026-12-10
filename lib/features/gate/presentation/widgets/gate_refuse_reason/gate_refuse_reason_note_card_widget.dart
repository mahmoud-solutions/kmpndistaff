import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_text_field.dart';

class GateRefuseReasonNoteCardWidget extends StatelessWidget {
  const GateRefuseReasonNoteCardWidget({super.key, this.controller});

  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AppTextField(
        label: LocaleKeys.gateRefuseReasonNote.tr(),
        icon: AppIcons.pencil,
        hint: LocaleKeys.gateRefuseReasonNoteHint.tr(),
        controller: controller,
      ),
    );
  }
}
