import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/call_contact.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/helpers/open_map.dart';
import 'package:kmpndi_staff/core/helpers/pick_photo.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/location/location_choice.dart';
import 'package:kmpndi_staff/core/location/picked_location.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/network/storage_files.dart';
import 'package:kmpndi_staff/core/presentation/selection_cubit.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/roles/staff_role.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/widgets/app_action_card.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_backend_action.dart';
import 'package:kmpndi_staff/core/widgets/app_bar_chart.dart';
import 'package:kmpndi_staff/core/widgets/app_bar_chart_bar_data.dart';
import 'package:kmpndi_staff/core/widgets/app_camera_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_data.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_list.dart';
import 'package:kmpndi_staff/core/widgets/app_dark_card.dart';
import 'package:kmpndi_staff/core/widgets/app_dark_notice_row.dart';
import 'package:kmpndi_staff/core/widgets/app_fact_data.dart';
import 'package:kmpndi_staff/core/widgets/app_fact_list.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_icon_circle.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_info_list.dart';
import 'package:kmpndi_staff/core/widgets/app_ink_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_legend_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_letter_avatar.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_note_field.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_photo_thumbs.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_round_icon_button.dart';
import 'package:kmpndi_staff/core/widgets/app_route_map.dart';
import 'package:kmpndi_staff/core/widgets/app_route_map_building_data.dart';
import 'package:kmpndi_staff/core/widgets/app_route_map_marker_data.dart';
import 'package:kmpndi_staff/core/widgets/app_route_map_point_data.dart';
import 'package:kmpndi_staff/core/widgets/app_route_point_marker.dart';
import 'package:kmpndi_staff/core/widgets/app_route_point_state.dart';
import 'package:kmpndi_staff/core/widgets/app_row_time_trailing.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_segmented_control.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_chip_wrap.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_segmented_control.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_toggle_row.dart';
import 'package:kmpndi_staff/core/widgets/app_shortcut_chip_data.dart';
import 'package:kmpndi_staff/core/widgets/app_shortcut_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';
import 'package:kmpndi_staff/features/staff_more/presentation/screens/staff_more_screen.dart';

