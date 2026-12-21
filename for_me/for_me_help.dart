import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';

class HelpContactEntity {
  const HelpContactEntity(
      {required this.icon, required this.title, required this.hours});

  final IconData icon;
  final String title;
  final String hours;
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  List<HelpContactEntity> get _contacts => [
        HelpContactEntity(
          icon: AppIcons.headset,
          title: LocaleKeys.helpControlRoom.tr(),
          hours: LocaleKeys.helpAllDay.tr(),
        ),
        HelpContactEntity(
          icon: AppIcons.building,
          title: LocaleKeys.helpManagement.tr(),
          hours: formatTimeRange('9:00', '17:00'),
        ),
        HelpContactEntity(
          icon: AppIcons.wrench,
          title: LocaleKeys.helpMaintenancePlanner.tr(),
          hours: formatTimeRange('8:00', '16:00'),
        ),
      ];

  List<String> get _questions =>
      [LocaleKeys.helpQ1.tr(), LocaleKeys.helpQ2.tr(), LocaleKeys.helpQ3.tr()];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      backRow: AppBackRow(title: LocaleKeys.helpTitle.tr()),
      body: HelpBody(contacts: _contacts, questions: _questions),
    );
  }
}

class HelpBody extends StatelessWidget {
  const HelpBody({super.key, required this.contacts, required this.questions});

  final List<HelpContactEntity> contacts;
  final List<String> questions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.helpContactUs.tr(),
              style: AppTextStyles.section.tint(context.palette.text)),
          Gap.h12,
          HelpContactsListWidget(contacts: contacts),
          AppSectionHeader(title: LocaleKeys.helpFaq.tr()),
          HelpQuestionsListWidget(questions: questions),
        ],
      ),
    );
  }
}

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

class HelpQuestionsListWidget extends StatelessWidget {
  const HelpQuestionsListWidget(
      {super.key, required this.questions, this.onQuestionPressed});

  final List<String> questions;
  final ValueChanged<int>? onQuestionPressed;

  @override
  Widget build(BuildContext context) {
    return AppSpacedColumn(
      children: [
        for (var i = 0; i < questions.length; i++)
          AppListRowCard(
            icon: AppIcons.circleHelp,
            title: questions[i],
            onTap:
                onQuestionPressed == null ? () {} : () => onQuestionPressed!(i),
          ),
      ],
    );
  }
}
