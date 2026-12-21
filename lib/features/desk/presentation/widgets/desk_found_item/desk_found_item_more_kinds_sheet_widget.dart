import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_filter_chip.dart';
import '../../../../../core/widgets/app_floating_sheet_frame.dart';
import '../../../helpers/desk_found_item_helpers.dart';
import '../../helpers/desk_found_item_texts.dart';

class DeskFoundItemMoreKindsSheetWidget extends StatelessWidget {
  const DeskFoundItemMoreKindsSheetWidget({
    super.key,
    required this.selectedKindCode,
    required this.onKindSelected,
  });

  final String selectedKindCode;
  final ValueChanged<String> onKindSelected;

  @override
  Widget build(BuildContext context) {
    return AppFloatingSheetFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(LocaleKeys.deskFoundItemMoreKindsTitle.tr(),
              style: AppTextStyles.navTitle.tint(context.palette.text)),
          Gap.h16,
          Wrap(
            spacing: AppSpace.s8,
            runSpacing: AppSpace.s8,
            children: [
              for (final code in getFoundItemMoreKindCodes())
                AppFilterChip(
                  label: DeskFoundItemTexts.kind(code),
                  isSelected: code == selectedKindCode,
                  onTap: () => onKindSelected(code),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
