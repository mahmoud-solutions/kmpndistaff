import '../../../../domain/entities/announcement_targets_entity.dart';

sealed class AnnouncementsAudienceState {
  const AnnouncementsAudienceState({
    required this.kind,
    this.zoneId,
    this.buildingId,
    this.unitIds = const [],
    this.query = '',
  });

  final String kind;
  final int? zoneId;
  final int? buildingId;
  final List<int> unitIds;
  final String query;
}

final class AnnouncementsAudienceInitialState
    extends AnnouncementsAudienceState {
  const AnnouncementsAudienceInitialState({
    required super.kind,
    super.zoneId,
    super.buildingId,
    super.unitIds,
  });
}

final class AnnouncementsAudienceLoadingState
    extends AnnouncementsAudienceState {
  const AnnouncementsAudienceLoadingState({
    required super.kind,
    super.zoneId,
    super.buildingId,
    super.unitIds,
  });
}

final class AnnouncementsAudienceSuccessState
    extends AnnouncementsAudienceState {
  const AnnouncementsAudienceSuccessState({
    required this.targets,
    required super.kind,
    super.zoneId,
    super.buildingId,
    super.unitIds,
    super.query,
  });

  final AnnouncementTargetsEntity targets;
}

final class AnnouncementsAudienceFailureState
    extends AnnouncementsAudienceState {
  const AnnouncementsAudienceFailureState({
    required this.message,
    required super.kind,
    super.zoneId,
    super.buildingId,
    super.unitIds,
  });

  final String message;
}
