import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_secondary_button.dart';
import '../../../../../core/widgets/app_text_field.dart';
import '../../../../../core/widgets/app_text_link.dart';
import '../../../domain/entities/gate_resident_entity.dart';
import 'gate_walk_in_resident_pill_widget.dart';

class GateWalkInDetailsCardWidget extends StatelessWidget {
  const GateWalkInDetailsCardWidget({
    super.key,
    required this.resident,
    required this.visitorNameController,
    this.noteController,
    this.onChangeResidentPressed,
    this.onCallResidentPressed,
    this.isResidentChosen = true,
  });

  final GateResidentEntity resident;
  final TextEditingController visitorNameController;
  final TextEditingController? noteController;
  final VoidCallback? onChangeResidentPressed;
  final VoidCallback? onCallResidentPressed;

  /// False until a resident is picked: the card then shows a search button
  /// in place of the resident, the call button and «تغيير الساكن».
  final bool isResidentChosen;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.gateWalkInForWhom.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          if (isResidentChosen) ...[
            GateWalkInResidentPillWidget(
                resident: resident,
                onCallPressed: onCallResidentPressed ?? () {}),
            Gap.h8,
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppTextLink(
                label: LocaleKeys.gateWalkInChangeResident.tr(),
                onPressed: onChangeResidentPressed ?? () {},
              ),
            ),
          ] else
            AppSecondaryButton(
              label: LocaleKeys.gateBackendSearchResident.tr(),
              icon: AppIcons.search,
              isOnCard: true,
              onPressed: onChangeResidentPressed ?? () {},
            ),
          Gap.h16,
          AppTextField(
            label: LocaleKeys.gateWalkInVisitorName.tr(),
            icon: AppIcons.user,
            controller: visitorNameController,
          ),
          Gap.h16,
          AppTextField(
            label: LocaleKeys.gateWalkInNote.tr(),
            icon: AppIcons.pencil,
            hint: LocaleKeys.gateWalkInNoteHint.tr(),
            controller: noteController,
          ),
        ],
      ),
    );
  }
}
