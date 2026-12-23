import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/localization/locale_keys.dart';
import '../../../../../../core/theme/app_dimensions.dart';
import '../../../../../../core/theme/app_icons.dart';
import '../../../../../../core/widgets/app_list_row_card.dart';
import '../../../../../../core/widgets/app_section_header.dart';
import '../../../../../../core/widgets/app_status_body.dart';
import '../../../../helpers/announcements_helpers.dart';
import '../../../manger/cubits/announcements_audience_cubit/announcements_audience_cubit.dart';
import '../../../manger/cubits/announcements_audience_cubit/announcements_audience_state.dart';
import 'announcements_audience_buildings_widget.dart';
import 'announcements_audience_kind_chips_widget.dart';
import 'announcements_audience_units_widget.dart';
import 'announcements_audience_zones_widget.dart';

class AnnouncementsAudienceViewBody extends StatelessWidget {
  const AnnouncementsAudienceViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AnnouncementsAudienceCubit>();
    return BlocBuilder<AnnouncementsAudienceCubit, AnnouncementsAudienceState>(
      builder: (context, state) => switch (state) {
        AnnouncementsAudienceInitialState() ||
        AnnouncementsAudienceLoadingState() =>
          const AppStatusBody.loading(),
        AnnouncementsAudienceFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.announcementsAudienceTitle.tr(),
            line: message,
          ),
        AnnouncementsAudienceSuccessState(:final targets) => Padding(
            padding: AppSpace.screenHorizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnnouncementsAudienceKindChipsWidget(
                  selectedKind: state.kind,
                  onKindSelected: cubit.selectKind,
                ),
                Gap.h12,
                AppListRowCard(
                  icon: getAudienceKindIcon(state.kind),
                  title: getAudienceKindTitle(state.kind),
                  subtitle: getAudienceKindLine(state.kind, targets),
                  showsChevron: false,
                ),
                if (state.kind == 'zone') ...[
                  AppSectionHeader(
                      title: LocaleKeys.announcementsPickPickZone.tr()),
                  AnnouncementsAudienceZonesWidget(
                    zones: targets.zones,
                    selectedZoneId: state.zoneId,
                    onZoneSelected: cubit.selectZone,
                  ),
                ],
                if (state.kind == 'building') ...[
                  AppSectionHeader(
                      title: LocaleKeys.announcementsPickPickBuilding.tr()),
                  AnnouncementsAudienceBuildingsWidget(
                    buildings: targets.buildings,
                    selectedBuildingId: state.buildingId,
                    onBuildingSelected: cubit.selectBuilding,
                  ),
                  if (getBuildingOf(targets, state.buildingId)
                      case final building?) ...[
                    AppSectionHeader(
                        title: LocaleKeys.announcementsPickPickUnits.tr()),
                    AnnouncementsAudienceUnitsWidget(
                      units: getVisibleUnits(building.units, state.query),
                      selectedUnitIds: state.unitIds,
                      searchController: cubit.searchController,
                      onAllUnitsPressed: cubit.selectAllUnits,
                      onUnitPressed: cubit.toggleUnit,
                    ),
                  ],
                ],
                Gap.h24,
              ],
            ),
          ),
      },
    );
  }
}