/// Everything the Security feature needs, created on first use.
void registerSecurityFeature() {
  serviceLocator
    ..registerLazySingleton<SecurityRemoteDataSource>(
      () => SecurityRemoteDataSourceImpl(
        serviceLocator<RpcClient>(),
        serviceLocator<StorageFiles>(),
      ),
    )
    ..registerLazySingleton<SecurityRepository>(
      () => SecurityRepositoryImpl(serviceLocator<SecurityRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetGatesStatus(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetSecuritySummary(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetGuardsNow(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetHandovers(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => MarkHandoverRead(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => CloseIncident(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetSecurityPatrolOverview(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetSecurityPatrolDetail(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => ReportSecurityIncident(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetSecurityIncidents(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetSecurityIncidentDetail(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetSecurityCameras(serviceLocator<SecurityRepository>()))
    ..registerLazySingleton(
        () => GetSecurityReport(serviceLocator<SecurityRepository>()));
}

/// One gate of `gates_status`.
class GateStatusEntity extends Equatable {
  const GateStatusEntity({
    required this.name,
    this.entriesLastHour = 0,
    this.lastBundleAt,
    this.officerName,
    this.officerPhone,
  });

  final String name;
  final int entriesLastHour;

  /// When the gate's scanner last downloaded its offline bundle.
  final DateTime? lastBundleAt;
  final String? officerName;
  final String? officerPhone;

  @override
  List<Object?> get props =>
      [name, entriesLastHour, lastBundleAt, officerName, officerPhone];
}

/// `security_home`: open incidents, today's patrols and the guards whose
/// shift started more than 15 minutes ago without them starting it.
class SecuritySummaryEntity extends Equatable {
  const SecuritySummaryEntity({
    this.openIncidentsCount = 0,
    this.patrolDoneCount = 0,
    this.patrolTotalCount = 0,
    this.lateGuardProfileIds = const [],
    this.recentIncidents = const [],
  });

  final int openIncidentsCount;

  /// Points scanned and all points, summed over today's patrol runs.
  final int patrolDoneCount;
  final int patrolTotalCount;
  final List<int> lateGuardProfileIds;
  final List<SecurityIncidentRowEntity> recentIncidents;

  @override
  List<Object?> get props => [
        openIncidentsCount,
        patrolDoneCount,
        patrolTotalCount,
        lateGuardProfileIds,
        recentIncidents
      ];
}

/// The filters of `guards_now`.
enum SecurityGuardsFilter {
  all('all'),
  onGates('on gates'),
  onPatrol('on patrol'),
  onBreak('on break');

  const SecurityGuardsFilter(this.code);

  final String code;
}

/// A guard on shift now (`guards_now`): ids only, no name yet.
class SecurityGuardNowEntity extends Equatable {
  const SecurityGuardNowEntity({
    required this.profileId,
    required this.roleKey,
    this.isOnBreak = false,
    this.name,
    this.postName,
    this.startsAt,
    this.isLate = false,
    this.phone,
  });

  final int profileId;
  final String roleKey;
  final bool isOnBreak;
  final String? name;
  final String? postName;
  final DateTime? startsAt;
  final bool isLate;
  final String? phone;

  @override
  List<Object?> get props =>
      [profileId, roleKey, isOnBreak, name, postName, startsAt, isLate, phone];
}

/// A handover note (`handovers`), newest first.
class SecurityHandoverRowEntity extends Equatable {
  const SecurityHandoverRowEntity({
    required this.sessionId,
    required this.profileId,
    required this.note,
    this.endedAt,
    this.isUnread = false,
    this.fromName,
    this.toName,
    this.postName,
  });

  final String sessionId;
  final int profileId;
  final String note;
  final DateTime? endedAt;
  final bool isUnread;
  final String? fromName;
  final String? toName;
  final String? postName;

  @override
  List<Object?> get props => [sessionId, isUnread];
}

class SecurityPatrolRunEntity extends Equatable {
  const SecurityPatrolRunEntity({
    required this.runId,
    required this.guardProfileId,
    required this.routeKey,
    this.done = 0,
    this.remaining = 0,
    this.guardName,
    this.startedAt,
    this.endedAt,
  });

  final String runId;
  final int guardProfileId;
  final String routeKey;
  final int done;
  final int remaining;
  final String? guardName;
  final DateTime? startedAt;
  final DateTime? endedAt;

  int get total => done + remaining;
  bool get isCompleted => remaining == 0 && total > 0;

  @override
  List<Object?> get props => [runId, guardProfileId, routeKey, done, remaining];
}

class SecurityPatrolDetailEntity extends Equatable {
  const SecurityPatrolDetailEntity({
    required this.runId,
    this.done = 0,
    this.total = 0,
    this.nextPointName,
    this.nextPointCheck,
  });

  final String runId;
  final int done;
  final int total;
  final String? nextPointName;
  final String? nextPointCheck;

  @override
  List<Object?> get props =>
      [runId, done, total, nextPointName, nextPointCheck];
}

class SecurityReportedIncidentEntity extends Equatable {
  const SecurityReportedIncidentEntity({
    required this.incidentId,
    this.similarOpenIncidentId,
  });

  final int incidentId;
  final int? similarOpenIncidentId;

  @override
  List<Object?> get props => [incidentId, similarOpenIncidentId];
}

class SecurityCameraEntity {
  const SecurityCameraEntity(
      {required this.id,
      required this.name,
      required this.state,
      required this.isLive});

  final String id;
  final String name;
  final String state;
  final bool isLive;
}

class SecurityGateEntity {
  const SecurityGateEntity({
    required this.name,
    required this.officerName,
    required this.scannerState,
    required this.entriesLastHour,
  });

  final String name;
  final String officerName;
  final String scannerState;
  final int entriesLastHour;
}

class SecurityGuardEntity {
  const SecurityGuardEntity({
    required this.id,
    required this.letter,
    required this.name,
    required this.line,
    required this.time,
    this.isLate = false,
  });

  final String id;
  final String letter;
  final String name;
  final String line;
  final String time;
  final bool isLate;
}

class SecurityHandoverEntity {
  const SecurityHandoverEntity({
    required this.letter,
    required this.fromName,
    required this.toName,
    required this.line,
    required this.time,
    this.isUnread = false,
  });

  final String letter;
  final String fromName;
  final String toName;
  final String line;
  final String time;
  final bool isUnread;
}

class SecurityIncidentEntity {
  const SecurityIncidentEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.reporterName,
    required this.reportedAt,
    this.plateLetters,
    this.plateDigits,
  });

  final String id;
  final IconData icon;
  final String title;
  final String reporterName;
  final String reportedAt;
  final String? plateLetters;
  final String? plateDigits;
}

class SecurityIncidentRowEntity extends Equatable {
  const SecurityIncidentRowEntity({
    required this.id,
    required this.typeCode,
    required this.place,
    required this.status,
    this.priority = 'normal',
    this.createdAt,
    this.reporterName,
    this.plate,
    this.photoCount = 0,
  });

  final int id;
  final String typeCode;
  final String place;
  final String status;
  final String priority;
  final DateTime? createdAt;
  final String? reporterName;
  final String? plate;
  final int photoCount;

  bool get isUrgent => priority == 'urgent';

  @override
  List<Object?> get props =>
      [id, typeCode, place, status, priority, createdAt, reporterName, plate];
}

class SecurityIncidentsPageEntity extends Equatable {
  const SecurityIncidentsPageEntity({
    this.openCount = 0,
    this.closedCount = 0,
    this.items = const [],
  });

  final int openCount;
  final int closedCount;
  final List<SecurityIncidentRowEntity> items;

  @override
  List<Object?> get props => [openCount, closedCount, items];
}

class SecurityIncidentDetailEntity extends Equatable {
  const SecurityIncidentDetailEntity({
    required this.id,
    required this.typeCode,
    required this.place,
    required this.status,
    this.description,
    this.createdAt,
    this.reporterName,
    this.reporterPhone,
    this.plate,
    this.gateName,
    this.patrolPointName,
    this.photoPaths = const [],
    this.outcomeCode,
    this.resolutionNotes,
    this.cameraId,
    this.latitude,
    this.longitude,
  });

  final int id;
  final String typeCode;
  final String place;
  final String status;
  final String? description;
  final DateTime? createdAt;
  final String? reporterName;
  final String? reporterPhone;
  final String? plate;
  final String? gateName;
  final String? patrolPointName;
  final List<String> photoPaths;
  final String? outcomeCode;
  final String? resolutionNotes;
  final String? cameraId;
  final double? latitude;
  final double? longitude;

  bool get hasCoordinates => latitude != null && longitude != null;

  bool get isOpen =>
      status == 'open' || status == 'in_progress' || status == 'under_review';

  @override
  List<Object?> get props => [id, status, outcomeCode];
}

class SecurityCameraRowEntity extends Equatable {
  const SecurityCameraRowEntity({
    required this.id,
    required this.name,
    required this.area,
    required this.status,
    this.lastSeenAt,
  });

  final String id;
  final String name;
  final String area;
  final String status;
  final DateTime? lastSeenAt;

  bool get isOnline => status == 'online';

  @override
  List<Object?> get props => [id, name, area, status, lastSeenAt];
}

enum SecurityReportRange {
  today('today'),
  week('week'),
  month('month');

  const SecurityReportRange(this.code);

  final String code;
}

class SecurityReportEntity extends Equatable {
  const SecurityReportEntity({
    this.entriesTotal = 0,
    this.refusalsTotal = 0,
    this.entriesByHour = const [],
    this.incidentsTotal = 0,
    this.incidentsClosed = 0,
    this.patrolsTotal = 0,
    this.patrolsCompleted = 0,
    this.shiftsTotal = 0,
    this.shiftsStarted = 0,
  });

  final int entriesTotal;
  final int refusalsTotal;
  final List<int> entriesByHour;
  final int incidentsTotal;
  final int incidentsClosed;
  final int patrolsTotal;
  final int patrolsCompleted;
  final int shiftsTotal;
  final int shiftsStarted;

  @override
  List<Object?> get props => [
        entriesTotal,
        refusalsTotal,
        entriesByHour,
        incidentsTotal,
        incidentsClosed,
        patrolsTotal,
        patrolsCompleted,
        shiftsTotal,
        shiftsStarted,
      ];
}

class SecurityLateGuardEntity {
  const SecurityLateGuardEntity(
      {required this.name, required this.minutesLate, required this.postName});

  final String name;
  final int minutesLate;
  final String postName;
}

class SecurityPatrolEntity {
  const SecurityPatrolEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.line,
    this.time,
    this.progressLabel,
  });

  final String id;
  final IconData icon;
  final String title;
  final String line;
  final String? time;
  final String? progressLabel;
}

class SecurityPatrolPointEntity {
  const SecurityPatrolPointEntity({
    required this.number,
    required this.place,
    required this.checkFor,
    required this.state,
    required this.mapPosition,
    this.time,
  });

  final int number;
  final String place;
  final String checkFor;
  final AppRoutePointState state;
  final Offset mapPosition;
  final String? time;
}

abstract interface class SecurityRepository {
  /// gates_status: entries in the last hour and the scanner's last download.
  ResultFuture<List<GateStatusEntity>> getGatesStatus(int compoundId);

  /// security_home.
  ResultFuture<SecuritySummaryEntity> getSummary(int compoundId);

  /// guards_now: the guards on shift now.
  ResultFuture<List<SecurityGuardNowEntity>> getGuardsNow(
      {required int compoundId, required SecurityGuardsFilter filter});

  /// handovers: handover notes, newest first.
  ResultFuture<List<SecurityHandoverRowEntity>> getHandovers(int compoundId);

  /// mark_handover_read.
  ResultVoid markHandoverRead(String sessionId);

  /// close_incident with outcome code and note.
  ResultVoid closeIncident(
      {required int incidentId,
      required String outcomeCode,
      required String note});

  /// patrol_overview: today's patrol runs.
  ResultFuture<List<SecurityPatrolRunEntity>> getPatrolOverview(int compoundId);

  /// my_patrol: progress and next point for a patrol run.
  ResultFuture<SecurityPatrolDetailEntity> getPatrolDetail(String runId);

  /// report_incident from the security supervisor.
  ResultFuture<SecurityReportedIncidentEntity> reportIncident(
      {required int compoundId,
      required String typeCode,
      required String place,
      String? description,
      List<Uint8List> photos = const [],
      bool notifyManagement = false,
      double? latitude,
      double? longitude});

  ResultFuture<SecurityIncidentsPageEntity> getIncidents(
      {required int compoundId, required bool isOpen});

  ResultFuture<SecurityIncidentDetailEntity> getIncidentDetail(int incidentId);

  ResultFuture<List<SecurityCameraRowEntity>> getCameras(int compoundId);

  ResultFuture<SecurityReportEntity> getReport(
      {required int compoundId, required SecurityReportRange range});
}

class CloseIncidentParams extends Equatable {
  const CloseIncidentParams({
    required this.incidentId,
    required this.outcomeCode,
    required this.note,
  });

  final int incidentId;
  final String outcomeCode;
  final String note;

  @override
  List<Object?> get props => [incidentId, outcomeCode, note];
}

/// close_incident with outcome code and note.
class CloseIncident extends UseCase<void, CloseIncidentParams> {
  const CloseIncident(this._repository);

  final SecurityRepository _repository;

  @override
  ResultVoid call(CloseIncidentParams params) => _repository.closeIncident(
      incidentId: params.incidentId,
      outcomeCode: params.outcomeCode,
      note: params.note);
}

/// gates_status: entries in the last hour and the scanner's last download.
class GetGatesStatus extends UseCase<List<GateStatusEntity>, int> {
  const GetGatesStatus(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<List<GateStatusEntity>> call(int params) =>
      _repository.getGatesStatus(params);
}

class GetGuardsNowParams extends Equatable {
  const GetGuardsNowParams({
    required this.compoundId,
    required this.filter,
  });

  final int compoundId;
  final SecurityGuardsFilter filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// guards_now: the guards on shift now.
class GetGuardsNow
    extends UseCase<List<SecurityGuardNowEntity>, GetGuardsNowParams> {
  const GetGuardsNow(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<List<SecurityGuardNowEntity>> call(GetGuardsNowParams params) =>
      _repository.getGuardsNow(
          compoundId: params.compoundId, filter: params.filter);
}

/// handovers: handover notes, newest first.
class GetHandovers extends UseCase<List<SecurityHandoverRowEntity>, int> {
  const GetHandovers(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<List<SecurityHandoverRowEntity>> call(int params) =>
      _repository.getHandovers(params);
}

class GetSecurityCameras extends UseCase<List<SecurityCameraRowEntity>, int> {
  const GetSecurityCameras(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<List<SecurityCameraRowEntity>> call(int params) =>
      _repository.getCameras(params);
}

class GetSecurityIncidentDetail
    extends UseCase<SecurityIncidentDetailEntity, int> {
  const GetSecurityIncidentDetail(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecurityIncidentDetailEntity> call(int params) =>
      _repository.getIncidentDetail(params);
}

class GetSecurityIncidentsParams extends Equatable {
  const GetSecurityIncidentsParams(
      {required this.compoundId, required this.isOpen});

  final int compoundId;
  final bool isOpen;

  @override
  List<Object?> get props => [compoundId, isOpen];
}

class GetSecurityIncidents
    extends UseCase<SecurityIncidentsPageEntity, GetSecurityIncidentsParams> {
  const GetSecurityIncidents(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecurityIncidentsPageEntity> call(
          GetSecurityIncidentsParams params) =>
      _repository.getIncidents(
          compoundId: params.compoundId, isOpen: params.isOpen);
}

/// my_patrol: progress and next point for a patrol run.
class GetSecurityPatrolDetail
    extends UseCase<SecurityPatrolDetailEntity, String> {
  const GetSecurityPatrolDetail(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecurityPatrolDetailEntity> call(String params) =>
      _repository.getPatrolDetail(params);
}

/// patrol_overview: today's patrol runs.
class GetSecurityPatrolOverview
    extends UseCase<List<SecurityPatrolRunEntity>, int> {
  const GetSecurityPatrolOverview(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<List<SecurityPatrolRunEntity>> call(int params) =>
      _repository.getPatrolOverview(params);
}

class GetSecurityReportParams extends Equatable {
  const GetSecurityReportParams({required this.compoundId, required this.range});

  final int compoundId;
  final SecurityReportRange range;

  @override
  List<Object?> get props => [compoundId, range];
}

class GetSecurityReport
    extends UseCase<SecurityReportEntity, GetSecurityReportParams> {
  const GetSecurityReport(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecurityReportEntity> call(GetSecurityReportParams params) =>
      _repository.getReport(compoundId: params.compoundId, range: params.range);
}

/// security_home.
class GetSecuritySummary extends UseCase<SecuritySummaryEntity, int> {
  const GetSecuritySummary(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecuritySummaryEntity> call(int params) =>
      _repository.getSummary(params);
}

/// mark_handover_read.
class MarkHandoverRead extends UseCase<void, String> {
  const MarkHandoverRead(this._repository);

  final SecurityRepository _repository;

  @override
  ResultVoid call(String params) => _repository.markHandoverRead(params);
}

class ReportSecurityIncidentParams extends Equatable {
  const ReportSecurityIncidentParams({
    required this.compoundId,
    required this.typeCode,
    required this.place,
    this.description,
    this.photos = const [],
    this.notifyManagement = false,
    this.latitude,
    this.longitude,
  });

  final int compoundId;
  final String typeCode;
  final String place;
  final String? description;
  final List<Uint8List> photos;
  final bool notifyManagement;
  final double? latitude;
  final double? longitude;

  @override
  List<Object?> get props => [
        compoundId,
        typeCode,
        place,
        description,
        photos.length,
        notifyManagement,
        latitude,
        longitude,
      ];
}

/// report_incident from the security supervisor.
class ReportSecurityIncident extends UseCase<SecurityReportedIncidentEntity,
    ReportSecurityIncidentParams> {
  const ReportSecurityIncident(this._repository);

  final SecurityRepository _repository;

  @override
  ResultFuture<SecurityReportedIncidentEntity> call(
          ReportSecurityIncidentParams params) =>
      _repository.reportIncident(
          compoundId: params.compoundId,
          typeCode: params.typeCode,
          place: params.place,
          description: params.description,
          photos: params.photos.take(3).toList(),
          notifyManagement: params.notifyManagement,
          latitude: params.latitude,
          longitude: params.longitude);
}

/// Calls of the Security feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class SecurityRemoteDataSource {
  Future<List<GateStatusEntity>> getGatesStatus(int compoundId);

  Future<SecuritySummaryEntity> getSummary(int compoundId);

  Future<List<SecurityGuardNowEntity>> getGuardsNow(
      {required int compoundId, required SecurityGuardsFilter filter});

  Future<List<SecurityHandoverRowEntity>> getHandovers(int compoundId);

  Future<void> markHandoverRead(String sessionId);

  Future<void> closeIncident(
      {required int incidentId,
      required String outcomeCode,
      required String note});

  Future<List<SecurityPatrolRunEntity>> getPatrolOverview(int compoundId);

  Future<SecurityPatrolDetailEntity> getPatrolDetail(String runId);

  Future<SecurityReportedIncidentEntity> reportIncident(
      {required int compoundId,
      required String typeCode,
      required String place,
      String? description,
      List<Uint8List> photos = const [],
      bool notifyManagement = false,
      double? latitude,
      double? longitude});

  Future<SecurityIncidentsPageEntity> getIncidents(
      {required int compoundId, required bool isOpen});

  Future<SecurityIncidentDetailEntity> getIncidentDetail(int incidentId);

  Future<List<SecurityCameraRowEntity>> getCameras(int compoundId);

  Future<SecurityReportEntity> getReport(
      {required int compoundId, required SecurityReportRange range});
}

/// Section W3-08 of the API guide (the security supervisor).
class SecurityRemoteDataSourceImpl implements SecurityRemoteDataSource {
  SecurityRemoteDataSourceImpl(this._rpc, [this._storage]);

  final RpcClient _rpc;
  final StorageFiles? _storage;

  @override
  Future<List<GateStatusEntity>> getGatesStatus(int compoundId) async {
    // A jsonb array: [{gate_id, name, entries_last_hour,
    // scanner_last_bundle_at}].
    final result = await _rpc.callRpcFunction(
      'gates_status',
      {'p_compound_id': compoundId},
    );
    return [
      if (result is List)
        for (final item in result)
          if (item is Map)
            () {
              final gate = Map<String, dynamic>.from(item);
              final officer = gate.readMapOrNull('officer');
              return GateStatusEntity(
                officerName: officer?.readStringOrNull('name'),
                officerPhone: officer?.readStringOrNull('phone'),
                name: gate.readStringOrNull('name_a') ??
                    gate.readStringOrDefault('name'),
                entriesLastHour: gate.readIntOrNull('entries_last_hour') ?? 0,
                lastBundleAt:
                    gate.readLocalDateTimeOrNull('scanner_last_bundle_at'),
              );
            }(),
    ];
  }

  /// security_home: {open_incidents, night_round_progress: patrol_overview
  /// [{run_id, guard_profile_id, route_key, done, remaining}],
  /// needs_decision: [{profile_id, schedule_id}]}.
  @override
  Future<SecuritySummaryEntity> getSummary(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'security_home',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    var done = 0;
    var total = 0;
    for (final run in json.readListOfMaps('night_round_progress')) {
      final runDone = run.readIntOrNull('done') ?? 0;
      done += runDone;
      total += runDone + (run.readIntOrNull('remaining') ?? 0);
    }
    return SecuritySummaryEntity(
      openIncidentsCount: json.readIntOrNull('open_incidents') ?? 0,
      patrolDoneCount: done,
      patrolTotalCount: total,
      lateGuardProfileIds: [
        for (final late in json.readListOfMaps('needs_decision'))
          if (late.readIntOrNull('profile_id') case final id?) id,
      ],
      recentIncidents: [
        for (final row in json.readListOfMaps('recent_open_incidents'))
          _incidentRowOf(row),
      ],
    );
  }

  /// guards_now: [{profile_id, name, role_key, post_name_a, starts_at,
  /// late, on_break, ...}].
  @override
  Future<List<SecurityGuardNowEntity>> getGuardsNow({
    required int compoundId,
    required SecurityGuardsFilter filter,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('guards_now', {
      'p_compound_id': compoundId,
      'p_filter': filter.code,
    });
    return [
      for (final row in rows)
        SecurityGuardNowEntity(
          profileId: row.readIntOrNull('profile_id') ?? 0,
          roleKey: row.readStringOrDefault('role_key'),
          isOnBreak: row.readBoolOrDefault('on_break'),
          name: row.readStringOrNull('name'),
          postName: row.readStringOrNull('post_name_a'),
          startsAt: row.readLocalDateTimeOrNull('starts_at'),
          isLate: row.readBoolOrDefault('late'),
          phone: row.readStringOrNull('phone'),
        ),
    ];
  }

  /// handovers: [{session_id, profile_id, ended_at, note, unread}].
  @override
  Future<List<SecurityHandoverRowEntity>> getHandovers(int compoundId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'handovers',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        SecurityHandoverRowEntity(
          sessionId: row.readStringOrDefault('session_id'),
          profileId: row.readIntOrNull('profile_id') ?? 0,
          note: row.readStringOrDefault('note'),
          endedAt: row.readLocalDateTimeOrNull('ended_at'),
          isUnread: row.readBoolOrDefault('unread'),
          fromName: row.readStringOrNull('from_name'),
          toName: row.readStringOrNull('to_name'),
          postName: row.readStringOrNull('post_name'),
        ),
    ];
  }

  @override
  Future<void> markHandoverRead(String sessionId) =>
      _rpc.callRpcFunction('mark_handover_read', {'p_session_id': sessionId});

  @override
  Future<void> closeIncident({
    required int incidentId,
    required String outcomeCode,
    required String note,
  }) =>
      _rpc.callRpcFunction('close_incident', {
        'p_incident_id': incidentId,
        'p_outcome_code': outcomeCode,
        'p_note': note.trim(),
      });

  @override
  Future<List<SecurityPatrolRunEntity>> getPatrolOverview(
    int compoundId,
  ) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'patrol_overview',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        SecurityPatrolRunEntity(
          runId: row.readStringOrDefault('run_id'),
          guardProfileId: row.readIntOrNull('guard_profile_id') ?? 0,
          routeKey: row.readStringOrDefault('route_key'),
          done: row.readIntOrNull('done') ?? 0,
          remaining: row.readIntOrNull('remaining') ?? 0,
          guardName: row.readStringOrNull('guard_name'),
          startedAt: row.readLocalDateTimeOrNull('started_at'),
          endedAt: row.readLocalDateTimeOrNull('ended_at'),
        ),
    ];
  }

  @override
  Future<SecurityPatrolDetailEntity> getPatrolDetail(String runId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'my_patrol',
          {'p_run_id': runId},
        ) ??
        const <String, dynamic>{};
    final next = json.readMapOrNull('next_point');
    return SecurityPatrolDetailEntity(
      runId: runId,
      done: json.readIntOrNull('done') ?? 0,
      total: json.readIntOrNull('total') ?? 0,
      nextPointName: next?.readStringOrNull('name'),
      nextPointCheck: next?.readStringOrNull('what_to_check'),
    );
  }

  @override
  Future<SecurityReportedIncidentEntity> reportIncident({
    required int compoundId,
    required String typeCode,
    required String place,
    String? description,
    List<Uint8List> photos = const [],
    bool notifyManagement = false,
    double? latitude,
    double? longitude,
  }) async {
    final storage = _storage;
    if (photos.isNotEmpty && storage == null) {
      throw StateError('reportIncident: no storage to upload photos');
    }
    final photoPaths = <String>[
      for (final bytes in photos)
        await storage!.upload(
          bucket: StorageFiles.gateCaptures,
          path: '$compoundId/incidents/${const Uuid().v4()}.jpg',
          bytes: bytes,
          contentType: 'image/jpeg',
        ),
    ];
    final json = await _rpc.callRpcFunctionReturningObject('report_incident', {
          'p_client_id': const Uuid().v7(),
          'p_compound_id': compoundId,
          'p_type_code': typeCode,
          'p_place': place.trim(),
          'p_description': (description?.trim().isEmpty ?? true)
              ? null
              : description!.trim(),
          if (photoPaths.isNotEmpty) 'p_photo_paths': photoPaths,
          'p_notify_management': notifyManagement,
          if (latitude != null && longitude != null) ...{
            'p_latitude': latitude,
            'p_longitude': longitude,
          },
        }) ??
        const <String, dynamic>{};
    return SecurityReportedIncidentEntity(
      incidentId: json.readIntOrNull('incident_id') ?? 0,
      similarOpenIncidentId: json.readIntOrNull('similar_open_incident_id'),
    );
  }

  static SecurityIncidentRowEntity _incidentRowOf(Map<String, dynamic> row) =>
      SecurityIncidentRowEntity(
        id: row.readIntOrNull('id') ?? 0,
        typeCode: row.readStringOrDefault('type_code', 'other_problem'),
        place: row.readStringOrDefault('place'),
        status: row.readStringOrDefault('status', 'open'),
        priority: row.readStringOrDefault('priority', 'normal'),
        createdAt: row.readLocalDateTimeOrNull('created_at'),
        reporterName: row.readStringOrNull('reporter_name'),
        plate: row.readStringOrNull('plate'),
        photoCount: row.readIntOrNull('photo_count') ?? 0,
      );

  @override
  Future<SecurityIncidentsPageEntity> getIncidents({
    required int compoundId,
    required bool isOpen,
  }) async {
    final json = await _rpc.callRpcFunctionReturningObject('incidents_list', {
          'p_compound_id': compoundId,
          'p_status': isOpen ? 'open' : 'closed',
        }) ??
        const <String, dynamic>{};
    return SecurityIncidentsPageEntity(
      openCount: json.readIntOrNull('open_count') ?? 0,
      closedCount: json.readIntOrNull('closed_count') ?? 0,
      items: [
        for (final row in json.readListOfMaps('items')) _incidentRowOf(row),
      ],
    );
  }

  @override
  Future<SecurityIncidentDetailEntity> getIncidentDetail(int incidentId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'incident_detail',
          {'p_incident_id': incidentId},
        ) ??
        const <String, dynamic>{};
    return SecurityIncidentDetailEntity(
      id: json.readIntOrNull('id') ?? incidentId,
      typeCode: json.readStringOrDefault('type_code', 'other_problem'),
      place: json.readStringOrDefault('place'),
      status: json.readStringOrDefault('status', 'open'),
      description: json.readStringOrNull('description'),
      createdAt: json.readLocalDateTimeOrNull('created_at'),
      reporterName: json.readStringOrNull('reporter_name'),
      reporterPhone: json.readStringOrNull('reporter_phone'),
      plate: json.readStringOrNull('plate'),
      gateName: json.readStringOrNull('gate_name'),
      patrolPointName: json.readStringOrNull('patrol_point_name'),
      photoPaths: json.readListOfStrings('photo_paths'),
      outcomeCode: json.readStringOrNull('outcome_code'),
      resolutionNotes: json.readStringOrNull('resolution_notes'),
      cameraId: json.readStringOrNull('camera_id'),
      latitude: json.readDoubleOrNull('latitude'),
      longitude: json.readDoubleOrNull('longitude'),
    );
  }

  @override
  Future<List<SecurityCameraRowEntity>> getCameras(int compoundId) async {
    final result = await _rpc.callRpcFunction(
      'cameras_list',
      {'p_compound_id': compoundId},
    );
    return [
      if (result is List)
        for (final item in result)
          if (item is Map)
            () {
              final camera = Map<String, dynamic>.from(item);
              return SecurityCameraRowEntity(
                id: camera.readStringOrDefault('camera_id'),
                name: camera.readStringOrNull('name_a') ??
                    camera.readStringOrDefault('name_e'),
                area: camera.readStringOrDefault('area', 'other'),
                status: camera.readStringOrDefault('status', 'offline'),
                lastSeenAt: camera.readLocalDateTimeOrNull('last_seen_at'),
              );
            }(),
    ];
  }

  @override
  Future<SecurityReportEntity> getReport({
    required int compoundId,
    required SecurityReportRange range,
  }) async {
    final json = await _rpc.callRpcFunctionReturningObject('security_report', {
          'p_compound_id': compoundId,
          'p_range': range.code,
        }) ??
        const <String, dynamic>{};
    final byHour = List<int>.filled(24, 0);
    for (final row in json.readListOfMaps('entries_by_hour')) {
      final hour = row.readIntOrNull('hour');
      if (hour != null && hour >= 0 && hour < 24) {
        byHour[hour] = row.readIntOrNull('count') ?? 0;
      }
    }
    return SecurityReportEntity(
      entriesTotal: json.readIntOrNull('entries_total') ?? 0,
      refusalsTotal: json.readIntOrNull('refusals_total') ?? 0,
      entriesByHour: byHour,
      incidentsTotal: json.readIntOrNull('incidents_total') ?? 0,
      incidentsClosed: json.readIntOrNull('incidents_closed') ?? 0,
      patrolsTotal: json.readIntOrNull('patrols_total') ?? 0,
      patrolsCompleted: json.readIntOrNull('patrols_completed') ?? 0,
      shiftsTotal: json.readIntOrNull('shifts_total') ?? 0,
      shiftsStarted: json.readIntOrNull('shifts_started') ?? 0,
    );
  }
}

class SecurityRepositoryImpl implements SecurityRepository {
  SecurityRepositoryImpl(this._remote);

  final SecurityRemoteDataSource _remote;

  @override
  ResultFuture<List<GateStatusEntity>> getGatesStatus(int compoundId) =>
      runAndCatchFailure(() => _remote.getGatesStatus(compoundId));

  @override
  ResultFuture<SecuritySummaryEntity> getSummary(int compoundId) =>
      runAndCatchFailure(() => _remote.getSummary(compoundId));

  @override
  ResultFuture<List<SecurityGuardNowEntity>> getGuardsNow(
          {required int compoundId, required SecurityGuardsFilter filter}) =>
      runAndCatchFailure(
          () => _remote.getGuardsNow(compoundId: compoundId, filter: filter));

  @override
  ResultFuture<List<SecurityHandoverRowEntity>> getHandovers(int compoundId) =>
      runAndCatchFailure(() => _remote.getHandovers(compoundId));

  @override
  ResultVoid markHandoverRead(String sessionId) =>
      runAndCatchFailure(() => _remote.markHandoverRead(sessionId));

  @override
  ResultVoid closeIncident(
          {required int incidentId,
          required String outcomeCode,
          required String note}) =>
      runAndCatchFailure(() => _remote.closeIncident(
          incidentId: incidentId, outcomeCode: outcomeCode, note: note));

  @override
  ResultFuture<List<SecurityPatrolRunEntity>> getPatrolOverview(
          int compoundId) =>
      runAndCatchFailure(() => _remote.getPatrolOverview(compoundId));

  @override
  ResultFuture<SecurityPatrolDetailEntity> getPatrolDetail(String runId) =>
      runAndCatchFailure(() => _remote.getPatrolDetail(runId));

  @override
  ResultFuture<SecurityReportedIncidentEntity> reportIncident(
          {required int compoundId,
          required String typeCode,
          required String place,
          String? description,
          List<Uint8List> photos = const [],
          bool notifyManagement = false,
          double? latitude,
          double? longitude}) =>
      runAndCatchFailure(() => _remote.reportIncident(
          compoundId: compoundId,
          typeCode: typeCode,
          place: place,
          description: description,
          photos: photos,
          notifyManagement: notifyManagement,
          latitude: latitude,
          longitude: longitude));

  @override
  ResultFuture<SecurityIncidentsPageEntity> getIncidents(
          {required int compoundId, required bool isOpen}) =>
      runAndCatchFailure(
          () => _remote.getIncidents(compoundId: compoundId, isOpen: isOpen));

  @override
  ResultFuture<SecurityIncidentDetailEntity> getIncidentDetail(
          int incidentId) =>
      runAndCatchFailure(() => _remote.getIncidentDetail(incidentId));

  @override
  ResultFuture<List<SecurityCameraRowEntity>> getCameras(int compoundId) =>
      runAndCatchFailure(() => _remote.getCameras(compoundId));

  @override
  ResultFuture<SecurityReportEntity> getReport(
          {required int compoundId, required SecurityReportRange range}) =>
      runAndCatchFailure(
          () => _remote.getReport(compoundId: compoundId, range: range));
}

Future<void> callSecurityContact(BuildContext context, String? phone) =>
    callContact(context, phone);

abstract final class SecurityIncidentTexts {
  static const List<String> newIncidentTypes = [
    'security',
    'safety',
    'damage',
    'fire_risk',
    'other_problem',
  ];

  static const List<String> closeOutcomes = ['solved', 'not_solved'];

  static String typeTitle(String code) => switch (code) {
        'security' => LocaleKeys.securityTypesSecurity,
        'safety' => LocaleKeys.securityTypesSafety,
        'damage' => LocaleKeys.securityTypesDamage,
        'fire_risk' => LocaleKeys.securityTypesFireRisk,
        'parking' => LocaleKeys.securityTypesParking,
        'suspicious_person' => LocaleKeys.securityTypesSuspiciousPerson,
        'noise' => LocaleKeys.securityTypesNoise,
        'vehicle_report' => LocaleKeys.securityTypesVehicleReport,
        'emergency_access' => LocaleKeys.securityTypesEmergencyAccess,
        _ => LocaleKeys.securityTypesOtherProblem,
      }
          .tr();

  static IconData typeIcon(String code) => switch (code) {
        'security' => AppIcons.shieldAlert,
        'safety' => AppIcons.heartPulse,
        'damage' => AppIcons.hammer,
        'fire_risk' => AppIcons.flame,
        'parking' || 'vehicle_report' => AppIcons.car,
        'suspicious_person' => AppIcons.userSearch,
        'noise' => AppIcons.volume2,
        'emergency_access' => AppIcons.siren,
        _ => AppIcons.circleHelp,
      };

  static String outcomeTitle(String? code) => switch (code) {
        'solved' || 'resolved_on_site' => LocaleKeys.securityIncidentOutcomeSolved,
        'not_solved' => LocaleKeys.securityIncidentOutcomeNotSolved,
        'towed' => LocaleKeys.securityIncidentOutcomeTowed,
        'owner_contacted' => LocaleKeys.securityIncidentOutcomeOwner,
        'false_report' => LocaleKeys.securityIncidentOutcomeFalse,
        _ => LocaleKeys.securityIncidentClosedDone,
      }
          .tr();

  static (String?, String?) plateParts(String? plate) {
    final text = plate?.trim() ?? '';
    if (text.isEmpty) return (null, null);
    final digits = text.replaceAll(RegExp(r'[^0-9٠-٩]'), '');
    final letters = text.replaceAll(RegExp(r'[0-9٠-٩]'), '').trim();
    return (letters.isEmpty ? text : letters, digits);
  }

  static String photosLabel(int count) => count == 0
      ? LocaleKeys.securityIncidentNoPhotos.tr()
      : LocaleKeys.securityIncidentPhotosCount.tr(namedArgs: {'count': '$count'});

  static SecurityIncidentEntity entityOf(SecurityIncidentRowEntity row) {
    final (letters, digits) = plateParts(row.plate);
    return SecurityIncidentEntity(
      id: '${row.id}',
      icon: typeIcon(row.typeCode),
      title: typeTitle(row.typeCode),
      reporterName:
          row.reporterName ?? LocaleKeys.securityIncidentUnknownReporter.tr(),
      reportedAt: row.createdAt == null ? '' : clockOf(row.createdAt!),
      plateLetters: letters,
      plateDigits: digits,
    );
  }
}

class SecurityCloseIncidentCubit extends Cubit<int> {
  SecurityCloseIncidentCubit() : super(0);

  final TextEditingController noteController = TextEditingController();

  void selectOutcome(int index) => emit(index);

  @override
  Future<void> close() {
    noteController.dispose();
    return super.close();
  }
}

class SecurityNewIncidentState extends Equatable {
  const SecurityNewIncidentState({
    this.typeIndex = 0,
    this.photos = const [],
    this.notifyManagement = false,
  });

  final int typeIndex;
  final List<Uint8List> photos;
  final bool notifyManagement;

  SecurityNewIncidentState copyWith({
    int? typeIndex,
    List<Uint8List>? photos,
    bool? notifyManagement,
  }) =>
      SecurityNewIncidentState(
        typeIndex: typeIndex ?? this.typeIndex,
        photos: photos ?? this.photos,
        notifyManagement: notifyManagement ?? this.notifyManagement,
      );

  @override
  List<Object?> get props => [typeIndex, photos.length, notifyManagement];
}

class SecurityNewIncidentCubit extends Cubit<SecurityNewIncidentState> {
  SecurityNewIncidentCubit() : super(const SecurityNewIncidentState());

  static const int maxPhotos = 3;

  final TextEditingController placeController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();
  PickedLocation? location;

  void setLocation(PickedLocation picked) {
    location = picked;
    placeController.text = picked.label;
  }

  void selectType(int index) => emit(state.copyWith(typeIndex: index));

  void setNotifyManagement(bool value) =>
      emit(state.copyWith(notifyManagement: value));

  bool get canAddPhoto => state.photos.length < maxPhotos;

  void addPhoto(Uint8List bytes) {
    if (!canAddPhoto) return;
    emit(state.copyWith(photos: [...state.photos, bytes]));
  }

  void removePhoto(int index) {
    if (index < 0 || index >= state.photos.length) return;
    emit(state.copyWith(photos: [...state.photos]..removeAt(index)));
  }

  @override
  Future<void> close() {
    placeController.dispose();
    detailsController.dispose();
    return super.close();
  }
}

class SecurityCameraLiveScreen extends StatelessWidget {
  const SecurityCameraLiveScreen({super.key, required this.cameraId});

  final String cameraId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      backRow:
          AppBackRow(title: LocaleKeys.securitySampleMainGateEntrance.tr()),
      body: const SecurityCameraLiveBody(keptDays: 30),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.securityCamerasSaveSnapshot.tr(),
          icon: AppIcons.camera,
          onPressed: () {},
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.securityCamerasRequestRecording.tr(),
          icon: AppIcons.film,
          onPressed: () => context.push(SecurityRoutes.recordingRequest),
        ),
      ),
    );
  }
}

class SecurityCamerasScreen extends StatelessWidget {
  const SecurityCamerasScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.securityCamerasFilterGates.tr(),
        LocaleKeys.securityCamerasFilterClub.tr(),
        LocaleKeys.securityCamerasFilterGarages.tr(),
      ];

  List<SecurityCameraEntity> get _cameras => [
        SecurityCameraEntity(
          id: 'main-gate',
          name: LocaleKeys.securitySampleMainGateEntrance.tr(),
          state: LocaleKeys.securityCamerasWorking.tr(),
          isLive: true,
        ),
        SecurityCameraEntity(
          id: 'gate-2',
          name: LocaleKeys.securitySampleGate2Parking.tr(),
          state: LocaleKeys.securityCamerasStoppedSince
              .tr(namedArgs: {'time': formatClock('03:10')}),
          isLive: false,
        ),
        SecurityCameraEntity(
          id: 'service-gate',
          name: LocaleKeys.securitySampleMapServiceGate.tr(),
          state: LocaleKeys.securityCamerasWorking.tr(),
          isLive: true,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityCamerasTitle.tr()),
      body: SecurityCamerasBody(
        filters: _filters,
        stoppedCameraName: LocaleKeys.securitySampleMapGate2.tr(),
        stoppedSince: '03:10',
        cameras: _cameras,
        onOpenPressed: (camera) =>
            context.push(SecurityRoutes.cameraLive(camera.id)),
      ),
    );
  }
}

class SecurityGatesScreen extends StatelessWidget {
  const SecurityGatesScreen({super.key});

  List<SecurityGateEntity> get _gates => [
        SecurityGateEntity(
          name: LocaleKeys.securitySampleMapMainGate.tr(),
          officerName: LocaleKeys.securitySampleMahmoudName.tr(),
          scannerState: LocaleKeys.securityGatesScannerOk.tr(),
          entriesLastHour: 34,
        ),
        SecurityGateEntity(
          name: LocaleKeys.securitySampleMapGate2.tr(),
          officerName: LocaleKeys.securitySampleSayedName.tr(),
          scannerState: LocaleKeys.securitySampleScannerCutAtNight.tr(),
          entriesLastHour: 12,
        ),
        SecurityGateEntity(
          name: LocaleKeys.securitySampleMapServiceGate.tr(),
          officerName: LocaleKeys.securitySampleEmadName.tr(),
          scannerState: LocaleKeys.securityGatesScannerOk.tr(),
          entriesLastHour: 6,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityGatesTitle.tr()),
      body: SecurityGatesBody(gates: _gates),
    );
  }
}

class SecurityGuardScreen extends StatelessWidget {
  const SecurityGuardScreen({super.key, required this.guardId});

  final String guardId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityGuardTitle.tr()),
      body: SecurityGuardBody(
        letter: LocaleKeys.securitySampleSherifLetter.tr(),
        name: LocaleKeys.securitySampleSherifName.tr(),
        line: LocaleKeys.securitySamplePatrolGuardLine.tr(),
        shiftStart: '22:00',
        shiftEnd: '06:00',
        doneCount: 4,
        totalCount: 9,
        lastPoint: LocaleKeys.securitySampleP4.tr(),
        nextPoint: LocaleKeys.securitySampleP5.tr(),
      ),
      pinned: SecurityGuardActionsWidget(
        firstName: LocaleKeys.securitySampleSherifShort.tr(),
        onShowOnMapPressed: () =>
            context.push(SecurityRoutes.guardPatrol('night')),
        onCallPressed: () {},
      ),
    );
  }
}

class SecurityGuardsScreen extends StatelessWidget {
  const SecurityGuardsScreen({super.key, this.initialMapView = false});

  final bool initialMapView;

  List<String> get _filters => [
        LocaleKeys.securityGuardsFilterAll
            .tr(namedArgs: {'count': ltrIsolate('7')}),
        LocaleKeys.securityGuardsFilterGates
            .tr(namedArgs: {'count': ltrIsolate('3')}),
        LocaleKeys.securityGuardsFilterPatrol
            .tr(namedArgs: {'count': ltrIsolate('1')}),
        LocaleKeys.securityGuardsFilterBreak
            .tr(namedArgs: {'count': ltrIsolate('1')}),
      ];

  List<SecurityGuardEntity> get _guards => [
        SecurityGuardEntity(
          id: 'mahmoud',
          letter: LocaleKeys.securitySampleMahmoudLetter.tr(),
          name: LocaleKeys.securitySampleMahmoudName.tr(),
          line: LocaleKeys.securitySampleGuard1Line.tr(),
          time: LocaleKeys.securitySampleNow.tr(),
        ),
        SecurityGuardEntity(
          id: 'sayed',
          letter: LocaleKeys.securitySampleSayedLetter.tr(),
          name: LocaleKeys.securitySampleSayedName.tr(),
          line: LocaleKeys.securitySampleGuard2Line.tr(),
          time: LocaleKeys.securitySampleMinutes4.tr(),
        ),
        SecurityGuardEntity(
          id: 'emad',
          letter: LocaleKeys.securitySampleEmadLetter.tr(),
          name: LocaleKeys.securitySampleEmadName.tr(),
          line: LocaleKeys.securitySampleGuard3Line.tr(),
          time: LocaleKeys.securitySampleMinutes22.tr(),
        ),
        SecurityGuardEntity(
          id: 'sherif',
          letter: LocaleKeys.securitySampleSherifLetter.tr(),
          name: LocaleKeys.securitySampleSherifName.tr(),
          line: LocaleKeys.securitySampleGuard4Line.tr(),
          time: LocaleKeys.securitySampleMinutes8.tr(),
        ),
        SecurityGuardEntity(
          id: 'waleed',
          letter: LocaleKeys.securitySampleWaleedLetter.tr(),
          name: LocaleKeys.securitySampleWaleedName.tr(),
          line: LocaleKeys.securitySampleGuard5Line.tr(),
          time: LocaleKeys.securitySampleMinutes15.tr(),
        ),
        SecurityGuardEntity(
          id: 'ayman',
          letter: LocaleKeys.securitySampleAymanLetter.tr(),
          name: LocaleKeys.securitySampleAymanName.tr(),
          line: LocaleKeys.securitySampleGuard6Line.tr(),
          time: LocaleKeys.securitySampleNoTime.tr(),
          isLate: true,
        ),
        SecurityGuardEntity(
          id: 'hossam',
          letter: LocaleKeys.securitySampleHossamLetter.tr(),
          name: LocaleKeys.securitySampleHossamName.tr(),
          line: LocaleKeys.securitySampleGuard7Line.tr(),
          time: formatClock('06:00'),
        ),
      ];

  List<AppRouteMapBuildingData> get _buildings => [
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapMainGate.tr(),
            area: const Rect.fromLTWH(0.6, 0.84, 0.36, 0.1)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapGate2.tr(),
            area: const Rect.fromLTWH(0.66, 0.06, 0.3, 0.1)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapServiceGate.tr(),
            area: const Rect.fromLTWH(0.04, 0.84, 0.32, 0.1)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapClub.tr(),
            area: const Rect.fromLTWH(0.6, 0.38, 0.34, 0.2)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapBuilding5.tr(),
            area: const Rect.fromLTWH(0.3, 0.42, 0.24, 0.16)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapZoneB.tr(),
            area: const Rect.fromLTWH(0.04, 0.08, 0.3, 0.22)),
      ];

  List<AppRouteMapMarkerData> get _markers => [
        AppRouteMapMarkerData(
            letter: LocaleKeys.securitySampleMahmoudLetter.tr(),
            label: LocaleKeys.securitySampleMahmoudShort.tr(),
            position: const Offset(0.78, 0.7)),
        AppRouteMapMarkerData(
            letter: LocaleKeys.securitySampleSayedLetter.tr(),
            label: LocaleKeys.securitySampleSayedShort.tr(),
            position: const Offset(0.81, 0.2)),
        AppRouteMapMarkerData(
            letter: LocaleKeys.securitySampleEmadLetter.tr(),
            label: LocaleKeys.securitySampleEmadShort.tr(),
            position: const Offset(0.2, 0.7)),
        AppRouteMapMarkerData(
            letter: LocaleKeys.securitySampleSherifLetter.tr(),
            label: LocaleKeys.securitySampleSherifShort.tr(),
            position: const Offset(0.42, 0.62)),
        AppRouteMapMarkerData(
            letter: LocaleKeys.securitySampleWaleedLetter.tr(),
            label: LocaleKeys.securitySampleWaleedShort.tr(),
            position: const Offset(0.77, 0.48)),
      ];

  @override
  Widget build(BuildContext context) {
    final buildings = _buildings;
    final markers = _markers;
    return SecurityListMapScopeWidget(
      initialMapView: initialMapView,
      builder: (context, isMapView, onViewChanged) => AppScaffold(
        hasTabBar: true,
        body: SecurityGuardsBody(
          guardsCount: 7,
          isMapView: isMapView,
          onViewChanged: onViewChanged,
          filters: _filters,
          guards: _guards,
          buildings: buildings,
          markers: markers,
          missingGuardName: LocaleKeys.securitySampleAymanName.tr(),
          onGuardPressed: (guard) =>
              context.push(SecurityRoutes.guard(guard.id)),
        ),
      ),
    );
  }
}

class SecurityHandoversScreen extends StatelessWidget {
  const SecurityHandoversScreen({super.key});

  String _readLine(String place) =>
      LocaleKeys.securityHandoversReadLine.tr(namedArgs: {'place': place});

  List<SecurityHandoverEntity> get _handovers => [
        SecurityHandoverEntity(
          letter: LocaleKeys.securitySampleEmadLetter.tr(),
          fromName: LocaleKeys.securitySampleWaleedName.tr(),
          toName: LocaleKeys.securitySampleEmadName.tr(),
          line: LocaleKeys.securitySampleMapServiceGate.tr(),
          time: formatClock('06:15'),
          isUnread: true,
        ),
        SecurityHandoverEntity(
          letter: LocaleKeys.securitySampleSayedLetter.tr(),
          fromName: LocaleKeys.securitySampleHossamName.tr(),
          toName: LocaleKeys.securitySampleSayedName.tr(),
          line: _readLine(LocaleKeys.securitySampleMapGate2.tr()),
          time: formatClock('06:10'),
        ),
        SecurityHandoverEntity(
          letter: LocaleKeys.securitySampleMahmoudLetter.tr(),
          fromName: LocaleKeys.securitySampleHossamName.tr(),
          toName: LocaleKeys.securitySampleMahmoudName.tr(),
          line: _readLine(LocaleKeys.securitySampleMapMainGate.tr()),
          time: formatClock('06:04'),
        ),
        SecurityHandoverEntity(
          letter: LocaleKeys.securitySampleHossamLetter.tr(),
          fromName: LocaleKeys.securitySampleEmadName.tr(),
          toName: LocaleKeys.securitySampleHossamName.tr(),
          line: _readLine(LocaleKeys.securitySampleNightShift.tr()),
          time: LocaleKeys.securityHandoversYesterday.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityHandoversTitle.tr()),
      body: SecurityHandoversBody(todayCount: 3, handovers: _handovers),
    );
  }
}

class SecurityHomeScreen extends StatelessWidget {
  const SecurityHomeScreen({super.key});

  List<SecurityIncidentEntity> get _incidents => [
        SecurityIncidentEntity(
          id: 'abandoned-car',
          icon: AppIcons.car,
          title: LocaleKeys.securitySampleAbandonedCar.tr(),
          reporterName: LocaleKeys.securitySampleHossamName.tr(),
          reportedAt: '02:40',
          plateLetters: LocaleKeys.securitySamplePlateLetters.tr(),
          plateDigits: '9087',
        ),
        SecurityIncidentEntity(
          id: 'blocked-exit',
          icon: AppIcons.doorClosed,
          title: LocaleKeys.securitySampleBlockedExit.tr(),
          reporterName: LocaleKeys.securitySampleSherifName.tr(),
          reportedAt: '09:15',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: SecurityHomeBody(
        staffName: StaffCompound.nameOr(
          LocaleKeys.rolesSecurityStaff.tr(),
          languageCode: context.locale.languageCode,
        ),
        roleName: LocaleKeys.rolesSecurityTitle.tr(),
        postName: LocaleKeys.rolesSecurityPost.tr(),
        openIncidentsCount: 2,
        patrolDoneCount: 4,
        patrolTotalCount: 9,
        incidents: _incidents,
        lateGuard: SecurityLateGuardEntity(
          name: LocaleKeys.securitySampleAymanName.tr(),
          minutesLate: 25,
          postName: LocaleKeys.securitySampleServiceGate.tr(),
        ),
        onOpenIncidentsPressed: () => context.go(SecurityRoutes.incidents),
        onPatrolPressed: () => context.go(SecurityRoutes.patrols),
        onViewAllPressed: () => context.go(SecurityRoutes.incidents),
        onIncidentPressed: (incident) =>
            context.push(SecurityRoutes.homeIncident(incident.id)),
        onShortcutPressed: (index) => context.push(switch (index) {
          0 => SecurityRoutes.cameras,
          1 => SecurityRoutes.gates,
          2 => SecurityRoutes.handovers,
          _ => SecurityRoutes.report,
        }),
      ),
    );
  }
}

class SecurityIncidentScreen extends StatelessWidget {
  const SecurityIncidentScreen(
      {super.key, required this.incidentId, this.autoOpenCloseSheet = false});

  final String incidentId;
  final bool autoOpenCloseSheet;

  SecurityIncidentEntity get _incident => SecurityIncidentEntity(
        id: incidentId,
        icon: AppIcons.car,
        title: LocaleKeys.securitySampleAbandonedCar.tr(),
        reporterName: LocaleKeys.securitySampleHossamName.tr(),
        reportedAt: '02:40',
        plateLetters: LocaleKeys.securitySamplePlateLetters.tr(),
        plateDigits: '9087',
      );

  void _openCloseSheet(BuildContext context) {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => SecurityIncidentCloseSheetWidget(
        onClosePressed: () {
          Navigator.pop(sheetContext);
          context.pop();
        },
        onCancelPressed: () => Navigator.pop(sheetContext),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final incident = _incident;
    if (autoOpenCloseSheet) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) _openCloseSheet(context);
      });
    }
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityIncidentTitle.tr()),
      body: SecurityIncidentBody(
        incident: incident,
        place: LocaleKeys.securitySamplePlace.tr(),
        photosLabel: LocaleKeys.securitySampleTwoPhotos.tr(),
      ),
      pinned: SecurityIncidentActionsWidget(
        reporterName: incident.reporterName,
        reporterFirstName: LocaleKeys.securitySampleHossamFirst.tr(),
        onCallPressed: () {},
        onCameraPressed: () {},
        onClosePressed: () => _openCloseSheet(context),
      ),
    );
  }
}

