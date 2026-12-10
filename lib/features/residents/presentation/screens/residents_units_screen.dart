import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_keys.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../domain/entities/residents_unit_entity.dart';
import '../residents_routes.dart';
import '../widgets/residents_units/residents_units_body.dart';

class ResidentsUnitsScreen extends StatelessWidget {
  const ResidentsUnitsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.residentsUnitsOccupied.tr(),
        LocaleKeys.residentsUnitsRented.tr(),
        LocaleKeys.residentsUnitsVacant.tr(),
        LocaleKeys.residentsUnitsSuspended.tr(),
      ];

  List<ResidentsUnitEntity> get _units => [
        ResidentsUnitEntity(
          id: 'villa-27',
          icon: AppIcons.house,
          name: LocaleKeys.residentsSampleVilla27.tr(),
          line: LocaleKeys.residentsSampleVilla27Line.tr(),
        ),
        ResidentsUnitEntity(
          id: 'flat-5b',
          icon: AppIcons.building,
          name: LocaleKeys.residentsSampleFlat5b.tr(),
          line: LocaleKeys.residentsSampleFlat5bLine.tr(),
        ),
        ResidentsUnitEntity(
          id: 'villa-31',
          icon: AppIcons.house,
          name: LocaleKeys.residentsSampleVilla31Unit.tr(),
          line: LocaleKeys.residentsSampleVilla31Line.tr(),
        ),
        ResidentsUnitEntity(
          id: 'flat-9d',
          icon: AppIcons.building,
          name: LocaleKeys.residentsSampleFlat9d.tr(),
          line: LocaleKeys.residentsSampleFlat9dLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: ResidentsUnitsBody(
        filters: _filters,
        units: _units,
        onUnitPressed: (unit) => context.push(ResidentsRoutes.unit(unit.id)),
      ),
    );
  }
}
