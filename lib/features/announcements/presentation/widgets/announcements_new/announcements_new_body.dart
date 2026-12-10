import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_note_field.dart';
import '../../../../../core/widgets/app_selectable_chip_wrap.dart';
import '../../../../../core/widgets/app_text_field.dart';

class AnnouncementsNewBody extends StatelessWidget {
  const AnnouncementsNewBody({
    super.key,
    required this.types,
    required this.initialTitle,
    required this.initialText,
    required this.audience,
    required this.when,
    this.onAudiencePressed,
    this.onWhenPressed,
    this.onTypeChanged,
    this.titleController,
    this.textController,
    this.audienceController,
    this.whenController,
  });

  final List<String> types;
  final String initialTitle;
  final String initialText;
  final String audience;
  final String when;
  final VoidCallback? onAudiencePressed;
  final VoidCallback? onWhenPressed;
  final ValueChanged<int>? onTypeChanged;

  /// Given by the screen when it saves the announcement.
  final TextEditingController? titleController;
  final TextEditingController? textController;
  final TextEditingController? audienceController;
  final TextEditingController? whenController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(LocaleKeys.announcementsNewType.tr(),
                    style: AppTextStyles.label
                        .tint(context.palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: types, isOnCard: true, onSelected: onTypeChanged),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.announcementsNewTitleField.tr(),
                  icon: AppIcons.typeIcon,
                  controller: titleController,
                  initialValue: initialTitle,
                ),
                Gap.h16,
                AppNoteField(
                    label: LocaleKeys.announcementsNewText.tr(),
                    controller: textController,
                    initialValue: initialText,
                    isOnCard: true),
              ],
            ),
          ),
          Gap.h12,
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: LocaleKeys.announcementsNewAudience.tr(),
                    icon: AppIcons.users,
                    controller: audienceController,
                    initialValue: audience,
                    isReadOnly: true,
                    onTap: onAudiencePressed,
                  ),
                ),
                Gap.w8,
                Expanded(
                  child: AppTextField(
                    label: LocaleKeys.announcementsNewWhen.tr(),
                    icon: AppIcons.clock,
                    controller: whenController,
                    initialValue: when,
                    isReadOnly: true,
                    onTap: onWhenPressed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
