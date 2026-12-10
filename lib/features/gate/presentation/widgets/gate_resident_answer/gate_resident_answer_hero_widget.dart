import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../core/localization/locale_keys.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_result_hero.dart';
import '../../../domain/entities/gate_resident_answer.dart';

class GateResidentAnswerHeroWidget extends StatelessWidget {
  const GateResidentAnswerHeroWidget({
    super.key,
    required this.answer,
    required this.residentName,
    required this.visitorName,
  });

  final GateResidentAnswer answer;
  final String residentName;
  final String visitorName;

  @override
  Widget build(BuildContext context) {
    final names = {'name': residentName, 'visitor': visitorName};
    return switch (answer) {
      GateResidentAnswer.approved => AppResultHero(
          isAllowed: true,
          title: LocaleKeys.gateAnswerApprovedTitle.tr(namedArgs: names),
          line: LocaleKeys.gateAnswerApprovedLine.tr(namedArgs: names),
        ),
      GateResidentAnswer.refused => AppResultHero(
          isAllowed: false,
          title: LocaleKeys.gateAnswerRefusedTitle.tr(),
          line: LocaleKeys.gateAnswerRefusedLine.tr(namedArgs: names),
        ),
      GateResidentAnswer.noAnswer => AppResultHero(
          isAllowed: false,
          icon: AppIcons.phoneMissed,
          title: LocaleKeys.gateAnswerNoAnswerTitle.tr(),
          line: LocaleKeys.gateAnswerNoAnswerLine.tr(),
        ),
    };
  }
}
