import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/residents_person_entity.dart';
import '../residents_routes.dart';
import '../widgets/residents_list/residents_list_body.dart';

class ResidentsListScreen extends StatelessWidget {
  const ResidentsListScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.residentsListOwners.tr(),
        LocaleKeys.residentsListTenants.tr(),
        LocaleKeys.residentsListCompanies.tr(),
      ];

  List<ResidentsPersonEntity> get _residents => [
        ResidentsPersonEntity(
          id: 'omar-hassan',
          letter: LocaleKeys.residentsSampleOmarLetter.tr(),
          name: LocaleKeys.residentsSampleOmarName.tr(),
          line: LocaleKeys.residentsSampleOmarLine.tr(),
        ),
        ResidentsPersonEntity(
          id: 'mona-saeed',
          letter: LocaleKeys.residentsSampleMonaLetter.tr(),
          name: LocaleKeys.residentsSampleMonaName.tr(),
          line: LocaleKeys.residentsSampleMonaLine.tr(),
        ),
        ResidentsPersonEntity(
          id: 'karim-adel',
          letter: LocaleKeys.residentsSampleKarimLetter.tr(),
          name: LocaleKeys.residentsSampleKarimName.tr(),
          line: LocaleKeys.residentsSampleKarimLine.tr(),
        ),
        ResidentsPersonEntity(
          id: 'sara-fahmy',
          letter: LocaleKeys.residentsSampleSaraLetter.tr(),
          name: LocaleKeys.residentsSampleSaraName.tr(),
          line: LocaleKeys.residentsSampleSaraLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: ResidentsListBody(
          filters: _filters,
          residents: _residents,
          onResidentPressed: (resident) =>
              context.push(ResidentsRoutes.resident(resident.id))),
    );
  }
}
