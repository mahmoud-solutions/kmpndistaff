import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/residents_card_entity.dart';
import '../residents_routes.dart';
import '../widgets/residents_cards/residents_cards_body.dart';

class ResidentsCardsScreen extends StatelessWidget {
  const ResidentsCardsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.residentsCardsActive.tr(),
        LocaleKeys.residentsCardsLostReports.tr(),
        LocaleKeys.residentsCardsBlocked.tr(),
      ];

  List<ResidentsCardEntity> get _cards => [
        ResidentsCardEntity(
          id: 'omar-card',
          icon: AppIcons.creditCard,
          residentName: LocaleKeys.residentsSampleOmarName.tr(),
          line: LocaleKeys.residentsSampleAccessCardLine.tr(
              namedArgs: {'unit': LocaleKeys.residentsSampleVilla27Short.tr()}),
        ),
        ResidentsCardEntity(
          id: 'mona-card',
          icon: AppIcons.smartphone,
          residentName: LocaleKeys.residentsSampleMonaName.tr(),
          line: LocaleKeys.residentsSamplePhoneCardLine
              .tr(namedArgs: {'unit': LocaleKeys.residentsSampleFlat8a.tr()}),
        ),
        ResidentsCardEntity(
          id: 'karim-fob',
          icon: AppIcons.keyRound,
          residentName: LocaleKeys.residentsSampleKarimName.tr(),
          line: LocaleKeys.residentsSampleFobLine.tr(
              namedArgs: {'unit': LocaleKeys.residentsSampleFlat5bShort.tr()}),
        ),
        ResidentsCardEntity(
          id: 'sara-card',
          icon: AppIcons.creditCard,
          residentName: LocaleKeys.residentsSampleSaraName.tr(),
          line: LocaleKeys.residentsSampleAccessCardLine
              .tr(namedArgs: {'unit': LocaleKeys.residentsSampleFlat4a.tr()}),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.residentsMoreCards.tr()),
      body: ResidentsCardsBody(
        filters: _filters,
        cards: _cards,
        onCardPressed: (card) =>
            context.push(ResidentsRoutes.blockCard(card.id)),
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
          label: LocaleKeys.residentsCardsIssue.tr(),
          icon: AppIcons.plus,
          onPressed: () => context.push(ResidentsRoutes.issueCard),
        ),
      ),
    );
  }
}