class SecurityIncidentsScreen extends StatelessWidget {
  const SecurityIncidentsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.securityIncidentsOpen
            .tr(namedArgs: {'count': ltrIsolate('2')}),
        LocaleKeys.securityIncidentsClosed
            .tr(namedArgs: {'count': ltrIsolate('1')}),
      ];

  List<SecurityIncidentEntity> get _incidents => [
        SecurityIncidentEntity(
          id: 'abandoned-car',
          icon: AppIcons.car,
          title: LocaleKeys.securitySampleAbandonedCar.tr(),
          reporterName: LocaleKeys.securitySampleHossamName.tr(),
          reportedAt: '02:40',
        ),
        SecurityIncidentEntity(
          id: 'blocked-exit',
          icon: AppIcons.doorClosed,
          title: LocaleKeys.securitySampleBlockedExit.tr(),
          reporterName: LocaleKeys.securitySampleSherifName.tr(),
          reportedAt: '09:15',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: SecurityIncidentsBody(
        filters: _filters,
        incidents: _incidents,
        onNewIncidentPressed: () => context.push(SecurityRoutes.newIncident),
        onIncidentPressed: (incident) =>
            context.push(SecurityRoutes.incident(incident.id)),
      ),
    );
  }
}

class SecurityNewIncidentScreen extends StatelessWidget {
  const SecurityNewIncidentScreen({super.key});

