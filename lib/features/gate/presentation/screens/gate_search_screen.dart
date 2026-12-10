import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/gate_resident_entity.dart';
import '../../domain/entities/gate_search_section_entity.dart';
import '../widgets/gate_search/gate_search_body.dart';

class GateSearchScreen extends StatelessWidget {
  const GateSearchScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.gateSearchFilterResidents.tr(),
        LocaleKeys.gateSearchFilterVisitors.tr(),
        LocaleKeys.gateSearchFilterCars.tr(),
      ];

  List<GateSearchSectionEntity> get _sections => [
        GateSearchSectionEntity(
          title: LocaleKeys.gateSearchResidentsSection.tr(),
          people: [
            GateResidentEntity(
              letter: LocaleKeys.gateSampleOmarLetter.tr(),
              name: LocaleKeys.gateSampleOmarName.tr(),
              line: LocaleKeys.gateSampleOmarUnitLine.tr(),
            ),
          ],
        ),
        GateSearchSectionEntity(
          title: LocaleKeys.gateSearchFamilySection
              .tr(namedArgs: {'name': LocaleKeys.gateSampleOmarName.tr()}),
          people: [
            GateResidentEntity(
              letter: LocaleKeys.gateSampleNourLetter.tr(),
              name: LocaleKeys.gateSampleNourName.tr(),
              line: LocaleKeys.gateSampleNourLine.tr(),
            ),
          ],
        ),
        GateSearchSectionEntity(
          title: LocaleKeys.gateSearchRegisteredSection.tr(),
          people: [
            GateResidentEntity(
              letter: LocaleKeys.gateSampleRaniaLetter.tr(),
              name: LocaleKeys.gateSampleRaniaName.tr(),
              line: LocaleKeys.gateSampleRaniaSearchLine.tr(),
            ),
            GateResidentEntity(
              letter: LocaleKeys.gateSampleAhmedLetter.tr(),
              name: LocaleKeys.gateSampleAhmedName.tr(),
              line: LocaleKeys.gateSampleAhmedSearchLine.tr(),
            ),
          ],
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      backRow: AppBackRow(title: LocaleKeys.gateSearchTitle.tr()),
      body: GateSearchBody(filters: _filters, sections: _sections),
    );
  }
}
