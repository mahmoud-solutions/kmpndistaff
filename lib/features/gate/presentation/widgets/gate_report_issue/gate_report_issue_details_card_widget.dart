import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_secondary_button.dart';

class GateReportIssueDetailsCardWidget extends StatelessWidget {
  const GateReportIssueDetailsCardWidget({
    super.key,
    this.onAttachPhotoPressed,
    this.descriptionController,
  });

  final VoidCallback? onAttachPhotoPressed;
  final TextEditingController? descriptionController;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppNoteField(
            label: LocaleKeys.gateReportDescription.tr(),
            hint: LocaleKeys.gateReportDescriptionHint.tr(),
            controller: descriptionController,
            isOnCard: true,
          ),
          Gap.h16,
          AppSecondaryButton(
            label: LocaleKeys.gateReportAttachPhoto.tr(),
            icon: AppIcons.camera,
            isOnCard: true,
            height: AppSizes.cardButton,
            onPressed: onAttachPhotoPressed ?? () {},
          ),
        ],
      ),
    );
  }
}