  List<String> get _types => [
        LocaleKeys.securityNewIncidentTypeSecurity.tr(),
        LocaleKeys.securityNewIncidentTypeSafety.tr(),
        LocaleKeys.securityNewIncidentTypeDamage.tr(),
        LocaleKeys.securityNewIncidentTypeFire.tr(),
      ];

  List<String> get _presets => [
        LocaleKeys.securityNewIncidentWhatCar.tr(),
        LocaleKeys.securityNewIncidentWhatPerson.tr(),
        LocaleKeys.securityNewIncidentWhatDoor.tr(),
        LocaleKeys.securityNewIncidentWhatOther.tr(),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityNewIncidentTitle.tr()),
      body: SecurityNewIncidentBody(
        types: _types,
        presets: _presets,
        duplicateLine: LocaleKeys.securityNewIncidentDuplicateLine.tr(
          namedArgs: {
            'title': LocaleKeys.securitySampleAbandonedCar.tr(),
            'time': formatClock('02:40')
          },
        ),
        initialPlace: LocaleKeys.securitySampleGate2.tr(),
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
          label: LocaleKeys.securityNewIncidentSend.tr(),
          icon: AppIcons.send,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class SecurityPatrolScreen extends StatelessWidget {
  const SecurityPatrolScreen(
      {super.key, required this.patrolId, this.initialMapView = false});

  final String patrolId;
  final bool initialMapView;

  List<SecurityPatrolPointEntity> get _points => [
        SecurityPatrolPointEntity(
            number: 1,
            place: LocaleKeys.securitySampleP1.tr(),
            checkFor: LocaleKeys.securitySampleP1Check.tr(),
            state: AppRoutePointState.done,
            mapPosition: const Offset(0.82, 0.9),
            time: '22:06'),
        SecurityPatrolPointEntity(
            number: 2,
            place: LocaleKeys.securitySampleP2.tr(),
            checkFor: LocaleKeys.securitySampleP2Check.tr(),
            state: AppRoutePointState.done,
            mapPosition: const Offset(0.8, 0.62),
            time: '22:14'),
        SecurityPatrolPointEntity(
            number: 3,
            place: LocaleKeys.securitySampleP3.tr(),
            checkFor: LocaleKeys.securitySampleP3Check.tr(),
            state: AppRoutePointState.done,
            mapPosition: const Offset(0.78, 0.3),
            time: '22:23'),
        SecurityPatrolPointEntity(
            number: 4,
            place: LocaleKeys.securitySampleP4.tr(),
            checkFor: LocaleKeys.securitySampleP4Check.tr(),
            state: AppRoutePointState.done,
            mapPosition: const Offset(0.55, 0.12),
            time: '22:31'),
        SecurityPatrolPointEntity(
            number: 5,
            place: LocaleKeys.securitySampleP5.tr(),
            checkFor: LocaleKeys.securitySampleP5Check.tr(),
            state: AppRoutePointState.next,
            mapPosition: const Offset(0.5, 0.42)),
        SecurityPatrolPointEntity(
            number: 6,
            place: LocaleKeys.securitySampleP6.tr(),
            checkFor: LocaleKeys.securitySampleP6Check.tr(),
            state: AppRoutePointState.remaining,
            mapPosition: const Offset(0.2, 0.2)),
        SecurityPatrolPointEntity(
            number: 7,
            place: LocaleKeys.securitySampleP7.tr(),
            checkFor: LocaleKeys.securitySampleP7Check.tr(),
            state: AppRoutePointState.remaining,
            mapPosition: const Offset(0.18, 0.48)),
        SecurityPatrolPointEntity(
            number: 8,
            place: LocaleKeys.securitySampleP8.tr(),
            checkFor: LocaleKeys.securitySampleP8Check.tr(),
            state: AppRoutePointState.remaining,
            mapPosition: const Offset(0.2, 0.82)),
        SecurityPatrolPointEntity(
            number: 9,
            place: LocaleKeys.securitySampleP9.tr(),
            checkFor: LocaleKeys.securitySampleP9Check.tr(),
            state: AppRoutePointState.remaining,
            mapPosition: const Offset(0.48, 0.72)),
      ];

  List<AppRouteMapBuildingData> get _buildings => [
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapMainGate.tr(),
            area: const Rect.fromLTWH(0.62, 0.86, 0.34, 0.1)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapZoneA.tr(),
            area: const Rect.fromLTWH(0.66, 0.5, 0.3, 0.22)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapClub.tr(),
            area: const Rect.fromLTWH(0.64, 0.16, 0.32, 0.2)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapBuilding5.tr(),
            area: const Rect.fromLTWH(0.36, 0.3, 0.24, 0.16)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapZoneB.tr(),
            area: const Rect.fromLTWH(0.04, 0.06, 0.3, 0.2)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapGarageB.tr(),
            area: const Rect.fromLTWH(0.04, 0.36, 0.26, 0.18)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapServiceGate.tr(),
            area: const Rect.fromLTWH(0.04, 0.86, 0.32, 0.1)),
        AppRouteMapBuildingData(
            label: LocaleKeys.securitySampleMapPool.tr(),
            area: const Rect.fromLTWH(0.36, 0.6, 0.24, 0.16)),
      ];

  @override
  Widget build(BuildContext context) {
    final guardName = LocaleKeys.securitySampleSherifName.tr();
    final points = _points;
    return SecurityListMapScopeWidget(
      initialMapView: initialMapView,
      builder: (context, isMapView, onViewChanged) => AppScaffold(
        backRow: AppBackRow(
          title: LocaleKeys.securitySampleNightPatrol.tr(),
          trailingAction: AppSmallPillButton(
              label: LocaleKeys.commonCall.tr(),
              icon: AppIcons.phone,
              onPressed: () {}),
        ),
        body: SecurityPatrolBody(
          isMapView: isMapView,
          onViewChanged: onViewChanged,
          guardName: guardName,
          startedAt: '22:04',
          points: points,
          buildings: _buildings,
        ),
        pinned: isMapView
            ? AppPinnedActions(
                primary: AppPrimaryButton(
                  label: LocaleKeys.securityPatrolCallName
                      .tr(namedArgs: {'name': guardName}),
                  icon: AppIcons.phone,
                  onPressed: () {},
                ),
              )
            : null,
      ),
    );
  }
}

class SecurityPatrolsScreen extends StatelessWidget {
  const SecurityPatrolsScreen({super.key});

  SecurityPatrolEntity get _current => SecurityPatrolEntity(
        id: 'night',
        icon: AppIcons.route,
        title: LocaleKeys.securitySampleNightPatrol.tr(),
        line: LocaleKeys.securityPatrolsStartedLine.tr(
          namedArgs: {
            'name': LocaleKeys.securitySampleSherifName.tr(),
            'time': formatClock('22:04')
          },
        ),
        progressLabel: LocaleKeys.commonProgress
            .tr(namedArgs: {'done': ltrIsolate('4'), 'total': ltrIsolate('9')}),
      );

  List<SecurityPatrolEntity> get _today => [
        SecurityPatrolEntity(
          id: 'dawn',
          icon: AppIcons.circleCheck,
          title: LocaleKeys.securitySampleDawnPatrol.tr(),
          line: LocaleKeys.securityPatrolsCompletedLine.tr(
              namedArgs: {'done': ltrIsolate('9'), 'total': ltrIsolate('9')}),
          time: '04:00',
        ),
        SecurityPatrolEntity(
          id: 'morning',
          icon: AppIcons.calendarClock,
          title: LocaleKeys.securitySampleMorningPatrol.tr(),
          line: LocaleKeys.securityPatrolsScheduled.tr(),
          time: '06:30',
        ),
        SecurityPatrolEntity(
          id: 'noon',
          icon: AppIcons.calendarClock,
          title: LocaleKeys.securitySampleNoonPatrol.tr(),
          line: LocaleKeys.securityPatrolsScheduled.tr(),
          time: '13:00',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: SecurityPatrolsBody(
        current: _current,
        today: _today,
        onPatrolPressed: (patrol) =>
            context.push(SecurityRoutes.patrol(patrol.id)),
      ),
    );
  }
}

class SecurityRecordingRequestScreen extends StatelessWidget {
  const SecurityRecordingRequestScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityRecordingTitle.tr()),
      body: SecurityRecordingBody(
        cameraName: LocaleKeys.securitySampleGate2Parking.tr(),
        fromTime: '02:30',
        toTime: '03:00',
        incidents: [
          AppChoiceData(
            icon: AppIcons.car,
            title: LocaleKeys.securitySampleAbandonedCar.tr(),
            line: LocaleKeys.commonSince
                .tr(namedArgs: {'time': formatClock('02:40')}),
          ),
          AppChoiceData(
            icon: AppIcons.circleSlash,
            title: LocaleKeys.securityRecordingNoIncident.tr(),
            line: LocaleKeys.securityRecordingReviewOnly.tr(),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.securityRecordingHint
            .tr(namedArgs: {'minutes': ltrIsolate('15')}),
        primary: AppPrimaryButton(
          label: LocaleKeys.securityRecordingSend.tr(),
          icon: AppIcons.send,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class SecurityReportScreen extends StatelessWidget {
  const SecurityReportScreen({super.key});

  List<AppBarChartBarData> get _bars => [
        for (final (hour, value) in const [
          (6, 4),
          (7, 10),
          (8, 18),
          (9, 12),
          (10, 9),
          (11, 8),
          (12, 11),
          (13, 13),
          (14, 10),
          (15, 15),
          (16, 22)
        ])
          AppBarChartBarData(
              label: '$hour', value: value, showsLabel: hour.isEven),
      ];

  List<AppFactData> get _facts => [
        AppFactData(
            number: '128', words: LocaleKeys.securityReportFactEntries.tr()),
        AppFactData(
            number: '3',
            words: LocaleKeys.securityReportFactIncidents
                .tr(namedArgs: {'closed': ltrIsolate('1')})),
        AppFactData(
          number: LocaleKeys.commonProgress.tr(
              namedArgs: {'done': ltrIsolate('5'), 'total': ltrIsolate('6')}),
          words: LocaleKeys.securityReportFactPatrols.tr(),
        ),
        AppFactData(
          number: LocaleKeys.commonProgress.tr(
              namedArgs: {'done': ltrIsolate('6'), 'total': ltrIsolate('7')}),
          words: LocaleKeys.securityReportFactGuards.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.securityReportTitle.tr()),
      body: SecurityReportBody(
        periods: [
          LocaleKeys.securityReportToday.tr(),
          LocaleKeys.securityReportWeek.tr(),
          LocaleKeys.securityReportMonth.tr(),
        ],
        bars: _bars,
        facts: _facts,
      ),
      pinned: AppPinnedActions(
        primary: AppPrimaryButton(
            label: LocaleKeys.securityReportDownload.tr(),
            icon: AppIcons.download,
            onPressed: () {}),
      ),
    );
  }
}

class StaffSecurityCamerasScreen extends StatelessWidget {
  const StaffSecurityCamerasScreen({super.key});

  static const List<String> _areas = ['gates', 'club', 'garages'];

  static String _stateOf(SecurityCameraRowEntity camera) {
    if (camera.isOnline) return LocaleKeys.securityCamerasWorking.tr();
    if (camera.status == 'maintenance') {
      return LocaleKeys.securityCamerasMaintenance.tr();
    }
    final since = camera.lastSeenAt;
    return since == null
        ? LocaleKeys.securityCamerasStopped.tr()
        : LocaleKeys.securityCamerasStoppedSince
            .tr(namedArgs: {'time': formatClock(clockOf(since))});
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.securityCamerasTitle.tr());
    return AppLoadView<List<SecurityCameraRowEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetSecurityCameras>()(compoundId)),
      backRow: backRow,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, cameras, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, areaIndex) {
            final area = _areas[areaIndex];
            final inArea = [
              for (final camera in cameras)
                if (camera.area == area) camera,
            ];
            final stopped =
                inArea.where((camera) => camera.status == 'offline').firstOrNull;
            return AppScaffold(
              backRow: backRow,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SecurityCamerasBody(
                    selectedIndex: areaIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    filters: [
                      for (final (key, code) in [
                        (LocaleKeys.securityCamerasFilterGates, 'gates'),
                        (LocaleKeys.securityCamerasFilterClub, 'club'),
                        (LocaleKeys.securityCamerasFilterGarages, 'garages'),
                      ])
                        '${key.tr()} ${ltrIsolate('${cameras.where((camera) => camera.area == code).length}')}',
                    ],
                    stoppedCameraName: stopped?.name,
                    stoppedSince: stopped?.lastSeenAt == null
                        ? ''
                        : clockOf(stopped!.lastSeenAt!),
                    cameras: [
                      for (final camera in inArea)
                        SecurityCameraEntity(
                          id: camera.id,
                          name: camera.name,
                          state: _stateOf(camera),
                          isLive: camera.isOnline,
                        ),
                    ],
                    onOpenPressed: (camera) =>
                        context.push(SecurityRoutes.cameraLive(camera.id)),
                  ),
                  if (inArea.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.videoOff,
                      title: LocaleKeys.securityCamerasEmpty.tr(),
                      line: '',
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

typedef _Reports = Map<SecurityReportRange, SecurityReportEntity>;

class StaffSecurityReportScreen extends StatelessWidget {
  const StaffSecurityReportScreen({super.key});

  static ResultFuture<_Reports> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final range in SecurityReportRange.values)
            serviceLocator<GetSecurityReport>()(
                GetSecurityReportParams(compoundId: compoundId, range: range)),
        ]);
        final reports = <SecurityReportRange, SecurityReportEntity>{};
        for (var i = 0; i < results.length; i++) {
          final failure = results[i].getLeft().toNullable();
          if (failure != null) return Left(failure);
          reports[SecurityReportRange.values[i]] =
              results[i].getOrElse((_) => const SecurityReportEntity());
        }
        return Right(reports);
      });

  static String _progress(int done, int total) => LocaleKeys.commonProgress
      .tr(namedArgs: {'done': ltrIsolate('$done'), 'total': ltrIsolate('$total')});

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.securityReportTitle.tr());
    return AppLoadView<_Reports>(
      load: _loadAll,
      backRow: backRow,
      refreshEvery: const Duration(minutes: 5),
      builder: (context, reports, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, rangeIndex) {
            final report = reports[SecurityReportRange.values[rangeIndex]] ??
                const SecurityReportEntity();
            return AppScaffold(
              backRow: backRow,
              body: SecurityReportBody(
                selectedIndex: rangeIndex,
                onPeriodSelected: context.read<SelectionCubit>().select,
                periods: [
                  LocaleKeys.securityReportToday.tr(),
                  LocaleKeys.securityReportWeek.tr(),
                  LocaleKeys.securityReportMonth.tr(),
                ],
                bars: [
                  for (var hour = 0; hour < report.entriesByHour.length; hour++)
                    AppBarChartBarData(
                      label: '$hour',
                      value: report.entriesByHour[hour],
                      showsLabel: hour % 3 == 0,
                    ),
                ],
                facts: [
                  AppFactData(
                      number: '${report.entriesTotal}',
                      words: LocaleKeys.securityReportFactEntries.tr()),
                  AppFactData(
                      number: '${report.refusalsTotal}',
                      words: LocaleKeys.securityReportFactRefusals.tr()),
                  AppFactData(
                      number: '${report.incidentsTotal}',
                      words: LocaleKeys.securityReportFactIncidents.tr(
                          namedArgs: {
                            'closed': ltrIsolate('${report.incidentsClosed}')
                          })),
                  AppFactData(
                      number: _progress(
                          report.patrolsCompleted, report.patrolsTotal),
                      words: LocaleKeys.securityReportFactPatrols.tr()),
                  AppFactData(
                      number:
                          _progress(report.shiftsStarted, report.shiftsTotal),
                      words: LocaleKeys.securityReportFactShifts.tr()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// «البوابات» with a backend (`gates_status`): entries in the last hour
/// and when each scanner last updated.
class StaffSecurityGatesScreen extends StatelessWidget {
  const StaffSecurityGatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.securityGatesTitle.tr());
    return AppLoadView<List<GateStatusEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetGatesStatus>()(compoundId)),
      backRow: backRow,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, gates, reload) {
        final rows = [
          for (final gate in gates)
            SecurityGateEntity(
              name: gate.name,
              officerName: gate.officerName ??
                  LocaleKeys.securityGatesNoOfficer.tr(),
              scannerState: gate.lastBundleAt == null
                  ? LocaleKeys.securityBackendScannerNever.tr()
                  : LocaleKeys.securityBackendScannerUpdated.tr(namedArgs: {
                      'time': formatClock(clockOf(gate.lastBundleAt!)),
                    }),
              entriesLastHour: gate.entriesLastHour,
            ),
        ];
        return AppScaffold(
          backRow: backRow,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SecurityGatesBody(
                gates: rows,
                onCallPressed: (row) => callSecurityContact(
                    context, gates[rows.indexOf(row)].officerPhone),
              ),
              if (gates.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.doorOpen,
                  title: LocaleKeys.securityBackendNoGates.tr(),
                  line: '',
                ),
            ],
          ),
        );
      },
    );
  }
}

