import 'package:flutter/widgets.dart';

import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/widgets/app_card.dart';
import '../../../../../core/widgets/app_info_line_data.dart';
import '../../../../../core/widgets/app_info_list.dart';
import '../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../core/widgets/app_spaced_column.dart';
import '../../../../../core/widgets/app_status_chip.dart';
import '../../../../../core/widgets/app_summary_card.dart';
import '../../../domain/entities/residents_person_entity.dart';

class ResidentsUnitBody extends StatelessWidget {
  const ResidentsUnitBody({
    super.key,
    required this.statusLabel,
    required this.name,
    required this.place,
    this.owner, //
    this.tenant, //
    required this.facts,
    this.onOwnerPressed,
    this.onTenantPressed,
  });

  final String statusLabel;
  final String name;
  final String place;
  final ResidentsPersonEntity? owner; //
  final ResidentsPersonEntity? tenant; //
  final List<AppInfoLineData> facts;
  final VoidCallback? onOwnerPressed;
  final VoidCallback? onTenantPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(
            chip: AppStatusChip(icon: AppIcons.keyRound, label: statusLabel),
            title: name,
            line: place,
          ),
          if (owner != null || tenant != null) ...[ //
            Gap.h12, //
            AppSpacedColumn( //
              children: [ //
                if (owner case final person?) //
                  AppListRowCard( //
                      letter: person.letter, //
                      title: person.name, //
                      subtitle: person.line, //
                      onTap: onOwnerPressed), //
                if (tenant case final person?) //
                  AppListRowCard( //
                      letter: person.letter, //
                      title: person.name, //
                      subtitle: person.line, //
                      onTap: onTenantPressed), //
              ], //
            ), //
          ], //
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}
