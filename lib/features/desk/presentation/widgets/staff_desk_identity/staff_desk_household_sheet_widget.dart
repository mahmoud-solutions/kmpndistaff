import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_choice_data.dart';
import '../../../../../core/widgets/app_choice_list.dart';
import '../../../../../core/widgets/app_floating_sheet_frame.dart';
import '../../../../../core/widgets/app_primary_button.dart';
import '../../../domain/entities/desk_backend_entities.dart';

class StaffDeskHouseholdSheetWidget extends StatefulWidget {
  const StaffDeskHouseholdSheetWidget({
    super.key,
    required this.members,
    required this.onMemberPicked,
  });

  final List<DeskHouseholdMemberEntity> members;
  final ValueChanged<DeskHouseholdMemberEntity> onMemberPicked;

  @override
  State<StaffDeskHouseholdSheetWidget> createState() =>
      _StaffDeskHouseholdSheetWidgetState();
}

class _StaffDeskHouseholdSheetWidgetState
    extends State<StaffDeskHouseholdSheetWidget> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppFloatingSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            LocaleKeys.deskBackendChooseHouseholdMember.tr(),
            style: AppTextStyles.section.tint(palette.text),
          ),
          Gap.h16,
          AppChoiceList(
            isOnCard: true,
            choices: [
              for (final member in widget.members)
                AppChoiceData(
                  icon: AppIcons.user,
                  title: member.name,
                  line: member.role ?? '',
                ),
            ],
            onChanged: (index) => _selectedIndex = index,
          ),
          Gap.h20,
          AppPrimaryButton(
            label: LocaleKeys.deskBackendDeliverToResident.tr(),
            icon: AppIcons.check,
            onPressed: () =>
                widget.onMemberPicked(widget.members[_selectedIndex]),
          ),
        ],
      ),
    );
  }
}