typedef _IncidentPages = (SecurityIncidentsPageEntity, SecurityIncidentsPageEntity);

class StaffSecurityIncidentsScreen extends StatelessWidget {
  const StaffSecurityIncidentsScreen({super.key});

  static ResultFuture<_IncidentPages> _loadBoth() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          serviceLocator<GetSecurityIncidents>()(
              GetSecurityIncidentsParams(compoundId: compoundId, isOpen: true)),
          serviceLocator<GetSecurityIncidents>()(GetSecurityIncidentsParams(
              compoundId: compoundId, isOpen: false)),
        ]);
        for (final result in results) {
          final failure = result.getLeft().toNullable();
          if (failure != null) return Left(failure);
        }
        return Right((
          results[0].getOrElse((_) => const SecurityIncidentsPageEntity()),
          results[1].getOrElse((_) => const SecurityIncidentsPageEntity()),
        ));
      });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<_IncidentPages>(
      load: _loadBoth,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, pages, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, tabIndex) {
            final (open, closed) = pages;
            final page = tabIndex == 0 ? open : closed;
            final rows = page.items;
            return AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SecurityIncidentsBody(
                    selectedIndex: tabIndex,
                    onFilterSelected: context.read<SelectionCubit>().select,
                    filters: [
                      LocaleKeys.securityIncidentsOpen.tr(
                          namedArgs: {'count': ltrIsolate('${open.openCount}')}),
                      LocaleKeys.securityIncidentsClosed.tr(namedArgs: {
                        'count': ltrIsolate('${open.closedCount}')
                      }),
                    ],
                    incidents: [
                      for (final row in rows) SecurityIncidentTexts.entityOf(row),
                    ],
                    onNewIncidentPressed: () async {
                      await context.push(SecurityRoutes.newIncident);
                      await reload();
                    },
                    onIncidentPressed: (incident) async {
                      await context.push(SecurityRoutes.incident(incident.id));
                      await reload();
                    },
                  ),
                  if (rows.isEmpty)
                    AppStatusBody.message(
                      icon: tabIndex == 0 ? AppIcons.shieldCheck : AppIcons.archive,
                      title: tabIndex == 0
                          ? LocaleKeys.securityIncidentsEmptyOpen.tr()
                          : LocaleKeys.securityIncidentsEmptyClosed.tr(),
                      line: '',
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class StaffSecurityIncidentScreen extends StatelessWidget {
  const StaffSecurityIncidentScreen({super.key, required this.incidentId});

  final String incidentId;

  Future<void> _openCloseSheet(
    BuildContext context,
    SecurityIncidentDetailEntity detail,
    Future<void> Function() reload,
  ) async {
    final isClosed = await showAppFloatingSheet<bool>(
      context,
      builder: (sheetContext) => BlocProvider(
        create: (_) => SecurityCloseIncidentCubit(),
        child: Builder(
          builder: (cubitContext) => AppBackendAction(
            builder: (actionContext, isBusy, send) {
              final cubit = cubitContext.read<SecurityCloseIncidentCubit>();
              return SecurityIncidentCloseSheetWidget(
                line: LocaleKeys.securityIncidentCloseQuestion.tr(),
                outcomes: [
                  LocaleKeys.securityIncidentOutcomeSolved.tr(),
                  LocaleKeys.securityIncidentOutcomeNotSolved.tr(),
                ],
                onOutcomeSelected: cubit.selectOutcome,
                noteController: cubit.noteController,
                isBusy: isBusy,
                onCancelPressed: () => Navigator.pop(sheetContext),
                onClosePressed: () => send<void>(
                  () => serviceLocator<CloseIncident>()(CloseIncidentParams(
                    incidentId: detail.id,
                    outcomeCode:
                        SecurityIncidentTexts.closeOutcomes[cubit.state],
                    note: cubit.noteController.text,
                  )),
                  onSuccess: (_) => Navigator.pop(sheetContext, true),
                ),
              );
            },
          ),
        ),
      ),
    );
    if (isClosed != true || !context.mounted) return;
    context.showAppMessage(LocaleKeys.securityIncidentClosedDone.tr());
    await reload();
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.securityIncidentTitle.tr());
    final id = int.tryParse(incidentId) ?? 0;
    return AppLoadView<SecurityIncidentDetailEntity>(
      load: () => serviceLocator<GetSecurityIncidentDetail>()(id),
      backRow: backRow,
      builder: (context, detail, reload) {
        final reporter = detail.reporterName ??
            LocaleKeys.securityIncidentUnknownReporter.tr();
        final incident = SecurityIncidentTexts.entityOf(
          SecurityIncidentRowEntity(
            id: detail.id,
            typeCode: detail.typeCode,
            place: detail.place,
            status: detail.status,
            createdAt: detail.createdAt,
            reporterName: reporter,
            plate: detail.plate,
          ),
        );
        return AppScaffold(
          backRow: backRow,
          body: SecurityIncidentBody(
            incident: incident,
            place: detail.place,
            photosLabel:
                SecurityIncidentTexts.photosLabel(detail.photoPaths.length),
            description: detail.description,
            statusLabel: detail.isOpen
                ? null
                : SecurityIncidentTexts.outcomeTitle(detail.outcomeCode),
            extraLines: [
              if (detail.hasCoordinates)
                AppInfoLineData(
                  icon: AppIcons.map,
                  label: LocaleKeys.securityIncidentMap.tr(),
                  value: LocaleKeys.securityIncidentMapLine.tr(),
                  trailing: AppSmallPillButton(
                    label: LocaleKeys.securityIncidentOpenMap.tr(),
                    icon: AppIcons.externalLink,
                    isFilled: false,
                    onPressed: () async {
                      final isOpened = await openInGoogleMaps(
                        latitude: detail.latitude,
                        longitude: detail.longitude,
                      );
                      if (!isOpened && context.mounted) {
                        context.showAppMessage(
                            LocaleKeys.securityIncidentMapFailed.tr());
                      }
                    },
                  ),
                ),
              if (detail.gateName case final gate?)
                AppInfoLineData(
                    icon: AppIcons.doorOpen,
                    label: LocaleKeys.securityIncidentGate.tr(),
                    value: gate),
              if (detail.patrolPointName case final point?)
                AppInfoLineData(
                    icon: AppIcons.route,
                    label: LocaleKeys.securityIncidentPoint.tr(),
                    value: point),
              if (!detail.isOpen &&
                  (detail.resolutionNotes?.trim().isNotEmpty ?? false))
                AppInfoLineData(
                    icon: AppIcons.circleCheck,
                    label: LocaleKeys.securityIncidentOutcome.tr(),
                    value: detail.resolutionNotes!.trim()),
            ],
          ),
          pinned: detail.isOpen
              ? SecurityIncidentActionsWidget(
                  reporterName: reporter,
                  reporterFirstName: reporter.split(' ').first,
                  onCallPressed: () =>
                      callSecurityContact(context, detail.reporterPhone),
                  onCameraPressed: () => context.push(SecurityRoutes.cameras),
                  onClosePressed: () =>
                      _openCloseSheet(context, detail, reload),
                )
              : AppPinnedActions(
                  primary: AppPrimaryButton(
                    label: LocaleKeys.securityIncidentCallName
                        .tr(namedArgs: {'name': reporter.split(' ').first}),
                    icon: AppIcons.phone,
                    onPressed: () =>
                        callSecurityContact(context, detail.reporterPhone),
                  ),
                ),
        );
      },
    );
  }
}

class StaffSecurityNewIncidentScreen extends StatelessWidget {
  const StaffSecurityNewIncidentScreen({super.key});

  Future<void> _attachPhoto(BuildContext context) async {
    final cubit = context.read<SecurityNewIncidentCubit>();
    if (!cubit.canAddPhoto) {
      context.showAppMessage(LocaleKeys.gateReportPhotoLimit.tr());
      return;
    }
    final (outcome, bytes) = await pickPhotoBytes(context);
    if (!context.mounted) return;
    switch (outcome) {
      case PickPhotoOutcome.picked:
        if (bytes != null) cubit.addPhoto(bytes);
      case PickPhotoOutcome.failed:
        context.showAppMessage(LocaleKeys.gateReportPhotoFailed.tr());
      case PickPhotoOutcome.cancelled:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SecurityNewIncidentCubit(),
      child: BlocBuilder<SecurityNewIncidentCubit, SecurityNewIncidentState>(
        builder: (context, form) {
          final cubit = context.read<SecurityNewIncidentCubit>();
          return AppBackendAction(
            builder: (context, isBusy, send) => AppScaffold(
              backRow:
                  AppBackRow(title: LocaleKeys.securityNewIncidentTitle.tr()),
              body: SecurityNewIncidentBody(
                types: [
                  LocaleKeys.securityNewIncidentTypeSecurity.tr(),
                  LocaleKeys.securityNewIncidentTypeSafety.tr(),
                  LocaleKeys.securityNewIncidentTypeDamage.tr(),
                  LocaleKeys.securityNewIncidentTypeFire.tr(),
                  LocaleKeys.securityTypesOtherProblem.tr(),
                ],
                presets: const [],
                duplicateLine: '',
                initialPlace: '',
                showDuplicateNotice: false,
                onTypeSelected: cubit.selectType,
                placeController: cubit.placeController,
                onPlacePressed: isBusy
                    ? null
                    : () async {
                        final picked = await chooseLocation(
                          context,
                          initial: cubit.location,
                        );
                        if (picked != null) cubit.setLocation(picked);
                      },
                detailsController: cubit.detailsController,
                photos: form.photos,
                onAttachPhotoPressed:
                    isBusy ? null : () => _attachPhoto(context),
                onRemovePhoto: isBusy ? null : cubit.removePhoto,
                initialNotify: form.notifyManagement,
                onNotifyChanged: cubit.setNotifyManagement,
              ),
              pinned: AppPinnedActions(
                primary: AppPrimaryButton(
                  label: LocaleKeys.securityNewIncidentSend.tr(),
                  icon: AppIcons.send,
                  isLoading: isBusy,
                  onPressed: () {
                    final place = cubit.placeController.text.trim();
                    if (place.isEmpty) {
                      context.showAppMessage(
                          LocaleKeys.securityBackendPlaceRequired.tr());
                      return;
                    }
                    send<SecurityReportedIncidentEntity>(
                      () => StaffCompound.run(
                        (compoundId) =>
                            serviceLocator<ReportSecurityIncident>()(
                          ReportSecurityIncidentParams(
                            compoundId: compoundId,
                            typeCode: SecurityIncidentTexts
                                .newIncidentTypes[form.typeIndex],
                            place: place,
                            description: cubit.detailsController.text,
                            photos: form.photos,
                            notifyManagement: form.notifyManagement,
                            latitude: cubit.location?.latitude,
                            longitude: cubit.location?.longitude,
                          ),
                        ),
                      ),
                      onSuccess: (reported) {
                        context.showAppMessage(
                          LocaleKeys.securityBackendIncidentReported
                              .tr(namedArgs: {
                            'id': ltrIsolate('${reported.incidentId}')
                          }),
                        );
                        context.pop(true);
                      },
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class StaffSecurityPatrolsScreen extends StatelessWidget {
  const StaffSecurityPatrolsScreen({super.key});

  static SecurityPatrolEntity _patrolOf(SecurityPatrolRunEntity run) =>
      SecurityPatrolEntity(
        id: run.runId,
        icon: run.isCompleted ? AppIcons.circleCheck : AppIcons.route,
        title: run.routeKey == 'night'
            ? LocaleKeys.securityPatrolsRouteNight.tr()
            : LocaleKeys.securityPatrolsRouteOther
                .tr(namedArgs: {'name': run.routeKey}),
        line: LocaleKeys.securityPatrolsStartedLine.tr(namedArgs: {
          'name': run.guardName ??
              LocaleKeys.securityBackendStaffNumber
                  .tr(namedArgs: {'id': ltrIsolate('${run.guardProfileId}')}),
          'time': run.startedAt == null
              ? ''
              : formatClock(clockOf(run.startedAt!)),
        }),
        progressLabel: LocaleKeys.commonProgress.tr(namedArgs: {
          'done': ltrIsolate('${run.done}'),
          'total': ltrIsolate('${run.total}'),
        }),
      );

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<SecurityPatrolRunEntity>>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetSecurityPatrolOverview>()(compoundId),
      ),
      hasTabBar: true,
      refreshEvery: const Duration(seconds: 30),
      builder: (context, runs, reload) {
        if (runs.isEmpty) {
          return AppScaffold(
            hasTabBar: true,
            body: AppStatusBody.message(
              icon: AppIcons.route,
              title: LocaleKeys.securityBackendNoPatrols.tr(),
              line: '',
            ),
          );
        }
        final active =
            runs.where((run) => !run.isCompleted).firstOrNull ?? runs.first;
        final others = [
          for (final run in runs)
            if (run.runId != active.runId) _patrolOf(run),
        ];
        return AppScaffold(
          hasTabBar: true,
          body: SecurityPatrolsBody(
            current: _patrolOf(active),
            today: others,
            onPatrolPressed: (patrol) =>
                context.push(SecurityRoutes.patrol(patrol.id)),
          ),
        );
      },
    );
  }
}

class StaffSecurityPatrolScreen extends StatelessWidget {
  const StaffSecurityPatrolScreen({super.key, required this.patrolId});

  final String patrolId;

  List<SecurityPatrolPointEntity> _pointsOf(SecurityPatrolDetailEntity detail) {
    final total = detail.total;
    final done = detail.done;
    return [
      for (var i = 0; i < total; i++)
        SecurityPatrolPointEntity(
          number: i + 1,
          place: i == done && detail.nextPointName != null
              ? detail.nextPointName!
              : LocaleKeys.securityBackendPointIndex
                  .tr(namedArgs: {'number': ltrIsolate('${i + 1}')}),
          checkFor: i == done ? (detail.nextPointCheck ?? '') : '',
          state: i < done
              ? AppRoutePointState.done
              : i == done
                  ? AppRoutePointState.next
                  : AppRoutePointState.remaining,
          mapPosition: Offset(0.2 + ((i % 3) * 0.3), 0.2 + ((i ~/ 3) * 0.25)),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.securityPatrolsTitle.tr());
    return AppLoadView<SecurityPatrolDetailEntity>(
      load: () => serviceLocator<GetSecurityPatrolDetail>()(patrolId),
      backRow: backRow,
      builder: (context, detail, reload) => SecurityListMapScopeWidget(
        initialMapView: false,
        builder: (context, isMapView, onViewChanged) => AppScaffold(
          backRow: backRow,
          body: SecurityPatrolBody(
            isMapView: isMapView,
            onViewChanged: onViewChanged,
            guardName: LocaleKeys.securityPatrolsTitle.tr(),
            startedAt: '',
            points: _pointsOf(detail),
            buildings: const [],
          ),
        ),
      ),
    );
  }
}

/// The servers send profile ids, not names (see the backend requests doc).
String _staffLabel(int profileId) =>
    LocaleKeys.securityBackendStaffNumber.tr(namedArgs: {'id': '$profileId'});

class StaffSecurityHomeScreen extends StatelessWidget {
  const StaffSecurityHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<(SecuritySummaryEntity, List<SecurityGuardNowEntity>)>(
      load: () => StaffCompound.run((compoundId) async {
        final summary = await serviceLocator<GetSecuritySummary>()(compoundId);
        final guards = await serviceLocator<GetGuardsNow>()(GetGuardsNowParams(
            compoundId: compoundId, filter: SecurityGuardsFilter.all));
        return summary.flatMap((s) => guards.map((g) => (s, g)));
      }),
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, data, reload) {
        final (summary, guards) = data;
        final late = guards.where((guard) => guard.isLate).firstOrNull;
        return AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: SecurityHomeBody(
            staffName: StaffCompound.nameOr(
              LocaleKeys.rolesSecurityTitle.tr(),
              languageCode: context.locale.languageCode,
            ),
            roleName: LocaleKeys.rolesSecurityTitle.tr(),
            postName: LocaleKeys.rolesSecurityPost.tr(),
            openIncidentsCount: summary.openIncidentsCount,
            patrolDoneCount: summary.patrolDoneCount,
            patrolTotalCount: summary.patrolTotalCount,
            incidents: [
              for (final row in summary.recentIncidents)
                SecurityIncidentTexts.entityOf(row),
            ],
            onIncidentPressed: (incident) async {
              await context.push(SecurityRoutes.homeIncident(incident.id));
              await reload();
            },
            onLateGuardCallPressed: late == null
                ? null
                : () => callSecurityContact(context, late.phone),
            lateGuard: late == null
                ? null
                : SecurityLateGuardEntity(
                    name: late.name ?? _staffLabel(late.profileId),
                    minutesLate: late.startsAt == null
                        ? 0
                        : DateTime.now().difference(late.startsAt!).inMinutes,
                    postName: late.postName ?? '',
                  ),
            onOpenIncidentsPressed: () => context.go(SecurityRoutes.incidents),
            onPatrolPressed: () => context.go(SecurityRoutes.patrols),
            onViewAllPressed: () => context.go(SecurityRoutes.incidents),
            onShortcutPressed: (index) => context.push(switch (index) {
              0 => SecurityRoutes.cameras,
              1 => SecurityRoutes.gates,
              2 => SecurityRoutes.handovers,
              _ => SecurityRoutes.report,
            }),
          ),
        );
      },
    );
  }
}

typedef _GuardLists = Map<SecurityGuardsFilter, List<SecurityGuardNowEntity>>;

/// «الحراس» with a backend. The four lists of `guards_now` (all, on gates,
/// on patrol, on break) load together once, so every chip has its count.
/// Choosing a chip only changes the [SelectionCubit]; nothing reloads.
class StaffSecurityGuardsScreen extends StatelessWidget {
  const StaffSecurityGuardsScreen({super.key});

  /// The server's role keys are the StaffRole paths.
  static String _roleTitle(String roleKey) {
    for (final role in StaffRole.values) {
      if (role.path == roleKey) return role.titleKey.tr();
    }
    return roleKey;
  }

  static String _timeOf(SecurityGuardNowEntity guard) {
    if (guard.isLate) return LocaleKeys.securityBackendNotStarted.tr();
    if (guard.isOnBreak) return LocaleKeys.securityBackendOnBreak.tr();
    return LocaleKeys.securityBackendOnDuty.tr();
  }

  /// One request per filter, sent together; the first failure wins.
  static ResultFuture<_GuardLists> _loadAll() =>
      StaffCompound.run((compoundId) async {
        final results = await Future.wait([
          for (final filter in SecurityGuardsFilter.values)
            serviceLocator<GetGuardsNow>()(
                GetGuardsNowParams(compoundId: compoundId, filter: filter)),
        ]);
        final lists = <SecurityGuardsFilter, List<SecurityGuardNowEntity>>{};
        for (var i = 0; i < results.length; i++) {
          final failure = results[i].getLeft().toNullable();
          if (failure != null) return Left(failure);
          lists[SecurityGuardsFilter.values[i]] =
              results[i].getOrElse((_) => const []);
        }
        return Right(lists);
      });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<_GuardLists>(
      load: _loadAll,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final filter = SecurityGuardsFilter.values[filterIndex];
            final guards = lists[filter] ?? const [];
            final all = lists[SecurityGuardsFilter.all] ?? const [];
            return AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppPageHeader(
                    title: LocaleKeys.securityGuardsTitle.tr(),
                    subtitle: LocaleKeys.securityGuardsSubtitle
                        .tr(namedArgs: {'count': ltrIsolate('${all.length}')}),
                  ),
                  SecurityGuardsListViewWidget(
                    selectedIndex: filterIndex,
                    filters: [
                      for (final each in SecurityGuardsFilter.values)
                        each.labelKey.tr(namedArgs: {
                          'count':
                              ltrIsolate('${(lists[each] ?? const []).length}'),
                        }),
                    ],
                    onFilterChanged: context.read<SelectionCubit>().select,
                    guards: [
                      for (final guard in guards)
                        SecurityGuardEntity(
                          id: '${guard.profileId}',
                          letter: firstLetter(guard.name ?? '#'),
                          name: guard.name ?? _staffLabel(guard.profileId),
                          line: [
                            _roleTitle(guard.roleKey),
                            if (guard.postName case final post?) post,
                          ].join(' · '),
                          time: _timeOf(guard),
                          isLate: guard.isLate,
                        ),
                    ],
                  ),
                  if (guards.isEmpty)
                    AppStatusBody.message(
                      icon: filter.emptyIcon,
                      title: filter.emptyKey.tr(),
                      line: '',
                    ),
                ],
                
              ),
            );
          },
        ),
      ),
    );
  }
}

