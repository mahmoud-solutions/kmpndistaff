import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/helpers/helper_functions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_filter_chip.dart';
import '../../../helpers/desk_found_item_helpers.dart';
import '../../helpers/desk_found_item_texts.dart';
import 'desk_found_item_more_kinds_sheet_widget.dart';

class DeskFoundItemKindChipsWidget extends StatelessWidget {
  const DeskFoundItemKindChipsWidget({
    super.key,
    required this.selectedKindCode,
    required this.onKindSelected,
  });

  final String selectedKindCode;
  final ValueChanged<String> onKindSelected;

  Future<void> _openMoreKinds(BuildContext context) async {
    final kindCode = await showAppFloatingSheet<String>(
      context,
      builder: (sheetContext) => DeskFoundItemMoreKindsSheetWidget(
        selectedKindCode: selectedKindCode,
        onKindSelected: (code) => Navigator.pop(sheetContext, code),
      ),
    );
    if (kindCode != null) onKindSelected(kindCode);
  }

  @override
  Widget build(BuildContext context) {
    final isMoreKindSelected = getIsFoundItemMoreKind(selectedKindCode);
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        for (final code in foundItemMainKindCodes)
          AppFilterChip(
            label: DeskFoundItemTexts.kind(code),
            isSelected: code == selectedKindCode,
            isOnCard: true,
            onTap: () => onKindSelected(code),
          ),
        AppFilterChip(
          label: isMoreKindSelected
              ? DeskFoundItemTexts.kind(selectedKindCode)
              : LocaleKeys.deskFoundItemMoreKinds.tr(),
          icon: AppIcons.chevronDown,
          isSelected: isMoreKindSelected,
          isOnCard: true,
          onTap: () => _openMoreKinds(context),
        ),
      ],
    );
  }
}
