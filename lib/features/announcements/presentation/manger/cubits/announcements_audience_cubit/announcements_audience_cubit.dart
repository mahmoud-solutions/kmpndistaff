import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/errors/failure_message.dart';
import '../../../../../auth/presentation/staff_compound.dart';
import '../../../../domain/entities/announcement_audience_entity.dart';
import '../../../../domain/usecases/get_announcement_targets_use_case.dart';
import '../../../../helpers/announcements_helpers.dart';
import 'announcements_audience_state.dart';

class AnnouncementsAudienceCubit extends Cubit<AnnouncementsAudienceState> {
  AnnouncementsAudienceCubit(
    this.getAnnouncementTargetsUseCase, {
    required AnnouncementAudienceEntity initialAudience,
  }) : super(AnnouncementsAudienceInitialState(
          kind: initialAudience.kind,
          zoneId:
              initialAudience.kind == 'zone' ? initialAudience.targetId : null,
          buildingId: initialAudience.kind == 'building'
              ? initialAudience.targetId
              : null,
          unitIds: initialAudience.unitIds,
        )) {
    searchController.addListener(_putQuery);
  }

  final GetAnnouncementTargetsUseCase getAnnouncementTargetsUseCase;

  final TextEditingController searchController = TextEditingController();

  Future<void> getTargets() async {
    emit(AnnouncementsAudienceLoadingState(
      kind: state.kind,
      zoneId: state.zoneId,
      buildingId: state.buildingId,
      unitIds: state.unitIds,
    ));
    final result = await StaffCompound.run(getAnnouncementTargetsUseCase.call);
    result.fold(
      (failure) => emit(AnnouncementsAudienceFailureState(
        message: failure.toLocalizedMessage(),
        kind: state.kind,
        zoneId: state.zoneId,
        buildingId: state.buildingId,
        unitIds: state.unitIds,
      )),
      (targets) => emit(AnnouncementsAudienceSuccessState(
        targets: targets,
        kind: state.kind,
        zoneId: state.zoneId,
        buildingId: state.buildingId,
        unitIds: state.unitIds,
      )),
    );
  }

  void selectKind(String kind) => _emitSuccess(kind: kind);

  void selectZone(int zoneId) => _emitSuccess(kind: 'zone', zoneId: zoneId);

  void selectBuilding(int? buildingId) {
    searchController.clear();
    _emitSuccess(kind: 'building', buildingId: buildingId);
  }

  void toggleUnit(int unitId) => _emitSuccess(
        kind: 'building',
        buildingId: state.buildingId,
        unitIds: getToggledUnitIds(state.unitIds, unitId),
      );

  void selectAllUnits() =>
      _emitSuccess(kind: 'building', buildingId: state.buildingId);

  void _putQuery() => _emitSuccess(
        kind: state.kind,
        zoneId: state.zoneId,
        buildingId: state.buildingId,
        unitIds: state.unitIds,
      );

  void _emitSuccess({
    required String kind,
    int? zoneId,
    int? buildingId,
    List<int> unitIds = const [],
  }) {
    final current = state;
    if (current is! AnnouncementsAudienceSuccessState) return;
    emit(AnnouncementsAudienceSuccessState(
      targets: current.targets,
      kind: kind,
      zoneId: zoneId,
      buildingId: buildingId,
      unitIds: unitIds,
      query: searchController.text,
    ));
  }

  @override
  Future<void> close() {
    searchController.dispose();
    return super.close();
  }
}