extension on SecurityGuardsFilter {
  String get labelKey => switch (this) {
        SecurityGuardsFilter.all => LocaleKeys.securityGuardsFilterAll,
        SecurityGuardsFilter.onGates => LocaleKeys.securityGuardsFilterGates,
        SecurityGuardsFilter.onPatrol => LocaleKeys.securityGuardsFilterPatrol,
        SecurityGuardsFilter.onBreak => LocaleKeys.securityGuardsFilterBreak,
      };

  String get emptyKey => switch (this) {
        SecurityGuardsFilter.all => LocaleKeys.securityGuardsEmptyAll,
        SecurityGuardsFilter.onGates => LocaleKeys.securityGuardsEmptyGates,
        SecurityGuardsFilter.onPatrol => LocaleKeys.securityGuardsEmptyPatrol,
        SecurityGuardsFilter.onBreak => LocaleKeys.securityGuardsEmptyBreak,
      };

  IconData get emptyIcon => switch (this) {
        SecurityGuardsFilter.all => AppIcons.users,
        SecurityGuardsFilter.onGates => AppIcons.doorOpen,
        SecurityGuardsFilter.onPatrol => AppIcons.route,
        SecurityGuardsFilter.onBreak => AppIcons.coffee,
      };
}

/// «التسليمات» with a backend: `handovers`.
class StaffSecurityHandoversScreen extends StatelessWidget {
  const StaffSecurityHandoversScreen({super.key});

  static String _handoverTime(DateTime? endedAt, DateTime today) {
    if (endedAt == null) return '';
    final isToday = endedAt.year == today.year &&
        endedAt.month == today.month &&
        endedAt.day == today.day;
    if (isToday) return formatClock(clockOf(endedAt));
    return ltrIsolate('${endedAt.day}/${endedAt.month}');
  }

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<SecurityHandoverRowEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetHandovers>()(compoundId)),
      backRow: AppBackRow(title: LocaleKeys.securityHandoversTitle.tr()),
      builder: (context, handovers, reload) {
        final today = DateTime.now();
        final todayCount = handovers
            .where((handover) =>
                handover.endedAt != null &&
                handover.endedAt!.year == today.year &&
                handover.endedAt!.month == today.month &&
                handover.endedAt!.day == today.day)
            .length;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.securityHandoversTitle.tr()),
          body: SecurityHandoversBody(
            todayCount: todayCount,
            handovers: [
              for (final handover in handovers)
                SecurityHandoverEntity(
                  letter: firstLetter(handover.fromName ?? '#'),
                  fromName:
                      handover.fromName ?? _staffLabel(handover.profileId),
                  toName: handover.toName ?? handover.postName ?? '',
                  line: handover.note,
                  time: _handoverTime(handover.endedAt, today),
                  isUnread: handover.isUnread,
                ),
            ],
          ),
        );
      },
    );
  }
}

abstract final class SecurityRoutes {
  static const String home = '/security/home';
  static const String incidents = '/security/incidents';
  static const String patrols = '/security/patrols';
  static const String guards = '/security/guards';
  static const String gatesSegment = 'gates';
  static const String gates = '$home/$gatesSegment';
  static const String guardSegment = 'guard/:$idParam';
  static const String camerasSegment = 'cameras';
  static const String cameras = '$home/$camerasSegment';
  static const String cameraLiveSegment = 'camera/:$idParam';
  static const String recordingSegment = 'recording';
  static const String recordingRequest = '$home/$recordingSegment';
  static const String handoversSegment = 'handovers';
  static const String handovers = '$home/$handoversSegment';
  static const String reportSegment = 'report';
  static const String report = '$home/$reportSegment';

  static String cameraLive(String id) => '$home/camera/$id';
  static const String idParam = 'id';
  static const String incidentSegment = 'incident/:$idParam';

  static const String newIncidentSegment = 'new';
  static const String newIncident = '$incidents/$newIncidentSegment';
  static const String patrolSegment = 'patrol/:$idParam';

  static String patrol(String id) => '$patrols/patrol/$id';

  static String guard(String id) => '$guards/guard/$id';

  static String guardPatrol(String id) => '$guards/patrol/$id';

  static String homeIncident(String id) => '$home/incident/$id';

  static String incident(String id) => '$incidents/incident/$id';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'more':
        return const StaffMoreScreen(role: StaffRole.security);
      case 'home':
        return AppEnv.hasBackend
            ? const StaffSecurityHomeScreen()
            : const SecurityHomeScreen();
      case 'incidents':
        return AppEnv.hasBackend
            ? const StaffSecurityIncidentsScreen()
            : const SecurityIncidentsScreen();
      case 'patrols':
        return AppEnv.hasBackend
            ? const StaffSecurityPatrolsScreen()
            : const SecurityPatrolsScreen();
      case 'guards':
        return AppEnv.hasBackend
            ? const StaffSecurityGuardsScreen()
            : const SecurityGuardsScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    if (segment == 'guards') {
      return [
        GoRoute(
          path: guardSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) =>
              SecurityGuardScreen(guardId: state.pathParameters[idParam] ?? ''),
        ),
        GoRoute(
          path: patrolSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffSecurityPatrolScreen(
                  patrolId: state.pathParameters[idParam] ?? '')
              : SecurityPatrolScreen(
                  patrolId: state.pathParameters[idParam] ?? ''),
        ),
      ];
    }
    if (segment == 'patrols') {
      return [
        GoRoute(
          path: patrolSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffSecurityPatrolScreen(
                  patrolId: state.pathParameters[idParam] ?? '')
              : SecurityPatrolScreen(
                  patrolId: state.pathParameters[idParam] ?? ''),
        ),
      ];
    }
    if (segment != 'home' && segment != 'incidents') return const [];
    return [
      if (segment == 'home')
        GoRoute(
          path: gatesSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffSecurityGatesScreen()
              : const SecurityGatesScreen(),
        ),
      if (segment == 'home')
        GoRoute(
          path: camerasSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffSecurityCamerasScreen()
              : const SecurityCamerasScreen(),
        ),
      if (segment == 'home')
        GoRoute(
          path: cameraLiveSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => SecurityCameraLiveScreen(
              cameraId: state.pathParameters[idParam] ?? ''),
        ),
      if (segment == 'home')
        GoRoute(
          path: recordingSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => const SecurityRecordingRequestScreen(),
        ),
      if (segment == 'home')
        GoRoute(
          path: handoversSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffSecurityHandoversScreen()
              : const SecurityHandoversScreen(),
        ),
      if (segment == 'home')
        GoRoute(
          path: reportSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffSecurityReportScreen()
              : const SecurityReportScreen(),
        ),
      if (segment == 'incidents')
        GoRoute(
          path: newIncidentSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffSecurityNewIncidentScreen()
              : const SecurityNewIncidentScreen(),
        ),
      GoRoute(
        path: incidentSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? StaffSecurityIncidentScreen(
                incidentId: state.pathParameters[idParam] ?? '')
            : SecurityIncidentScreen(
                incidentId: state.pathParameters[idParam] ?? ''),
      ),
    ];
  }
}

class SecurityCameraLiveBody extends StatelessWidget {
  const SecurityCameraLiveBody({super.key, required this.keptDays});

  final int keptDays;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCameraTile(
            isLive: true,
            isLarge: true,
            height: AppSizes.cameraLive,
            statusLabel: LocaleKeys.securityCamerasLive.tr(),
            hint: LocaleKeys.securityCamerasLiveHint.tr(),
          ),
          Gap.h12,
          AppCard(
            child: AppInfoList(
              lines: [
                AppInfoLineData(
                  icon: AppIcons.activity,
                  label: LocaleKeys.securityCamerasLastMotion.tr(),
                  value: LocaleKeys.securityCamerasAMinuteAgo.tr(),
                ),
                AppInfoLineData(
                  icon: AppIcons.hardDrive,
                  label: LocaleKeys.securityCamerasRecording.tr(),
                  value: LocaleKeys.securityCamerasKeptDays
                      .tr(namedArgs: {'count': ltrIsolate('$keptDays')}),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SecurityCamerasBody extends StatelessWidget {
  const SecurityCamerasBody({
    super.key,
    required this.filters,
    required this.stoppedCameraName,
    required this.stoppedSince,
    required this.cameras,
    this.onOpenPressed,
    this.selectedIndex = 0,
    this.onFilterSelected,
  });

  final List<String> filters;
  final String? stoppedCameraName;
  final String stoppedSince;
  final int selectedIndex;
  final ValueChanged<int>? onFilterSelected;
  final List<SecurityCameraEntity> cameras;
  final ValueChanged<SecurityCameraEntity>? onOpenPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: selectedIndex,
            onSelected: onFilterSelected),
        Gap.h12,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (stoppedCameraName case final stoppedName?)
              AppDarkNoticeRow(
                icon: AppIcons.videoOff,
                title: LocaleKeys.securityCamerasStoppedTitle
                    .tr(namedArgs: {'name': stoppedName}),
                line: LocaleKeys.securityCamerasStoppedLine
                    .tr(namedArgs: {'time': formatClock(stoppedSince)}),
              ),
              for (final camera in cameras) ...[
                Gap.h12,
                SecurityCamerasCameraCardWidget(
                  camera: camera,
                  onOpenPressed: onOpenPressed == null
                      ? null
                      : () => onOpenPressed!(camera),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class SecurityCamerasCameraCardWidget extends StatelessWidget {
  const SecurityCamerasCameraCardWidget(
      {super.key, required this.camera, this.onOpenPressed});

  final SecurityCameraEntity camera;
  final VoidCallback? onOpenPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCameraTile(
            isLive: camera.isLive,
            statusLabel: camera.isLive
                ? LocaleKeys.securityCamerasLive.tr()
                : LocaleKeys.securityCamerasStopped.tr(),
          ),
          Gap.h12,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(camera.name,
                        style: AppTextStyles.rowTitle.tint(palette.text)),
                    Text(camera.state,
                        style: AppTextStyles.secondary
                            .tint(palette.textSecondary)),
                  ],
                ),
              ),
              Gap.w12,
              AppSmallPillButton(
                  label: LocaleKeys.securityCamerasOpen.tr(),
                  onPressed: onOpenPressed ?? () {}),
            ],
          ),
        ],
      ),
    );
  }
}

class SecurityGatesBody extends StatelessWidget {
  const SecurityGatesBody({super.key, required this.gates, this.onCallPressed});

  final List<SecurityGateEntity> gates;
  final ValueChanged<SecurityGateEntity>? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < gates.length; i++) ...[
            if (i > 0) Gap.h12,
            SecurityGatesGateCardWidget(
              gate: gates[i],
              onCallPressed:
                  onCallPressed == null ? null : () => onCallPressed!(gates[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class SecurityGatesGateCardWidget extends StatelessWidget {
  const SecurityGatesGateCardWidget(
      {super.key, required this.gate, this.onCallPressed});

  final SecurityGateEntity gate;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIconCircle(icon: AppIcons.doorOpen),
              Gap.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(gate.name,
                        style: AppTextStyles.rowTitle.tint(palette.text)),
                    Text(gate.officerName,
                        style: AppTextStyles.secondary
                            .tint(palette.textSecondary)),
                  ],
                ),
              ),
              Gap.w12,
              AppSmallPillButton(
                label: LocaleKeys.commonCall.tr(),
                icon: AppIcons.phone,
                onPressed: onCallPressed ?? () {},
              ),
            ],
          ),
          Gap.h12,
          AppInfoList(
            lines: [
              AppInfoLineData(
                icon: AppIcons.scanLine,
                label: LocaleKeys.securityGatesScanner.tr(),
                value: gate.scannerState,
              ),
              AppInfoLineData(
                icon: AppIcons.logIn,
                label: LocaleKeys.securityGatesEntriesLastHour.tr(),
                value: ltrIsolate('${gate.entriesLastHour}'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SecurityGuardActionsWidget extends StatelessWidget {
  const SecurityGuardActionsWidget(
      {super.key,
      required this.firstName,
      this.onShowOnMapPressed,
      this.onCallPressed});

  final String firstName;
  final VoidCallback? onShowOnMapPressed;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      secondary: AppSecondaryButton(
        label: LocaleKeys.securityGuardShowOnMap.tr(),
        icon: AppIcons.map,
        onPressed: onShowOnMapPressed,
      ),
      primary: AppPrimaryButton(
        label: LocaleKeys.securityIncidentCallName
            .tr(namedArgs: {'name': firstName}),
        icon: AppIcons.phone,
        onPressed: onCallPressed,
      ),
    );
  }
}

class SecurityGuardBody extends StatelessWidget {
  const SecurityGuardBody({
    super.key,
    required this.letter,
    required this.name,
    required this.line,
    required this.shiftStart,
    required this.shiftEnd,
    required this.doneCount,
    required this.totalCount,
    required this.lastPoint,
    required this.nextPoint,
  });

  final String letter;
  final String name;
  final String line;
  final String shiftStart;
  final String shiftEnd;
  final int doneCount;
  final int totalCount;
  final String lastPoint;
  final String nextPoint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SecurityGuardHeaderWidget(letter: letter, name: name, line: line),
            Gap.h16,
            AppInfoList(
              lines: [
                AppInfoLineData(
                  icon: AppIcons.clock,
                  label: LocaleKeys.securityGuardShift.tr(),
                  value: formatTimeRange(shiftStart, shiftEnd),
                ),
                AppInfoLineData(
                  icon: AppIcons.route,
                  label: LocaleKeys.securityGuardPatrol.tr(),
                  value: LocaleKeys.securityPatrolPoints.tr(
                    namedArgs: {
                      'done': ltrIsolate('$doneCount'),
                      'total': ltrIsolate('$totalCount')
                    },
                  ),
                ),
                AppInfoLineData(
                    icon: AppIcons.mapPin,
                    label: LocaleKeys.securityGuardLastPoint.tr(),
                    value: lastPoint),
                AppInfoLineData(
                  icon: forwardArrowIcon(context),
                  label: LocaleKeys.securityGuardNext.tr(),
                  value: nextPoint,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SecurityGuardHeaderWidget extends StatelessWidget {
  const SecurityGuardHeaderWidget(
      {super.key,
      required this.letter,
      required this.name,
      required this.line});

  final String letter;
  final String name;
  final String line;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        AppLetterAvatar(letter: letter),
        Gap.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: AppTextStyles.section.tint(palette.text)),
              Text(line,
                  style: AppTextStyles.secondary.tint(palette.textSecondary)),
            ],
          ),
        ),
        Gap.w12,
        AppStatusChip(
            icon: AppIcons.route, label: LocaleKeys.securityGuardOnPatrol.tr()),
      ],
    );
  }
}

