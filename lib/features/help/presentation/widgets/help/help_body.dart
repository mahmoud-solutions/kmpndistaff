import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/widgets/app_section_header.dart';
import '../../../domain/entities/help_contact_entity.dart';
import 'help_contacts_list_widget.dart';
import 'help_questions_list_widget.dart';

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
