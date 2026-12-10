import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_small_pill_button.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../domain/entities/help_contact_entity.dart';

class HelpContactsListWidget extends StatelessWidget {
  const HelpContactsListWidget(
      {super.key, required this.contacts, this.onCallPressed});

  final List<HelpContactEntity> contacts;
  final ValueChanged<int>? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return AppSpacedColumn(
      children: [
        for (var i = 0; i < contacts.length; i++)
          AppListRowCard(
            icon: contacts[i].icon,
            title: contacts[i].title,
            subtitle: contacts[i].hours,
            trailing: AppSmallPillButton(
              label: LocaleKeys.commonCall.tr(),
              icon: AppIcons.phone,
              onPressed:
                  onCallPressed == null ? () {} : () => onCallPressed!(i),
            ),
          ),
      ],
    );
  }
}