class SecurityGuardsBody extends StatelessWidget {
  const SecurityGuardsBody({
    super.key,
    required this.guardsCount,
    required this.isMapView,
    required this.filters,
    required this.guards,
    required this.buildings,
    required this.markers,
    required this.missingGuardName,
    this.onViewChanged,
    this.onGuardPressed,
  });

  final int guardsCount;
  final bool isMapView;
  final List<String> filters;
  final List<SecurityGuardEntity> guards;
  final List<AppRouteMapBuildingData> buildings;
  final List<AppRouteMapMarkerData> markers;
  final String missingGuardName;
  final ValueChanged<int>? onViewChanged;
  final ValueChanged<SecurityGuardEntity>? onGuardPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.securityGuardsTitle.tr(),
          subtitle: LocaleKeys.securityGuardsSubtitle
              .tr(namedArgs: {'count': ltrIsolate('$guardsCount')}),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSegmentedControl(
            labels: [
              LocaleKeys.securityPatrolList.tr(),
              LocaleKeys.securityPatrolMap.tr()
            ],
            selectedIndex: isMapView ? 1 : 0,
            onSelected: onViewChanged,
          ),
        ),
        Gap.h12,
        isMapView
            ? SecurityGuardsMapViewWidget(
                buildings: buildings,
                markers: markers,
                missingGuardName: missingGuardName)
            : SecurityGuardsListViewWidget(
                filters: filters,
                guards: guards,
                onGuardPressed: onGuardPressed),
      ],
    );
  }
}

class SecurityGuardsListViewWidget extends StatelessWidget {
  const SecurityGuardsListViewWidget(
      {super.key,
      required this.filters,
      required this.guards,
      this.selectedIndex = 0,
      this.onGuardPressed,
      this.onFilterChanged});

  final List<String> filters;
  final List<SecurityGuardEntity> guards;

  /// The chip shown as chosen (the black one).
  final int selectedIndex;
  final ValueChanged<SecurityGuardEntity>? onGuardPressed;
  final ValueChanged<int>? onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: selectedIndex,
            onSelected: onFilterChanged),
        Gap.h12,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final guard in guards)
                AppListRowCard(
                  letter: guard.letter,
                  title: guard.name,
                  subtitle: guard.line,
                  trailing: AppRowTimeTrailing(
                      time: guard.time, isLate: guard.isLate),
                  onTap: onGuardPressed == null
                      ? null
                      : () => onGuardPressed!(guard),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class SecurityGuardsMapViewWidget extends StatelessWidget {
  const SecurityGuardsMapViewWidget({
    super.key,
    required this.buildings,
    required this.markers,
    required this.missingGuardName,
    this.onCallMissingPressed,
  });

  final List<AppRouteMapBuildingData> buildings;
  final List<AppRouteMapMarkerData> markers;
  final String missingGuardName;
  final VoidCallback? onCallMissingPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppRouteMap(buildings: buildings, markers: markers),
          Gap.h12,
          AppDarkNoticeRow(
            icon: AppIcons.userX,
            title: LocaleKeys.securityGuardsNotOnMapTitle
                .tr(namedArgs: {'name': missingGuardName}),
            line: LocaleKeys.securityGuardsNotOnMapLine.tr(),
            actionLabel: LocaleKeys.commonCall.tr(),
            actionIcon: AppIcons.phone,
            isActionFilled: true,
            onActionPressed: onCallMissingPressed,
          ),
        ],
      ),
    );
  }
}

class SecurityHandoversBody extends StatelessWidget {
  const SecurityHandoversBody(
      {super.key, required this.todayCount, required this.handovers});

  final int todayCount;
  final List<SecurityHandoverEntity> handovers;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SecurityHandoversSummaryCardWidget(count: todayCount),
          Gap.h12,
          SecurityHandoversListWidget(handovers: handovers),
        ],
      ),
    );
  }
}

class SecurityHandoversListWidget extends StatelessWidget {
  const SecurityHandoversListWidget(
      {super.key, required this.handovers, this.onHandoverPressed});

  final List<SecurityHandoverEntity> handovers;
  final ValueChanged<SecurityHandoverEntity>? onHandoverPressed;

  @override
  Widget build(BuildContext context) {
    return AppSpacedColumn(
      children: [
        for (final handover in handovers)
          AppListRowCard(
            letter: handover.letter,
            title: LocaleKeys.securityHandoversFromTo.tr(
                namedArgs: {'from': handover.fromName, 'to': handover.toName}),
            subtitle: handover.line,
            trailing: AppRowTimeTrailing(
              time: handover.time,
              chipIcon: handover.isUnread ? AppIcons.eyeOff : null,
              chipLabel: handover.isUnread
                  ? LocaleKeys.securityHandoversUnread.tr()
                  : null,
            ),
            onTap: onHandoverPressed == null
                ? () {}
                : () => onHandoverPressed!(handover),
          ),
      ],
    );
  }
}

class SecurityHandoversSummaryCardWidget extends StatelessWidget {
  const SecurityHandoversSummaryCardWidget({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return AppDarkCard(
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStatusChip(
                icon: AppIcons.calendar, label: LocaleKeys.commonToday.tr()),
            Gap.h12,
            Text(
              LocaleKeys.securityHandoversCount
                  .tr(namedArgs: {'count': ltrIsolate('$count')}),
              style: AppTextStyles.bigNumber.tint(context.palette.text),
            ),
            Gap.h4,
            Text(
              LocaleKeys.securityHandoversUnreadLine.tr(),
              style: AppTextStyles.body.tint(context.palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class SecurityHomeBody extends StatelessWidget {
  const SecurityHomeBody({
    super.key,
    required this.staffName,
    required this.roleName,
    required this.postName,
    required this.openIncidentsCount,
    required this.patrolDoneCount,
    required this.patrolTotalCount,
    required this.incidents,
    this.lateGuard,
    this.onLateGuardCallPressed,
    this.onOpenIncidentsPressed,
    this.onPatrolPressed,
    this.onViewAllPressed,
    this.onIncidentPressed,
    this.onShortcutPressed,
  });

  final String staffName;
  final String roleName;
  final String postName;
  final int openIncidentsCount;
  final int patrolDoneCount;
  final int patrolTotalCount;
  final List<SecurityIncidentEntity> incidents;

  /// Hidden when nobody is late.
  final SecurityLateGuardEntity? lateGuard;
  final VoidCallback? onLateGuardCallPressed;
  final VoidCallback? onOpenIncidentsPressed;
  final VoidCallback? onPatrolPressed;
  final VoidCallback? onViewAllPressed;
  final ValueChanged<SecurityIncidentEntity>? onIncidentPressed;
  final ValueChanged<int>? onShortcutPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SecurityHomeTopSheetWidget(
          staffName: staffName,
          roleName: roleName,
          postName: postName,
          openIncidentsCount: openIncidentsCount,
          patrolDoneCount: patrolDoneCount,
          patrolTotalCount: patrolTotalCount,
          onOpenIncidentsPressed: onOpenIncidentsPressed,
          onPatrolPressed: onPatrolPressed,
        ),
        Gap.h16,
        SecurityHomeShortcutsWidget(onShortcutPressed: onShortcutPressed),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SecurityHomeIncidentsSectionWidget(
                incidents: incidents,
                onViewAllPressed: onViewAllPressed,
                onIncidentPressed: onIncidentPressed,
              ),
              if (lateGuard case final guard?) ...[
                Gap.h12,
                SecurityHomeLateGuardCardWidget(
                    guard: guard, onCallPressed: onLateGuardCallPressed),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class SecurityHomeIncidentsSectionWidget extends StatelessWidget {
  const SecurityHomeIncidentsSectionWidget({
    super.key,
    required this.incidents,
    this.onViewAllPressed,
    this.onIncidentPressed,
  });

  final List<SecurityIncidentEntity> incidents;
  final VoidCallback? onViewAllPressed;
  final ValueChanged<SecurityIncidentEntity>? onIncidentPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: LocaleKeys.securityHomeNeedsDecision.tr(),
          linkLabel: LocaleKeys.commonViewAll.tr(),
          onLinkPressed: onViewAllPressed,
        ),
        for (var i = 0; i < incidents.length; i++) ...[
          if (i > 0) Gap.h12,
          AppActionCard(
            chipIcon: AppIcons.clock,
            chipLabel: LocaleKeys.commonSince
                .tr(namedArgs: {'time': formatClock(incidents[i].reportedAt)}),
            title: incidents[i].title,
            line: incidents[i].plateLetters == null
                ? LocaleKeys.securityIncidentsReportedBy
                    .tr(namedArgs: {'name': incidents[i].reporterName})
                : LocaleKeys.securityIncidentsReportedByPlate.tr(
                    namedArgs: {
                      'name': incidents[i].reporterName,
                      'plate': formatPlate(incidents[i].plateLetters!,
                          incidents[i].plateDigits ?? ''),
                    },
                  ),
            buttonLabel: LocaleKeys.securityHomeViewIncident.tr(),
            onPressed: onIncidentPressed == null
                ? null
                : () => onIncidentPressed!(incidents[i]),
          ),
        ],
      ],
    );
  }
}

class SecurityHomeLateGuardCardWidget extends StatelessWidget {
  const SecurityHomeLateGuardCardWidget(
      {super.key, required this.guard, this.onCallPressed});

  final SecurityLateGuardEntity guard;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return AppListRowCard(
      icon: AppIcons.userX,
      title:
          LocaleKeys.securityHomeLateTitle.tr(namedArgs: {'name': guard.name}),
      subtitle: LocaleKeys.securityHomeLateLine.tr(
        namedArgs: {
          'minutes': ltrIsolate('${guard.minutesLate}'),
          'post': guard.postName
        },
      ),
      trailing: AppSmallPillButton(
        label: LocaleKeys.commonCall.tr(),
        icon: AppIcons.phone,
        onPressed: onCallPressed ?? () {},
      ),
    );
  }
}

class SecurityHomeShortcutsWidget extends StatelessWidget {
  const SecurityHomeShortcutsWidget({super.key, this.onShortcutPressed});

  final ValueChanged<int>? onShortcutPressed;

  @override
  Widget build(BuildContext context) {
    final shortcuts = [
      (AppIcons.cctv, LocaleKeys.securityHomeCameras.tr()),
      (AppIcons.doorOpen, LocaleKeys.securityHomeGates.tr()),
      (AppIcons.repeat, LocaleKeys.securityHomeHandovers.tr()),
      (AppIcons.chartColumn, LocaleKeys.securityHomeReport.tr()),
    ];
    return AppShortcutChipRow(
      chips: [
        for (var i = 0; i < shortcuts.length; i++)
          AppShortcutChipData(
            icon: shortcuts[i].$1,
            label: shortcuts[i].$2,
            onTap:
                onShortcutPressed == null ? () {} : () => onShortcutPressed!(i),
          ),
      ],
    );
  }
}

class SecurityHomeTopSheetWidget extends StatelessWidget {
  const SecurityHomeTopSheetWidget({
    super.key,
    required this.staffName,
    required this.roleName,
    required this.postName,
    required this.openIncidentsCount,
    required this.patrolDoneCount,
    required this.patrolTotalCount,
    this.onOpenIncidentsPressed,
    this.onPatrolPressed,
  });

  final String staffName;
  final String roleName;
  final String postName;
  final int openIncidentsCount;
  final int patrolDoneCount;
  final int patrolTotalCount;
  final VoidCallback? onOpenIncidentsPressed;
  final VoidCallback? onPatrolPressed;

  @override
  Widget build(BuildContext context) {
    return AppTopSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppHomeHeader(
            letter: firstLetter(staffName),
            greeting: LocaleKeys.commonGoodMorning
                .tr(namedArgs: {'name': staffName.split(' ').first}),
            line: LocaleKeys.commonRoleLine
                .tr(namedArgs: {'role': roleName, 'post': postName}),
            hasUnreadNotifications: true,
            onNotificationsPressed: () {},
          ),
          Gap.h24,
          AppLimeTilePair(
            startTile: AppLimeTile(
              number: '$openIncidentsCount',
              label: LocaleKeys.securityHomeOpenIncidents.tr(),
              onTap: onOpenIncidentsPressed,
            ),
            endTile: AppLimeTile(
              number: LocaleKeys.commonProgress.tr(
                namedArgs: {
                  'done': ltrIsolate('$patrolDoneCount'),
                  'total': ltrIsolate('$patrolTotalCount')
                },
              ),
              label: LocaleKeys.securityHomeNightPatrol.tr(),
              onTap: onPatrolPressed,
            ),
          ),
        ],
      ),
    );
  }
}

class SecurityIncidentActionsWidget extends StatelessWidget {
  const SecurityIncidentActionsWidget({
    super.key,
    required this.reporterName,
    required this.reporterFirstName,
    this.onCallPressed,
    this.onCameraPressed,
    this.onClosePressed,
  });

  final String reporterName;
  final String reporterFirstName;
  final VoidCallback? onCallPressed;
  final VoidCallback? onCameraPressed;
  final VoidCallback? onClosePressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation:
          LocaleKeys.securityIncidentHint.tr(namedArgs: {'name': reporterName}),
      secondary: AppSecondaryButton(
        label: LocaleKeys.securityIncidentCallName
            .tr(namedArgs: {'name': reporterFirstName}),
        icon: AppIcons.phone,
        onPressed: onCallPressed,
      ),
      secondaryEnd: AppSecondaryButton(
        label: LocaleKeys.securityIncidentCameraRecording.tr(),
        icon: AppIcons.video,
        onPressed: onCameraPressed,
      ),
      primary: AppPrimaryButton(
        label: LocaleKeys.securityIncidentClose.tr(),
        icon: AppIcons.circleCheck,
        onPressed: onClosePressed,
      ),
    );
  }
}

class SecurityIncidentBody extends StatelessWidget {
  const SecurityIncidentBody(
      {super.key,
      required this.incident,
      required this.place,
      required this.photosLabel,
      this.statusLabel,
      this.description,
      this.extraLines = const []});

  final SecurityIncidentEntity incident;
  final String place;
  final String photosLabel;
  final String? statusLabel;
  final String? description;
  final List<AppInfoLineData> extraLines;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final time = formatClock(incident.reportedAt);
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStatusChip(
              icon: AppIcons.clock,
              label: statusLabel ??
                  LocaleKeys.securityIncidentOpenSince
                      .tr(namedArgs: {'time': time}),
            ),
            Gap.h12,
            Text(incident.title, style: AppTextStyles.title.tint(palette.text)),
            Gap.h4,
            Text(
              LocaleKeys.securityIncidentReportedAt
                  .tr(namedArgs: {'name': incident.reporterName, 'time': time}),
              style: AppTextStyles.secondary.tint(palette.textSecondary),
            ),
            if (description case final text? when text.trim().isNotEmpty) ...[
              Gap.h12,
              Text(text, style: AppTextStyles.body.tint(palette.text)),
            ],
            Gap.h16,
            AppInfoList(
              lines: [
                AppInfoLineData(
                    icon: AppIcons.mapPin,
                    label: LocaleKeys.securityIncidentPlace.tr(),
                    value: place),
                if (incident.plateLetters != null)
                  AppInfoLineData(
                    icon: AppIcons.rectangleHorizontal,
                    label: LocaleKeys.securityIncidentPlate.tr(),
                    value: formatPlate(
                        incident.plateLetters!, incident.plateDigits ?? ''),
                  ),
                AppInfoLineData(
                    icon: AppIcons.images,
                    label: LocaleKeys.securityIncidentPhotos.tr(),
                    value: photosLabel),
                ...extraLines,
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SecurityIncidentCloseSheetWidget extends StatelessWidget {
  const SecurityIncidentCloseSheetWidget(
      {super.key,
      this.onClosePressed,
      this.onCancelPressed,
      this.line,
      this.outcomes,
      this.onOutcomeSelected,
      this.noteController,
      this.isBusy = false});

  final VoidCallback? onClosePressed;
  final VoidCallback? onCancelPressed;
  final String? line;
  final List<String>? outcomes;
  final ValueChanged<int>? onOutcomeSelected;
  final TextEditingController? noteController;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.securityIncidentClose.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(line ?? LocaleKeys.securityIncidentCloseLine.tr(),
            style: AppTextStyles.secondary.tint(palette.textSecondary)),
        Gap.h16,
        AppSelectableChipWrap(
          isOutlined: true,
          labels: outcomes ??
              [
                LocaleKeys.securityIncidentOutcomeTowed.tr(),
                LocaleKeys.securityIncidentOutcomeOwner.tr(),
                LocaleKeys.securityIncidentOutcomeFalse.tr(),
              ],
          onSelected: onOutcomeSelected,
        ),
        Gap.h16,
        AppNoteField(
          label: LocaleKeys.securityIncidentNote.tr(),
          hint: LocaleKeys.securityIncidentNoteHint.tr(),
          controller: noteController,
          isOnCard: true,
        ),
        Gap.h20,
        AppPrimaryButton(
          label: LocaleKeys.securityIncidentClose.tr(),
          icon: AppIcons.circleCheck,
          isLoading: isBusy,
          onPressed: onClosePressed,
        ),
        Gap.h8,
        AppSecondaryButton(
            label: LocaleKeys.commonCancel.tr(),
            isOnCard: true,
            onPressed: onCancelPressed),
      ],
    );
  }
}

