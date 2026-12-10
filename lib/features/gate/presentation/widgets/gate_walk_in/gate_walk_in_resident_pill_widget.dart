import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_letter_avatar.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';
import '../../../domain/entities/gate_resident_entity.dart';

class GateWalkInResidentPillWidget extends StatelessWidget {
  const GateWalkInResidentPillWidget(
      {super.key, required this.resident, this.onCallPressed});

  final GateResidentEntity resident;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: AppSizes.residentPill,
      padding: EdgeInsets.symmetric(horizontal: AppSpace.s12),
      decoration:
          BoxDecoration(color: palette.field, borderRadius: AppRadii.pillAll),
      child: Row(
        children: [
          AppLetterAvatar(letter: resident.letter, isOnCard: false),
          Gap.w12,
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resident.name,
                  style: AppTextStyles.rowTitle.tint(palette.text),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                ),
                Text(
                  resident.line,
                  style: AppTextStyles.secondary.tint(palette.textSecondary),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                ),
              ],
            ),
          ),
          Gap.w12,
          AppSmallPillButton(
              label: LocaleKeys.commonCall.tr(),
              icon: AppIcons.phone,
              onPressed: onCallPressed),
        ],
      ),
    );
  }
}