class SecurityIncidentsBody extends StatelessWidget {
  const SecurityIncidentsBody({
    super.key,
    required this.filters,
    required this.incidents,
    this.onNewIncidentPressed,
    this.onIncidentPressed,
    this.selectedIndex = 0,
    this.onFilterSelected,
  });

  final List<String> filters;
  final List<SecurityIncidentEntity> incidents;
  final VoidCallback? onNewIncidentPressed;
  final ValueChanged<SecurityIncidentEntity>? onIncidentPressed;
  final int selectedIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.securityIncidentsTitle.tr(),
          subtitle: LocaleKeys.securityIncidentsSubtitle.tr(),
          trailingAction: AppRoundIconButton(
            icon: AppIcons.plus,
            semanticLabel: LocaleKeys.securityIncidentsNewIncident.tr(),
            isFilled: true,
            onPressed: onNewIncidentPressed,
          ),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSelectableSegmentedControl(
                  labels: filters,
                  initialIndex: selectedIndex,
                  onSelected: onFilterSelected),
              Gap.h16,
              SecurityIncidentsListWidget(
                  incidents: incidents, onIncidentPressed: onIncidentPressed),
            ],
          ),
        ),
      ],
    );
  }
}

class SecurityIncidentsListWidget extends StatelessWidget {
  const SecurityIncidentsListWidget(
      {super.key, required this.incidents, this.onIncidentPressed});

  final List<SecurityIncidentEntity> incidents;
  final ValueChanged<SecurityIncidentEntity>? onIncidentPressed;

  @override
  Widget build(BuildContext context) {
    return AppSpacedColumn(
      children: [
        for (final incident in incidents)
          AppListRowCard(
            icon: incident.icon,
            title: incident.title,
            subtitle: LocaleKeys.securityIncidentsReportedBy
                .tr(namedArgs: {'name': incident.reporterName}),
            trailing:
                AppRowTimeTrailing(time: formatClock(incident.reportedAt)),
            onTap: onIncidentPressed == null
                ? null
                : () => onIncidentPressed!(incident),
          ),
      ],
    );
  }
}

class SecurityNewIncidentBody extends StatelessWidget {
  const SecurityNewIncidentBody({
    super.key,
    required this.types,
    required this.presets,
    required this.duplicateLine,
    required this.initialPlace,
    this.onViewDuplicatePressed,
    this.onTypeSelected,
    this.onPresetSelected,
    this.placeController,
    this.onPlacePressed,
    this.detailsController,
    this.showDuplicateNotice = true,
    this.photos = const [],
    this.onAttachPhotoPressed,
    this.onRemovePhoto,
    this.initialNotify = false,
    this.onNotifyChanged,
  });

  final List<String> types;
  final List<String> presets;
  final String duplicateLine;
  final String initialPlace;
  final VoidCallback? onViewDuplicatePressed;
  final ValueChanged<int>? onTypeSelected;
  final ValueChanged<int>? onPresetSelected;
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;
  final TextEditingController? detailsController;
  final bool showDuplicateNotice;
  final List<Uint8List> photos;
  final VoidCallback? onAttachPhotoPressed;
  final ValueChanged<int>? onRemovePhoto;
  final bool initialNotify;
  final ValueChanged<bool>? onNotifyChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SecurityNewIncidentChipsFieldWidget(
            label: LocaleKeys.securityNewIncidentType.tr(),
            options: types,
            onSelected: onTypeSelected),
        if (presets.isNotEmpty) ...[
          Gap.h16,
          SecurityNewIncidentChipsFieldWidget(
              label: LocaleKeys.securityNewIncidentWhatHappened.tr(),
              options: presets,
              onSelected: onPresetSelected),
        ],
        Gap.h16,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDuplicateNotice) ...[
                AppDarkNoticeRow(
                  icon: AppIcons.copy,
                  title: LocaleKeys.securityNewIncidentDuplicateTitle.tr(),
                  line: duplicateLine,
                  actionLabel: LocaleKeys.commonView.tr(),
                  onActionPressed: onViewDuplicatePressed,
                ),
                Gap.h12,
              ],
              SecurityNewIncidentDetailsCardWidget(
                initialPlace: initialPlace,
                placeController: placeController,
                onPlacePressed: onPlacePressed,
                detailsController: detailsController,
                photos: photos,
                onAttachPhotoPressed: onAttachPhotoPressed,
                onRemovePhoto: onRemovePhoto,
                initialNotify: initialNotify,
                onNotifyChanged: onNotifyChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class SecurityNewIncidentChipsFieldWidget extends StatelessWidget {
  const SecurityNewIncidentChipsFieldWidget(
      {super.key, required this.label, required this.options, this.onSelected});

  final String label;
  final List<String> options;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Text(label,
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
        ),
        Gap.h8,
        AppSelectableFilterChipRow(labels: options, onSelected: onSelected),
      ],
    );
  }
}

class SecurityNewIncidentDetailsCardWidget extends StatelessWidget {
  const SecurityNewIncidentDetailsCardWidget({
    super.key,
    required this.initialPlace,
    this.placeController,
    this.onPlacePressed,
    this.detailsController,
    this.onAttachPhotoPressed,
    this.photos = const [],
    this.maxPhotos = 3,
    this.onRemovePhoto,
    this.initialNotify = false,
    this.onNotifyChanged,
  });

  final String initialPlace;
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;
  final TextEditingController? detailsController;
  final VoidCallback? onAttachPhotoPressed;
  final List<Uint8List> photos;
  final int maxPhotos;
  final ValueChanged<int>? onRemovePhoto;
  final bool initialNotify;
  final ValueChanged<bool>? onNotifyChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: LocaleKeys.securityNewIncidentPlace.tr(),
            icon: AppIcons.mapPin,
            controller: placeController,
            initialValue: placeController == null ? initialPlace : null,
            hint: LocaleKeys.securityNewIncidentPlaceHint.tr(),
            isReadOnly: onPlacePressed != null,
            onTap: onPlacePressed,
          ),
          Gap.h16,
          AppNoteField(
            label: LocaleKeys.securityNewIncidentDetails.tr(),
            hint: LocaleKeys.securityNewIncidentDetailsHint.tr(),
            controller: detailsController,
            isOnCard: true,
          ),
          if (photos.isNotEmpty) ...[
            Gap.h16,
            AppPhotoThumbs(
              photos: photos,
              onRemovePressed: onRemovePhoto,
              removeLabel: LocaleKeys.gateReportRemovePhoto.tr(),
            ),
          ],
          if (photos.length < maxPhotos) ...[
            Gap.h16,
            AppSecondaryButton(
              label: photos.isEmpty
                  ? LocaleKeys.securityNewIncidentAttachPhoto.tr()
                  : LocaleKeys.gateReportAttachAnother.tr(),
              icon: AppIcons.camera,
              isOnCard: true,
              height: AppSizes.cardButton,
              onPressed: onAttachPhotoPressed ?? () {},
            ),
          ],
          Gap.h8,
          AppSelectableToggleRow(
            title: LocaleKeys.securityNewIncidentNotifyManagement.tr(),
            line: LocaleKeys.securityNewIncidentNotifyManagementLine.tr(),
            initialValue: initialNotify,
            onChanged: onNotifyChanged,
          ),
        ],
      ),
    );
  }
}

class SecurityPatrolBody extends StatelessWidget {
  const SecurityPatrolBody({
    super.key,
    required this.isMapView,
    required this.guardName,
    required this.startedAt,
    required this.points,
    required this.buildings,
    this.onViewChanged,
  });

  final bool isMapView;
  final String guardName;
  final String startedAt;
  final List<SecurityPatrolPointEntity> points;
  final List<AppRouteMapBuildingData> buildings;
  final ValueChanged<int>? onViewChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSegmentedControl(
            labels: [
              LocaleKeys.securityPatrolList.tr(),
              LocaleKeys.securityPatrolMap.tr()
            ],
            selectedIndex: isMapView ? 1 : 0,
            onSelected: onViewChanged,
          ),
          Gap.h16,
          isMapView
              ? SecurityPatrolMapViewWidget(
                  points: points, buildings: buildings)
              : SecurityPatrolListViewWidget(
                  guardName: guardName, startedAt: startedAt, points: points),
        ],
      ),
    );
  }
}

class SecurityPatrolLegendWidget extends StatelessWidget {
  const SecurityPatrolLegendWidget({super.key, required this.points});

  final List<SecurityPatrolPointEntity> points;

  @override
  Widget build(BuildContext context) {
    final doneCount =
        points.where((point) => point.state == AppRoutePointState.done).length;
    final remainingCount = points
        .where((point) => point.state == AppRoutePointState.remaining)
        .length;
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        AppLegendChip(
          marker: AppRoutePointMarker(
              state: AppRoutePointState.done, size: AppSizes.legendMarker),
          label: LocaleKeys.securityPatrolLegendDone
              .tr(namedArgs: {'count': ltrIsolate('$doneCount')}),
        ),
        AppLegendChip(
          marker: AppRoutePointMarker(
              state: AppRoutePointState.next, size: AppSizes.legendMarker),
          label: LocaleKeys.securityPatrolNext.tr(),
        ),
        AppLegendChip(
          marker: AppRoutePointMarker(
              state: AppRoutePointState.remaining,
              size: AppSizes.legendMarker,
              isOnCard: false),
          label: LocaleKeys.securityPatrolLegendRemaining
              .tr(namedArgs: {'count': ltrIsolate('$remainingCount')}),
        ),
      ],
    );
  }
}

class SecurityPatrolListViewWidget extends StatelessWidget {
  const SecurityPatrolListViewWidget({
    super.key,
    required this.guardName,
    required this.startedAt,
    required this.points,
  });

  final String guardName;
  final String startedAt;
  final List<SecurityPatrolPointEntity> points;

  @override
  Widget build(BuildContext context) {
    final doneCount =
        points.where((point) => point.state == AppRoutePointState.done).length;
    final nextPoint = points.firstWhere(
      (point) => point.state == AppRoutePointState.next,
      orElse: () => points.last,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SecurityPatrolSummaryCardWidget(
          guardName: guardName,
          doneCount: doneCount,
          totalCount: points.length,
          startedAt: startedAt,
          nextPointName: nextPoint.place,
        ),
        Gap.h12,
        AppSpacedColumn(children: [
          for (final point in points) SecurityPatrolPointRowWidget(point: point)
        ]),
      ],
    );
  }
}

class SecurityPatrolMapViewWidget extends StatelessWidget {
  const SecurityPatrolMapViewWidget(
      {super.key, required this.points, required this.buildings});

  final List<SecurityPatrolPointEntity> points;
  final List<AppRouteMapBuildingData> buildings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppRouteMap(
          buildings: buildings,
          points: [
            for (final point in points)
              AppRouteMapPointData(
                  number: point.number,
                  position: point.mapPosition,
                  state: point.state),
          ],
        ),
        Gap.h12,
        SecurityPatrolLegendWidget(points: points),
      ],
    );
  }
}

class SecurityPatrolPointRowWidget extends StatelessWidget {
  const SecurityPatrolPointRowWidget({super.key, required this.point});

  final SecurityPatrolPointEntity point;

  @override
  Widget build(BuildContext context) {
    return AppListRowCard(
      leading: AppRoutePointMarker(
          state: point.state, number: point.number, size: AppSizes.avatar),
      title: point.place,
      subtitle: point.checkFor,
      showsChevron: false,
      trailing: switch (point.state) {
        AppRoutePointState.done =>
          AppRowTimeTrailing(time: formatClock(point.time ?? '')),
        AppRoutePointState.next =>
          AppInkChip(label: LocaleKeys.securityPatrolNext.tr()),
        AppRoutePointState.remaining => null,
      },
    );
  }
}

class SecurityPatrolSummaryCardWidget extends StatelessWidget {
  const SecurityPatrolSummaryCardWidget({
    super.key,
    required this.guardName,
    required this.doneCount,
    required this.totalCount,
    required this.startedAt,
    required this.nextPointName,
  });

  final String guardName;
  final int doneCount;
  final int totalCount;
  final String startedAt;
  final String nextPointName;

  @override
  Widget build(BuildContext context) {
    return AppDarkCard(
      child: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStatusChip(icon: AppIcons.user, label: guardName),
            Gap.h12,
            Text(
              LocaleKeys.securityPatrolPoints.tr(
                namedArgs: {
                  'done': ltrIsolate('$doneCount'),
                  'total': ltrIsolate('$totalCount')
                },
              ),
              style: AppTextStyles.bigNumber.tint(context.palette.text),
            ),
            Gap.h4,
            Text(
              LocaleKeys.securityPatrolProgressLine.tr(namedArgs: {
                'time': formatClock(startedAt),
                'name': nextPointName
              }),
              style: AppTextStyles.body.tint(context.palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class SecurityPatrolsBody extends StatelessWidget {
  const SecurityPatrolsBody(
      {super.key,
      required this.current,
      required this.today,
      this.onPatrolPressed});

  final SecurityPatrolEntity current;
  final List<SecurityPatrolEntity> today;
  final ValueChanged<SecurityPatrolEntity>? onPatrolPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.securityPatrolsTitle.tr(),
            subtitle: LocaleKeys.securityPatrolsSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDarkNoticeRow(
                icon: AppIcons.nfc,
                title: LocaleKeys.securityPatrolsHowTitle.tr(),
                line: LocaleKeys.securityPatrolsHowLine.tr(),
              ),
              AppSectionHeader(title: LocaleKeys.securityPatrolsNow.tr()),
              SecurityPatrolsListWidget(
                  patrols: [current], onPatrolPressed: onPatrolPressed),
              AppSectionHeader(title: LocaleKeys.commonToday.tr()),
              SecurityPatrolsListWidget(
                  patrols: today, onPatrolPressed: onPatrolPressed),
            ],
          ),
        ),
      ],
    );
  }
}

class SecurityPatrolsListWidget extends StatelessWidget {
  const SecurityPatrolsListWidget(
      {super.key, required this.patrols, this.onPatrolPressed});

  final List<SecurityPatrolEntity> patrols;
  final ValueChanged<SecurityPatrolEntity>? onPatrolPressed;

  @override
  Widget build(BuildContext context) {
    return AppSpacedColumn(
      children: [
        for (final patrol in patrols)
          AppListRowCard(
            icon: patrol.icon,
            title: patrol.title,
            subtitle: patrol.line,
            trailing: patrol.progressLabel != null
                ? AppInkChip(label: patrol.progressLabel!)
                : AppRowTimeTrailing(time: formatClock(patrol.time ?? '')),
            onTap:
                onPatrolPressed == null ? null : () => onPatrolPressed!(patrol),
          ),
      ],
    );
  }
}

class SecurityRecordingBody extends StatelessWidget {
  const SecurityRecordingBody({
    super.key,
    required this.cameraName,
    required this.fromTime,
    required this.toTime,
    required this.incidents,
  });

  final String cameraName;
  final String fromTime;
  final String toTime;
  final List<AppChoiceData> incidents;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SecurityRecordingPeriodCardWidget(
              cameraName: cameraName, fromTime: fromTime, toTime: toTime),
          AppSectionHeader(
              title: LocaleKeys.securityRecordingLinkedIncident.tr()),
          AppChoiceList(choices: incidents),
        ],
      ),
    );
  }
}

class SecurityRecordingPeriodCardWidget extends StatelessWidget {
  const SecurityRecordingPeriodCardWidget({
    super.key,
    required this.cameraName,
    required this.fromTime,
    required this.toTime,
  });

  final String cameraName;
  final String fromTime;
  final String toTime;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(icon: AppIcons.cctv, label: cameraName),
          Gap.h16,
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: LocaleKeys.securityRecordingFrom.tr(),
                  icon: AppIcons.clock,
                  initialValue: fromTime,
                  keyboardType: TextInputType.datetime,
                  isLeftToRight: true,
                ),
              ),
              Gap.w8,
              Expanded(
                child: AppTextField(
                  label: LocaleKeys.securityRecordingTo.tr(),
                  icon: AppIcons.clock,
                  initialValue: toTime,
                  keyboardType: TextInputType.datetime,
                  isLeftToRight: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SecurityReportBody extends StatelessWidget {
  const SecurityReportBody(
      {super.key,
      required this.periods,
      required this.bars,
      required this.facts,
      this.selectedIndex = 0,
      this.onPeriodSelected});

  final List<String> periods;
  final List<AppBarChartBarData> bars;
  final List<AppFactData> facts;
  final int selectedIndex;
  final ValueChanged<int>? onPeriodSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSelectableSegmentedControl(
              labels: periods,
              initialIndex: selectedIndex,
              onSelected: onPeriodSelected),
          Gap.h16,
          AppBarChart(
              title: LocaleKeys.securityReportEntriesByHour.tr(), bars: bars),
          Gap.h12,
          AppCard(child: AppFactList(facts: facts)),
        ],
      ),
    );
  }
}

class SecurityListMapScopeWidget extends StatefulWidget {
  const SecurityListMapScopeWidget({
    super.key,
    required this.builder,
    this.initialMapView = false,
  });

  final Widget Function(
          BuildContext context, bool isMapView, ValueChanged<int> onViewChanged)
      builder;
  final bool initialMapView;

  @override
  State<SecurityListMapScopeWidget> createState() =>
      _SecurityListMapScopeWidgetState();
}

class _SecurityListMapScopeWidgetState
    extends State<SecurityListMapScopeWidget> {
  late bool _isMapView = widget.initialMapView;

  void _changeView(int index) => setState(() => _isMapView = index == 1);

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _isMapView, _changeView);
}
