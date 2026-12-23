import 'dart:async';
import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fpdart/fpdart.dart' show Left, Right;
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/constants/app_constants.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/errors/failure_message.dart';
import 'package:kmpndi_staff/core/errors/failures.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/helpers/phone_call.dart';
import 'package:kmpndi_staff/core/helpers/pick_photo.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/network/edge_function_client.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/network/storage_files.dart';
import 'package:kmpndi_staff/core/presentation/load_cubit.dart';
import 'package:kmpndi_staff/core/presentation/load_state.dart';
import 'package:kmpndi_staff/core/presentation/selection_cubit.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/roles/staff_role.dart';
import 'package:kmpndi_staff/core/router/app_routes.dart';
import 'package:kmpndi_staff/core/theme/app_colors.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_search.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_backend_action.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_card_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_data.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_list.dart';
import 'package:kmpndi_staff/core/widgets/app_countdown_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_dark_card.dart';
import 'package:kmpndi_staff/core/widgets/app_filter_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_flashlight_button.dart';
import 'package:kmpndi_staff/core/widgets/app_floating_sheet_frame.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_icon_circle.dart';
import 'package:kmpndi_staff/core/widgets/app_icon_label.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_info_list.dart';
import 'package:kmpndi_staff/core/widgets/app_letter_avatar.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_loading_spinner.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_note_field.dart';
import 'package:kmpndi_staff/core/widgets/app_notice_card.dart';
import 'package:kmpndi_staff/core/widgets/app_notice_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_notification_card.dart';
import 'package:kmpndi_staff/core/widgets/app_notification_data.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_plate_field.dart';
import 'package:kmpndi_staff/core/widgets/app_pressable.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_qr_camera.dart';
import 'package:kmpndi_staff/core/widgets/app_result_hero.dart';
import 'package:kmpndi_staff/core/widgets/app_round_icon_button.dart';
import 'package:kmpndi_staff/core/widgets/app_row_time_trailing.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_scan_viewfinder.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_segmented_control.dart';
import 'package:kmpndi_staff/core/widgets/app_sheet_action_row.dart';
import 'package:kmpndi_staff/core/widgets/app_sheet_list_row.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_step_data.dart';
import 'package:kmpndi_staff/core/widgets/app_summary_card.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_takeover_hero.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_text_link.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/core/widgets/app_waiting_hero.dart';
import 'package:kmpndi_staff/features/auth/presentation/cubit/staff_session_cubit.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/help/presentation/screens/help_screen.dart';
import 'package:kmpndi_staff/features/notifications/domain/entities/staff_notification_entity.dart';
import 'package:kmpndi_staff/features/notifications/domain/usecases/get_my_notifications.dart';
import 'package:kmpndi_staff/features/notifications/domain/usecases/get_unread_notification_count.dart';
import 'package:kmpndi_staff/features/notifications/domain/usecases/mark_all_notifications_read.dart';
import 'package:kmpndi_staff/features/notifications/domain/usecases/mark_notifications_read.dart';
import 'package:kmpndi_staff/features/shift/presentation/cubit/my_shift_cubit.dart';
import 'package:kmpndi_staff/features/shift/presentation/cubit/my_shift_state.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';

/// Everything the Gate feature needs, created on first use.
void registerGateFeature() {
  serviceLocator
    ..registerLazySingleton<GateRemoteDataSource>(
      () => GateRemoteDataSourceImpl(
          serviceLocator<RpcClient>(),
          serviceLocator<EdgeFunctionClient>(),
          serviceLocator<StorageFiles>()),
    )
    ..registerLazySingleton<GateRepository>(
      () => GateRepositoryImpl(serviceLocator<GateRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => ScanPassToken(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => CheckPassCode(serviceLocator<GateRepository>()))
    ..registerLazySingleton(() => CheckPlate(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => AdmitScannedEntry(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => RefuseScannedEntry(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetExpectedArrivals(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetInsideNow(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetInsideNowCounts(serviceLocator<GateRepository>()))
    ..registerLazySingleton(() => GetGateLog(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => SearchResidents(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => RequestWalkin(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetPendingWalkins(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetRecentWalkinVisitors(serviceLocator<GateRepository>()))
    ..registerLazySingleton(() => AdmitWalkin(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => CancelWalkin(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => LogWalkinNoAnswer(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetRecentPlates(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetActiveEmergency(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => AcknowledgeEmergency(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => LogEmergencyVehicle(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => ConfirmSosGateOpened(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => ReportIncident(serviceLocator<GateRepository>()))
    ..registerLazySingleton(() => StartPatrol(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => ScanPatrolPoint(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => GetExpectedCouriers(serviceLocator<GateRepository>()))
    ..registerLazySingleton(
        () => RecordCourierExit(serviceLocator<GateRepository>()));
}

enum GateAlertKind {
  ambulance('ambulance'),
  lockdown('lockdown');

  const GateAlertKind(this.pathValue);

  final String pathValue;

  static GateAlertKind fromPath(String? value) =>
      GateAlertKind.values.firstWhere((kind) => kind.pathValue == value,
          orElse: () => GateAlertKind.ambulance);
}

class GateArrivalEntity {
  const GateArrivalEntity({
    required this.kind,
    required this.heroLine,
    required this.facts,
    required this.explanation,
    required this.residentName,
  });

  final GateArrivalKind kind;
  final String heroLine;
  final List<GateFactEntity> facts;
  final String explanation;
  final String residentName;
}

enum GateArrivalKind {
  rideOnTime('ride'),
  rideOutsideWindow('ride-late'),
  truck('truck'),
  delivery('delivery');

  const GateArrivalKind(this.pathValue);

  final String pathValue;

  bool get isAllowed => this != rideOutsideWindow;

  static GateArrivalKind fromPath(String? value) =>
      GateArrivalKind.values.firstWhere((kind) => kind.pathValue == value,
          orElse: () => GateArrivalKind.rideOnTime);
}

class GateExpectedCourierEntity extends Equatable {
  const GateExpectedCourierEntity({
    required this.courierId,
    required this.courierName,
    this.photoPath,
    this.shopId,
    this.shopName,
    this.deliveriesCount = 0,
    this.windowEndsAt,
  });

  final String courierId;
  final String courierName;
  final String? photoPath;
  final String? shopId;
  final String? shopName;
  final int deliveriesCount;
  final DateTime? windowEndsAt;

  @override
  List<Object?> get props => [
        courierId,
        courierName,
        photoPath,
        shopId,
        shopName,
        deliveriesCount,
        windowEndsAt,
      ];
}

class GateCourierExitResultEntity extends Equatable {
  const GateCourierExitResultEntity({
    required this.gateEventId,
    required this.courierId,
    this.closedPermits = 0,
    this.openPermits = 0,
    this.duplicate = false,
  });

  final String gateEventId;
  final String courierId;
  final int closedPermits;
  final int openPermits;
  final bool duplicate;

  @override
  List<Object?> get props => [
        gateEventId,
        courierId,
        closedPermits,
        openPermits,
        duplicate,
      ];
}

class GateDemoEventEntity {
  const GateDemoEventEntity({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class GateDemoPassEntity {
  const GateDemoPassEntity(
      {required this.letter,
      required this.name,
      required this.line,
      required this.status});

  final String letter;
  final String name;
  final String line;
  final GateScanStatus status;
}

/// A row of `expected_arrivals`: a pass whose window starts or is open soon.
class GateExpectedPassEntity extends Equatable {
  const GateExpectedPassEntity({
    required this.passId,
    required this.kind,
    this.code,
    this.unitName,
    this.visitorName,
    this.provider,
    this.noteToGuard,
    this.plateLetters,
    this.plateDigits,
    this.vehicleModel,
    this.windowStartsAt,
    this.windowEndsAt,
    this.expectedAt,
    this.isTruck = false,
  });

  final String passId;

  /// guest, worker, delivery, visitor_vehicle, ride…
  final String kind;
  final String? code;
  final String? unitName;
  final String? visitorName;
  final String? provider;
  final String? noteToGuard;
  final String? plateLetters;
  final String? plateDigits;
  final String? vehicleModel;
  final DateTime? windowStartsAt;
  final DateTime? windowEndsAt;
  final DateTime? expectedAt;
  final bool isTruck;

  @override
  List<Object?> get props => [passId, kind, code, expectedAt, isTruck];
}

class GateFactEntity {
  const GateFactEntity(
      {required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;
}

enum GateHomeMode {
  normal('normal'),
  onBreak('break'),
  offline('offline');

  const GateHomeMode(this.queryValue);

  final String queryValue;

  static GateHomeMode fromQuery(String? value) =>
      GateHomeMode.values.firstWhere((mode) => mode.queryValue == value,
          orElse: () => GateHomeMode.normal);
}

/// The incident types `report_incident` accepts (`p_type_code`).
enum GateIncidentType {
  parking('parking'),
  suspiciousPerson('suspicious_person'),
  damage('damage'),
  noise('noise'),
  fireRisk('fire_risk'),
  otherProblem('other_problem'),
  vehicleReport('vehicle_report');

  const GateIncidentType(this.code);

  final String code;
}

/// `inside_now_counts`: totals for the board's header and chips.
class GateInsideCountsEntity extends Equatable {
  const GateInsideCountsEntity({
    this.visitors = 0,
    this.workers = 0,
    this.cars = 0,
    this.deliveries = 0,
    this.late = 0,
  });

  final int visitors;
  final int workers;
  final int cars;
  final int deliveries;

  /// Visitors past their time.
  final int late;

  int get total => visitors + workers + cars + deliveries;

  @override
  List<Object?> get props => [visitors, workers, cars, deliveries, late];
}

/// Categories of `inside_now`.
enum GateInsideCategory {
  visitors('visitors'),
  workers('workers'),
  cars('cars'),
  deliveries('deliveries');

  const GateInsideCategory(this.code);

  final String code;

  static GateInsideCategory fromCode(String? value) =>
      GateInsideCategory.values.firstWhere((category) => category.code == value,
          orElse: () => GateInsideCategory.visitors);
}

/// A row of `inside_now`: someone counted as inside the compound now.
class GateInsideEntryEntity extends Equatable {
  const GateInsideEntryEntity({
    required this.category,
    required this.label,
    this.passId,
    this.enteredAt,
    this.isLate = false,
  });

  final GateInsideCategory category;
  final String label;
  final String? passId;
  final DateTime? enteredAt;
  final bool isLate;

  @override
  List<Object?> get props => [category, label, passId, enteredAt, isLate];
}

/// The filters of `gate_log` (null = everything).
enum GateLogFilter {
  entries('entries'),
  refusals('refusals'),
  manual('manual');

  const GateLogFilter(this.code);

  final String code;
}

/// A row of `gate_log`.
class GateLogEventEntity extends Equatable {
  const GateLogEventEntity({
    required this.eventId,
    required this.occurredAt,
    required this.kind,
    this.method,
    this.label,
    this.unitId,
    this.unitName,
    this.reasonCode,
    this.officerName,
    this.isOffline = false,
    this.note,
  });

  final String eventId;
  final DateTime occurredAt;

  /// entry, refusal, exit…
  final String kind;

  /// qr, code, plate, walkin, emergency_vehicle…
  final String? method;
  final String? label;
  final int? unitId;
  final String? unitName;
  final String? reasonCode;
  final String? officerName;
  final bool isOffline;
  final String? note;

  bool get isRefusal => kind.contains('refus');
  bool get isManual =>
      method == 'code' || method == 'manual' || method == 'walkin';

  @override
  List<Object?> get props => [eventId, occurredAt, kind, method, label];
}

class GateNotificationEntity {
  const GateNotificationEntity({
    this.id,
    required this.icon,
    required this.title,
    required this.line,
    required this.time,
    this.isUnread = false,
  });

  final String? id;
  final IconData icon;
  final String title;
  final String line;
  final String time;
  final bool isUnread;
}

class GateNotificationSectionEntity {
  const GateNotificationSectionEntity(
      {required this.title, required this.items, this.linkLabel});

  final String title;
  final List<GateNotificationEntity> items;
  final String? linkLabel;
}

class GatePatrolPointEntity {
  const GatePatrolPointEntity({
    required this.number,
    required this.name,
    required this.checkFor,
    this.distanceMeters,
    this.nextPointName,
    required this.doneCount,
    required this.totalCount,
  });

  final int number;
  final String name;
  final String checkFor;

  /// Not known with a backend (`my_patrol` has no distance).
  final int? distanceMeters;

  /// The point after this one, when known.
  final String? nextPointName;
  final int doneCount;
  final int totalCount;
}

/// A patrol run in progress (`my_patrol`): how many points are done and the
/// next one to walk to.
class GatePatrolProgressEntity extends Equatable {
  const GatePatrolProgressEntity({
    required this.runId,
    required this.doneCount,
    required this.totalCount,
    this.nextPointName,
    this.nextPointCheck,
  });

  final String runId;
  final int doneCount;
  final int totalCount;

  /// Null once every point of the route was scanned.
  final String? nextPointName;
  final String? nextPointCheck;

  bool get isFinished => nextPointName == null;

  @override
  List<Object?> get props =>
      [runId, doneCount, totalCount, nextPointName, nextPointCheck];
}

/// What the guard found at a patrol point (`scan_patrol_point.p_result`).
enum GatePatrolResult {
  ok('ok'),
  problem('problem'),
  tagMissing('tag_missing');

  const GatePatrolResult(this.code);

  final String code;
}

class GatePlateEntity {
  const GatePlateEntity({required this.letters, required this.digits});

  final String letters;
  final String digits;
}

enum GatePlateResult {
  registered('registered'),
  unknown('unknown');

  const GatePlateResult(this.pathValue);

  final String pathValue;

  static GatePlateResult fromPath(String? value) =>
      GatePlateResult.values.firstWhere((result) => result.pathValue == value,
          orElse: () => GatePlateResult.unknown);
}

enum GateResidentAnswer {
  approved('approved'),
  refused('refused'),
  noAnswer('no-answer');

  const GateResidentAnswer(this.pathValue);

  final String pathValue;

  static GateResidentAnswer fromPath(String? value) => GateResidentAnswer.values
      .firstWhere((answer) => answer.pathValue == value,
          orElse: () => GateResidentAnswer.noAnswer);
}

class GateResidentEntity {
  const GateResidentEntity(
      {required this.letter, required this.name, required this.line});

  final String letter;
  final String name;
  final String line;
}

/// A person linked to a unit in `search_residents` (household member or
/// someone holding an active pass).
class GateLinkedPersonEntity extends Equatable {
  const GateLinkedPersonEntity({required this.name, this.line});

  final String name;
  final String? line;

  @override
  List<Object?> get props => [name, line];
}

/// A row of `search_residents`.
class GateResidentMatchEntity extends Equatable {
  const GateResidentMatchEntity({
    required this.profileId,
    required this.name,
    required this.unitId,
    this.unitName,
    this.role,
    this.isPrimary = false,
    this.maskedPhone,
    this.household = const [],
    this.passHolders = const [],
  });

  final int profileId;
  final String name;
  final int unitId;
  final String? unitName;

  /// owner, tenant, family_adult…
  final String? role;
  final bool isPrimary;

  /// Masked unless the officer has residents.records.view.
  final String? maskedPhone;
  final List<GateLinkedPersonEntity> household;
  final List<GateLinkedPersonEntity> passHolders;

  @override
  List<Object?> get props => [profileId, unitId, name, unitName, role];
}

/// What the server decided for a scanned QR, a typed code or a plate.
enum GateScanDecision {
  /// A resident: the entry was logged already, nothing to tap.
  residentLogged('resident_logged'),

  /// A valid pass: the guard taps «السماح بالدخول» or refuses with a reason.
  valid('valid'),

  /// The guard must decide (for example a pass that needs an ID check).
  needsDecision('needs_decision'),

  /// Not allowed: the guard logs the refusal.
  refused('refused');

  const GateScanDecision(this.code);

  final String code;

  bool get canBeAdmitted => this == valid || this == needsDecision;

  static GateScanDecision fromCode(String? value) => switch (value) {
        'resident_logged' || 'resident' => residentLogged,
        'valid' || 'allowed' || 'ok' => valid,
        'needs_decision' => needsDecision,
        _ => refused,
      };
}

/// The answer to a scan (`gate-scan` /scan, /code or /plate). The scan id
/// is the one the app made; admit or refuse use it within 10 minutes.
class GateScanOutcomeEntity extends Equatable {
  const GateScanOutcomeEntity({
    required this.scanId,
    required this.decision,
    this.reasonCode,
    this.passKind,
    this.personName,
    this.unitName,
    this.hostName,
    this.windowStartsAt,
    this.windowEndsAt,
    this.validUntil,
    this.parkingBay,
    this.otherCarsToday = const [],
    this.workDays,
    this.workHours,
    this.emergencyKind,
    this.emergencyDeclaredAt,
    this.emergencyDeclaredBy,
  });

  final String scanId;
  final GateScanDecision decision;

  /// Why it was refused, e.g. `expired`, `used`, `not_started`,
  /// `services_restricted`, `compound_lockdown`, `unknown_plate`.
  final String? reasonCode;

  /// guest, worker, delivery, visitor_vehicle, ride, truck, resident…
  final String? passKind;
  final String? personName;
  final String? unitName;
  final String? hostName;
  final DateTime? windowStartsAt;
  final DateTime? windowEndsAt;
  final DateTime? validUntil;
  final String? parkingBay;
  final List<String> otherCarsToday;
  final String? workDays;
  final String? workHours;
  final String? emergencyKind;
  final DateTime? emergencyDeclaredAt;
  final String? emergencyDeclaredBy;

  bool get isLockdown => reasonCode == 'compound_lockdown';
  bool get isWorker => passKind == 'worker';

  @override
  List<Object?> get props => [
        scanId,
        decision,
        reasonCode,
        passKind,
        personName,
        unitName,
        hostName,
        windowStartsAt,
        windowEndsAt,
        validUntil,
        parkingBay,
        otherCarsToday,
        workDays,
        workHours,
        emergencyKind,
        emergencyDeclaredAt,
        emergencyDeclaredBy,
      ];
}

class GateScanResultEntity {
  const GateScanResultEntity({
    required this.status,
    required this.reason,
    required this.facts,
    this.personLetter,
    this.personName,
    this.personLine,
    this.residentName,
  });

  final GateScanStatus status;
  final String reason;
  final List<GateFactEntity> facts;
  final String? personLetter;
  final String? personName;
  final String? personLine;
  final String? residentName;

  bool get isAllowed => status.isAllowed;
}

enum GateScanStatus {
  allowed('allowed'),
  refused('refused'),
  worker('worker'),
  resident('resident'),
  lockdown('lockdown');

  const GateScanStatus(this.pathValue);

  final String pathValue;

  bool get isAllowed => this == allowed || this == worker || this == resident;

  static GateScanStatus fromPath(String? value) =>
      GateScanStatus.values.firstWhere((status) => status.pathValue == value,
          orElse: () => GateScanStatus.allowed);
}

class GateSearchSectionEntity {
  const GateSearchSectionEntity({required this.title, required this.people});

  final String title;
  final List<GateResidentEntity> people;
}

class GateVisitEntity {
  const GateVisitEntity({
    required this.title,
    required this.subtitle,
    required this.time,
    this.letter,
    this.icon,
    this.isLate = false,
  });

  final String title;
  final String subtitle;
  final String time;
  final String? letter;
  final IconData? icon;
  final bool isLate;
}

class GateVisitRequestEntity {
  const GateVisitRequestEntity({
    required this.visitorLetter,
    required this.visitorName,
    required this.visitorLine,
    required this.residentName,
    required this.residentPhone,
    required this.unit,
    required this.note,
  });

  final String visitorLetter;
  final String visitorName;
  final String visitorLine;
  final String residentName;
  final String residentPhone;
  final String unit;
  final String note;
}

class GateWaitingRequestEntity {
  const GateWaitingRequestEntity({
    required this.letter,
    required this.visitorName,
    required this.destination,
    required this.secondsLeft,
    this.requestId,
  });

  final String letter;
  final String visitorName;
  final String destination;
  final int secondsLeft;

  /// The walk-in request on the server (backend build).
  final String? requestId;
}

/// Answer of `request_walkin`: the request id and the host's phone so the
/// officer can call.
class GateWalkinRequestEntity extends Equatable {
  const GateWalkinRequestEntity({required this.requestId, this.hostPhone});

  final String requestId;
  final String? hostPhone;

  @override
  List<Object?> get props => [requestId, hostPhone];
}

/// The states of a walk-in request.
enum GateWalkinStatus {
  sent,
  approved,
  refused,
  timedOut,
  cancelled,
  admitted;

  static GateWalkinStatus fromCode(String? value) => switch (value) {
        'approved' => approved,
        'refused' || 'rejected' || 'declined' => refused,
        'timed_out' || 'expired' => timedOut,
        'cancelled' || 'canceled' => cancelled,
        'admitted' || 'entered' => admitted,
        _ => sent,
      };

  bool get isWaiting => this == sent;
}

/// A row of `pending_walkins`.
class GatePendingWalkinEntity extends Equatable {
  const GatePendingWalkinEntity({
    required this.requestId,
    required this.visitorName,
    required this.status,
    this.unitId,
    this.unitName,
    this.hostProfileId,
    this.createdAt,
    this.expiresAt,
    this.secondsLeft = 0,
    this.deliveredAt,
    this.seenAt,
  });

  final String requestId;
  final String visitorName;
  final GateWalkinStatus status;
  final int? unitId;
  final String? unitName;
  final int? hostProfileId;
  final DateTime? createdAt;
  final DateTime? expiresAt;
  final int secondsLeft;
  final DateTime? deliveredAt;
  final DateTime? seenAt;

  @override
  List<Object?> get props =>
      [requestId, visitorName, status, secondsLeft, deliveredAt, seenAt];
}

/// A row of `recent_plates`.
class GateRecentPlateEntity extends Equatable {
  const GateRecentPlateEntity({
    required this.letters,
    required this.digits,
    this.unitName,
    this.decision,
    this.lastScannedAt,
  });

  final String letters;
  final String digits;
  final String? unitName;
  final String? decision;
  final DateTime? lastScannedAt;

  @override
  List<Object?> get props => [letters, digits, lastScannedAt];
}

/// `active_emergency_info`: the compound emergency, if any.
class GateEmergencyEntity extends Equatable {
  const GateEmergencyEntity({
    this.emergencyId,
    this.kind,
    this.place,
    this.declaredAt,
    this.declaredByName,
  });

  final String? emergencyId;

  /// fire, gas, security_threat, other.
  final String? kind;
  final String? place;
  final DateTime? declaredAt;
  final String? declaredByName;

  @override
  List<Object?> get props => [emergencyId, kind, place, declaredAt];
}

abstract interface class GateRepository {
  /// gate-scan /scan: a scanned QR.
  ResultFuture<GateScanOutcomeEntity> scanPassToken(
      {required int gateId, required String token});

  /// gate-scan /code: a code typed by the officer.
  ResultFuture<GateScanOutcomeEntity> checkPassCode(
      {required int gateId, required String code});

  /// gate-scan /plate: a car plate typed at the gate.
  ResultFuture<GateScanOutcomeEntity> checkPlate(
      {required int gateId, required String letters, required String digits});

  /// admit_entry: within 10 minutes of the scan.
  ResultVoid admitScannedEntry(String scanId);

  /// refuse_entry with id_mismatch, resident_asked_block, other or the scan's reason.
  ResultVoid refuseScannedEntry(
      {required String scanId, required String reasonCode, String? note});

  /// expected_arrivals in the next 3 hours.
  ResultFuture<List<GateExpectedPassEntity>> getExpectedArrivals(
      int compoundId);

  /// inside_now.
  ResultFuture<List<GateInsideEntryEntity>> getInsideNow(int compoundId);

  /// inside_now_counts.
  ResultFuture<GateInsideCountsEntity> getInsideNowCounts(int compoundId);

  /// gate_log between two moments, newest first.
  ResultFuture<List<GateLogEventEntity>> getGateLog(
      {required int gateId,
      required DateTime from,
      required DateTime to,
      GateLogFilter? filter});

  /// search_residents by name or unit.
  ResultFuture<List<GateResidentMatchEntity>> searchResidents(
      {required int compoundId, required String query});

  /// request_walkin: asks the unit's adults to approve.
  ResultFuture<GateWalkinRequestEntity> requestWalkin(
      {required int gateId,
      required int unitId,
      required String visitorName,
      int? hostProfileId,
      String? note});

  /// pending_walkins of the gate.
  ResultFuture<List<GatePendingWalkinEntity>> getPendingWalkins(int gateId);

  /// recent_walkin_visitors of a unit, for quick chips.
  ResultFuture<List<String>> getRecentWalkinVisitors(int unitId);

  /// admit_walkin after the resident approved.
  ResultVoid admitWalkin(String requestId);

  /// cancel_walkin while it still waits.
  ResultVoid cancelWalkin(String requestId);

  /// log_walkin_no_answer after a timeout.
  ResultVoid logWalkinNoAnswer(String requestId);

  /// recent_plates of the gate.
  ResultFuture<List<GateRecentPlateEntity>> getRecentPlates(int gateId);

  /// active_emergency_info: null when there is none.
  ResultFuture<GateEmergencyEntity?> getActiveEmergency(int compoundId);

  /// acknowledge_emergency at this gate.
  ResultVoid acknowledgeEmergency(
      {required String emergencyId, required int gateId});

  /// log_emergency_vehicle (ambulance, fire truck), even in lockdown.
  ResultVoid logEmergencyVehicle(
      {required int gateId, String? referenceId, String? note});

  /// sos_gate_opened for an ambulance.
  ResultVoid confirmSosGateOpened({required String sosId, required int gateId});

  /// report_incident: returns the incident id.
  ResultFuture<int> reportIncident(
      {required int compoundId,
      required GateIncidentType type,
      required String place,
      String? description,
      int? gateId,
      List<Uint8List> photos = const []});

  /// start_patrol (or the run already going) and its progress.
  ResultFuture<GatePatrolProgressEntity> startPatrol(String routeKey);

  /// scan_patrol_point and the run's new progress.
  ResultFuture<GatePatrolProgressEntity> scanPatrolPoint(
      {required String runId,
      required String tagCode,
      required GatePatrolResult result});

  ResultFuture<List<GateExpectedCourierEntity>> getExpectedCouriers(
      int compoundId);

  ResultFuture<GateCourierExitResultEntity> recordCourierExit(
      {required int gateId, required String courierId});
}

class AcknowledgeEmergencyParams extends Equatable {
  const AcknowledgeEmergencyParams({
    required this.emergencyId,
    required this.gateId,
  });

  final String emergencyId;
  final int gateId;

  @override
  List<Object?> get props => [emergencyId, gateId];
}

/// acknowledge_emergency at this gate.
class AcknowledgeEmergency extends UseCase<void, AcknowledgeEmergencyParams> {
  const AcknowledgeEmergency(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(AcknowledgeEmergencyParams params) =>
      _repository.acknowledgeEmergency(
          emergencyId: params.emergencyId, gateId: params.gateId);
}

/// admit_entry: within 10 minutes of the scan.
class AdmitScannedEntry extends UseCase<void, String> {
  const AdmitScannedEntry(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(String params) => _repository.admitScannedEntry(params);
}

/// admit_walkin after the resident approved.
class AdmitWalkin extends UseCase<void, String> {
  const AdmitWalkin(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(String params) => _repository.admitWalkin(params);
}

/// cancel_walkin while it still waits.
class CancelWalkin extends UseCase<void, String> {
  const CancelWalkin(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(String params) => _repository.cancelWalkin(params);
}

class CheckPassCodeParams extends Equatable {
  const CheckPassCodeParams({
    required this.gateId,
    required this.code,
  });

  final int gateId;
  final String code;

  @override
  List<Object?> get props => [gateId, code];
}

/// gate-scan /code: a code typed by the officer.
class CheckPassCode
    extends UseCase<GateScanOutcomeEntity, CheckPassCodeParams> {
  const CheckPassCode(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateScanOutcomeEntity> call(CheckPassCodeParams params) =>
      _repository.checkPassCode(gateId: params.gateId, code: params.code);
}

class CheckPlateParams extends Equatable {
  const CheckPlateParams({
    required this.gateId,
    required this.letters,
    required this.digits,
  });

  final int gateId;
  final String letters;
  final String digits;

  @override
  List<Object?> get props => [gateId, letters, digits];
}

/// gate-scan /plate: a car plate typed at the gate.
class CheckPlate extends UseCase<GateScanOutcomeEntity, CheckPlateParams> {
  const CheckPlate(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateScanOutcomeEntity> call(CheckPlateParams params) =>
      _repository.checkPlate(
          gateId: params.gateId,
          letters: params.letters,
          digits: params.digits);
}

class ConfirmSosGateOpenedParams extends Equatable {
  const ConfirmSosGateOpenedParams({
    required this.sosId,
    required this.gateId,
  });

  final String sosId;
  final int gateId;

  @override
  List<Object?> get props => [sosId, gateId];
}

/// sos_gate_opened for an ambulance.
class ConfirmSosGateOpened extends UseCase<void, ConfirmSosGateOpenedParams> {
  const ConfirmSosGateOpened(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(ConfirmSosGateOpenedParams params) => _repository
      .confirmSosGateOpened(sosId: params.sosId, gateId: params.gateId);
}

/// active_emergency_info: null when there is none.
class GetActiveEmergency extends UseCase<GateEmergencyEntity?, int> {
  const GetActiveEmergency(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateEmergencyEntity?> call(int params) =>
      _repository.getActiveEmergency(params);
}

/// expected_arrivals in the next 3 hours.
class GetExpectedArrivals extends UseCase<List<GateExpectedPassEntity>, int> {
  const GetExpectedArrivals(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GateExpectedPassEntity>> call(int params) =>
      _repository.getExpectedArrivals(params);
}

class GetExpectedCouriers
    extends UseCase<List<GateExpectedCourierEntity>, int> {
  const GetExpectedCouriers(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GateExpectedCourierEntity>> call(int params) =>
      _repository.getExpectedCouriers(params);
}

class GetGateLogParams extends Equatable {
  const GetGateLogParams({
    required this.gateId,
    required this.from,
    required this.to,
    this.filter,
  });

  final int gateId;
  final DateTime from;
  final DateTime to;
  final GateLogFilter? filter;

  @override
  List<Object?> get props => [gateId, from, to, filter];
}

/// gate_log between two moments, newest first.
class GetGateLog extends UseCase<List<GateLogEventEntity>, GetGateLogParams> {
  const GetGateLog(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GateLogEventEntity>> call(GetGateLogParams params) =>
      _repository.getGateLog(
          gateId: params.gateId,
          from: params.from,
          to: params.to,
          filter: params.filter);
}

/// inside_now.
class GetInsideNow extends UseCase<List<GateInsideEntryEntity>, int> {
  const GetInsideNow(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GateInsideEntryEntity>> call(int params) =>
      _repository.getInsideNow(params);
}

/// inside_now_counts.
class GetInsideNowCounts extends UseCase<GateInsideCountsEntity, int> {
  const GetInsideNowCounts(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateInsideCountsEntity> call(int params) =>
      _repository.getInsideNowCounts(params);
}

/// pending_walkins of the gate.
class GetPendingWalkins extends UseCase<List<GatePendingWalkinEntity>, int> {
  const GetPendingWalkins(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GatePendingWalkinEntity>> call(int params) =>
      _repository.getPendingWalkins(params);
}

/// recent_plates of the gate.
class GetRecentPlates extends UseCase<List<GateRecentPlateEntity>, int> {
  const GetRecentPlates(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GateRecentPlateEntity>> call(int params) =>
      _repository.getRecentPlates(params);
}

/// recent_walkin_visitors of a unit, for quick chips.
class GetRecentWalkinVisitors extends UseCase<List<String>, int> {
  const GetRecentWalkinVisitors(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<String>> call(int params) =>
      _repository.getRecentWalkinVisitors(params);
}

class LogEmergencyVehicleParams extends Equatable {
  const LogEmergencyVehicleParams({
    required this.gateId,
    this.referenceId,
    this.note,
  });

  final int gateId;
  final String? referenceId;
  final String? note;

  @override
  List<Object?> get props => [gateId, referenceId, note];
}

/// log_emergency_vehicle (ambulance, fire truck), even in lockdown.
class LogEmergencyVehicle extends UseCase<void, LogEmergencyVehicleParams> {
  const LogEmergencyVehicle(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(LogEmergencyVehicleParams params) =>
      _repository.logEmergencyVehicle(
          gateId: params.gateId,
          referenceId: params.referenceId,
          note: params.note);
}

/// log_walkin_no_answer after a timeout.
class LogWalkinNoAnswer extends UseCase<void, String> {
  const LogWalkinNoAnswer(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(String params) => _repository.logWalkinNoAnswer(params);
}

class RecordCourierExitParams extends Equatable {
  const RecordCourierExitParams({
    required this.gateId,
    required this.courierId,
  });

  final int gateId;
  final String courierId;

  @override
  List<Object?> get props => [gateId, courierId];
}

class RecordCourierExit
    extends UseCase<GateCourierExitResultEntity, RecordCourierExitParams> {
  const RecordCourierExit(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateCourierExitResultEntity> call(
    RecordCourierExitParams params,
  ) =>
      _repository.recordCourierExit(
        gateId: params.gateId,
        courierId: params.courierId,
      );
}

class RefuseScannedEntryParams extends Equatable {
  const RefuseScannedEntryParams({
    required this.scanId,
    required this.reasonCode,
    this.note,
  });

  final String scanId;
  final String reasonCode;
  final String? note;

  @override
  List<Object?> get props => [scanId, reasonCode, note];
}

/// refuse_entry with id_mismatch, resident_asked_block, other or the scan's reason.
class RefuseScannedEntry extends UseCase<void, RefuseScannedEntryParams> {
  const RefuseScannedEntry(this._repository);

  final GateRepository _repository;

  @override
  ResultVoid call(RefuseScannedEntryParams params) =>
      _repository.refuseScannedEntry(
          scanId: params.scanId,
          reasonCode: params.reasonCode,
          note: params.note);
}

class ReportIncidentParams extends Equatable {
  const ReportIncidentParams({
    required this.compoundId,
    required this.type,
    required this.place,
    this.description,
    this.gateId,
    this.photos = const [],
  });

  final int compoundId;
  final GateIncidentType type;
  final String place;
  final String? description;
  final int? gateId;

  /// Up to three JPEG photos of the problem.
  final List<Uint8List> photos;

  @override
  List<Object?> get props =>
      [compoundId, type, place, description, gateId, photos.length];
}

/// report_incident: the report reaches the security supervisor. Returns the
/// incident id.
class ReportIncident extends UseCase<int, ReportIncidentParams> {
  const ReportIncident(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<int> call(ReportIncidentParams params) {
    final description = params.description?.trim();
    return _repository.reportIncident(
      compoundId: params.compoundId,
      type: params.type,
      place: params.place.trim(),
      description:
          description == null || description.isEmpty ? null : description,
      gateId: params.gateId,
      photos: params.photos.take(3).toList(),
    );
  }
}

class RequestWalkinParams extends Equatable {
  const RequestWalkinParams({
    required this.gateId,
    required this.unitId,
    required this.visitorName,
    this.hostProfileId,
    this.note,
  });

  final int gateId;
  final int unitId;
  final String visitorName;
  final int? hostProfileId;
  final String? note;

  @override
  List<Object?> get props => [gateId, unitId, visitorName, hostProfileId, note];
}

/// request_walkin: asks the unit's adults to approve.
class RequestWalkin
    extends UseCase<GateWalkinRequestEntity, RequestWalkinParams> {
  const RequestWalkin(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateWalkinRequestEntity> call(RequestWalkinParams params) =>
      _repository.requestWalkin(
          gateId: params.gateId,
          unitId: params.unitId,
          visitorName: params.visitorName,
          hostProfileId: params.hostProfileId,
          note: params.note);
}

class ScanPassTokenParams extends Equatable {
  const ScanPassTokenParams({
    required this.gateId,
    required this.token,
  });

  final int gateId;
  final String token;

  @override
  List<Object?> get props => [gateId, token];
}

/// gate-scan /scan: a scanned QR.
class ScanPassToken
    extends UseCase<GateScanOutcomeEntity, ScanPassTokenParams> {
  const ScanPassToken(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GateScanOutcomeEntity> call(ScanPassTokenParams params) =>
      _repository.scanPassToken(gateId: params.gateId, token: params.token);
}

class ScanPatrolPointParams extends Equatable {
  const ScanPatrolPointParams({
    required this.runId,
    required this.tagCode,
    this.result = GatePatrolResult.ok,
  });

  final String runId;
  final String tagCode;
  final GatePatrolResult result;

  @override
  List<Object?> get props => [runId, tagCode, result];
}

/// scan_patrol_point, then the run's new progress. Fails with `wrong_tag`
/// when the tag is not on this route.
class ScanPatrolPoint
    extends UseCase<GatePatrolProgressEntity, ScanPatrolPointParams> {
  const ScanPatrolPoint(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<GatePatrolProgressEntity> call(ScanPatrolPointParams params) =>
      _repository.scanPatrolPoint(
        runId: params.runId,
        tagCode: params.tagCode.trim(),
        result: params.result,
      );
}

class SearchResidentsParams extends Equatable {
  const SearchResidentsParams({
    required this.compoundId,
    required this.query,
  });

  final int compoundId;
  final String query;

  @override
  List<Object?> get props => [compoundId, query];
}

/// search_residents by name or unit.
class SearchResidents
    extends UseCase<List<GateResidentMatchEntity>, SearchResidentsParams> {
  const SearchResidents(this._repository);

  final GateRepository _repository;

  @override
  ResultFuture<List<GateResidentMatchEntity>> call(
          SearchResidentsParams params) =>
      _repository.searchResidents(
          compoundId: params.compoundId, query: params.query);
}

/// start_patrol on a route (it returns the run already going, if any), then
/// my_patrol for its progress.
class StartPatrol extends UseCase<GatePatrolProgressEntity, String> {
  const StartPatrol(this._repository);

  final GateRepository _repository;

  /// [params] is the route key, for example `night`.
  @override
  ResultFuture<GatePatrolProgressEntity> call(String params) =>
      _repository.startPatrol(params);
}

/// JSON → entity for the gate's list calls (their columns are documented).
abstract final class GateRowsModel {
  static GateExpectedPassEntity expectedPass(DataMap json) =>
      GateExpectedPassEntity(
        passId: json.readStringOrDefault('pass_id'),
        kind: json.readStringOrDefault('kind', 'guest'),
        code: json.readStringOrNull('code'),
        unitName: json.readStringOrNull('unit_name'),
        visitorName: json.readStringOrNull('visitor_name'),
        provider: json.readStringOrNull('provider'),
        noteToGuard: json.readStringOrNull('note_to_guard'),
        plateLetters: json.readStringOrNull('plate_letters'),
        plateDigits: json.readStringOrNull('plate_digits'),
        vehicleModel: json.readStringOrNull('vehicle_model'),
        windowStartsAt: json.readLocalDateTimeOrNull('window_starts_at'),
        windowEndsAt: json.readLocalDateTimeOrNull('window_ends_at'),
        expectedAt: json.readLocalDateTimeOrNull('expected_at'),
        isTruck: json.readBoolOrDefault('is_truck'),
      );

  static GateInsideEntryEntity insideEntry(DataMap json) =>
      GateInsideEntryEntity(
        category:
            GateInsideCategory.fromCode(json.readStringOrNull('category')),
        label: json.readStringOrDefault('label'),
        passId: json.readStringOrNull('pass_id'),
        enteredAt: json.readLocalDateTimeOrNull('entered_at'),
        isLate: json.readBoolOrDefault('late'),
      );

  /// `inside_now_counts`: visitors, workers, cars, deliveries, total and
  /// over_time (the people past their time).
  static GateInsideCountsEntity insideCounts(DataMap? json) {
    if (json == null) return const GateInsideCountsEntity();
    int count(String key) => json.readIntOrNull(key) ?? 0;
    return GateInsideCountsEntity(
      visitors: count('visitors'),
      workers: count('workers'),
      cars: count('cars'),
      deliveries: count('deliveries'),
      late: count('over_time'),
    );
  }

  static GateLogEventEntity logEvent(DataMap json) => GateLogEventEntity(
        eventId: json.readStringOrDefault('event_id'),
        occurredAt:
            json.readLocalDateTimeOrNull('occurred_at') ?? DateTime.now(),
        kind: json.readStringOrDefault('kind', 'entry'),
        method: json.readStringOrNull('method'),
        label: json.readStringOrNull('label'),
        unitId: json.readIntOrNull('unit_id'),
        unitName: json.readStringOrNull('unit_name'),
        reasonCode: json.readStringOrNull('reason_code'),
        officerName: json.readStringOrNull('officer_name'),
        isOffline: json.readBoolOrDefault('offline'),
        note: json.readStringOrNull('note'),
      );

  static GateResidentMatchEntity residentMatch(DataMap json) =>
      GateResidentMatchEntity(
        profileId: json.readIntOrNull('profile_id') ?? 0,
        name:
            json.readStringOrNull('name') ?? json.readStringOrDefault('name_e'),
        unitId: json.readIntOrNull('unit_id') ?? 0,
        unitName: json.readStringOrNull('unit_name'),
        role: json.readStringOrNull('role'),
        isPrimary: json.readBoolOrDefault('is_primary'),
        maskedPhone: json.readStringOrNull('phone'),
        household: _people(json['household']),
        passHolders: _people(json['pass_holders']),
      );

  /// household / pass_holders: a list of objects (or names).
  static List<GateLinkedPersonEntity> _people(Object? value) {
    if (value is! List) return const [];
    return [
      for (final item in value)
        if (item is Map)
          GateLinkedPersonEntity(
            name: Map<String, dynamic>.from(item).findFirstString(
                  const ['name', 'full_name', 'visitor_name', 'label'],
                  maxDepth: 0,
                ) ??
                '',
            line: Map<String, dynamic>.from(item).findFirstString(
              const ['role', 'kind', 'relation', 'line'],
              maxDepth: 0,
            ),
          )
        else if (item != null)
          GateLinkedPersonEntity(name: item.toString()),
    ];
  }

  static GatePendingWalkinEntity pendingWalkin(DataMap json) =>
      GatePendingWalkinEntity(
        requestId: json.readStringOrDefault('request_id'),
        visitorName: json.readStringOrDefault('visitor_name'),
        status: GateWalkinStatus.fromCode(json.readStringOrNull('status')),
        unitId: json.readIntOrNull('unit_id'),
        unitName: json.readStringOrNull('unit_name'),
        hostProfileId: json.readIntOrNull('host_profile_id'),
        createdAt: json.readLocalDateTimeOrNull('created_at'),
        expiresAt: json.readLocalDateTimeOrNull('expires_at'),
        secondsLeft: json.readIntOrNull('seconds_left') ?? 0,
        deliveredAt: json.readLocalDateTimeOrNull('delivered_at'),
        seenAt: json.readLocalDateTimeOrNull('seen_at'),
      );

  static GateRecentPlateEntity recentPlate(DataMap json) =>
      GateRecentPlateEntity(
        letters: json.readStringOrDefault('plate_letters'),
        digits: json.readStringOrDefault('plate_digits'),
        unitName: json.readStringOrNull('unit_name'),
        decision: json.readStringOrNull('decision'),
        lastScannedAt: json.readLocalDateTimeOrNull('last_scanned_at'),
      );

  /// `active_emergency_info`: {emergency_id, kind, place, declared_at,
  /// declared_by_name}, or null when there is none.
  static GateEmergencyEntity? emergency(DataMap? json) {
    final emergencyId = json?.readStringOrNull('emergency_id');
    if (json == null || emergencyId == null) return null;
    return GateEmergencyEntity(
      emergencyId: emergencyId,
      kind: json.readStringOrNull('kind'),
      place: json.readStringOrNull('place'),
      declaredAt: json.readLocalDateTimeOrNull('declared_at'),
      declaredByName: json.readStringOrNull('declared_by_name'),
    );
  }
}

/// The `data` of `gate-scan` /scan and /code, and of `record_plate`.
///
/// All three return `access.scan_answer`:
/// `{scan_id, decision, reason_code, warnings, resolved, scanned_at,
///   pass: {kind, visitor_name, host_unit_name, window: {starts_at, ends_at},
///          …} | null,
///   resident: {name, unit, parking_bays, …} | null, courier}`.
/// A plate adds `owner: {name}`, `unit: {name}` and `parking_bay`; an
/// unknown plate is only `{decision: refused, reason_code: unknown_plate}`.
abstract final class GateScanOutcomeModel {
  static GateScanOutcomeEntity fromJson(Object? data,
      {required String scanId}) {
    final json =
        data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
    final pass = json.readMapOrNull('pass');
    final resident = json.readMapOrNull('resident');
    final owner = json.readMapOrNull('owner');
    final window = pass?.readMapOrNull('window');
    final windowEndsAt = window?.readLocalDateTimeOrNull('ends_at');
    return GateScanOutcomeEntity(
      scanId: json.readStringOrNull('scan_id') ?? scanId,
      decision: GateScanDecision.fromCode(json.readStringOrNull('decision')),
      reasonCode: json.readStringOrNull('reason_code'),
      passKind: pass?.readStringOrNull('kind') ??
          (resident != null || owner != null ? 'resident' : null),
      personName: pass?.readStringOrNull('visitor_name') ??
          resident?.readStringOrNull('name') ??
          owner?.readStringOrNull('name'),
      unitName: pass?.readStringOrNull('host_unit_name') ??
          resident?.readStringOrNull('unit') ??
          json.readMapOrNull('unit')?.readStringOrNull('name'),
      windowStartsAt: window?.readLocalDateTimeOrNull('starts_at'),
      windowEndsAt: windowEndsAt,
      validUntil: windowEndsAt,
      parkingBay: json.readStringOrNull('parking_bay') ??
          _firstOrNull(resident?.readListOfStrings('parking_bays')),
      otherCarsToday: json.readListOfStrings('other_cars_today'),
    );
  }

  static String? _firstOrNull(List<String>? values) =>
      values == null || values.isEmpty ? null : values.first;
}

/// Calls of the Gate feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class GateRemoteDataSource {
  Future<GateScanOutcomeEntity> scanPassToken(
      {required int gateId, required String token});

  Future<GateScanOutcomeEntity> checkPassCode(
      {required int gateId, required String code});

  Future<GateScanOutcomeEntity> checkPlate(
      {required int gateId, required String letters, required String digits});

  Future<void> admitScannedEntry(String scanId);

  Future<void> refuseScannedEntry(
      {required String scanId, required String reasonCode, String? note});

  Future<List<GateExpectedPassEntity>> getExpectedArrivals(int compoundId);

  Future<List<GateInsideEntryEntity>> getInsideNow(int compoundId);

  Future<GateInsideCountsEntity> getInsideNowCounts(int compoundId);

  Future<List<GateLogEventEntity>> getGateLog(
      {required int gateId,
      required DateTime from,
      required DateTime to,
      GateLogFilter? filter});

  Future<List<GateResidentMatchEntity>> searchResidents(
      {required int compoundId, required String query});

  Future<GateWalkinRequestEntity> requestWalkin(
      {required int gateId,
      required int unitId,
      required String visitorName,
      int? hostProfileId,
      String? note});

  Future<List<GatePendingWalkinEntity>> getPendingWalkins(int gateId);

  Future<List<String>> getRecentWalkinVisitors(int unitId);

  Future<void> admitWalkin(String requestId);

  Future<void> cancelWalkin(String requestId);

  Future<void> logWalkinNoAnswer(String requestId);

  Future<List<GateRecentPlateEntity>> getRecentPlates(int gateId);

  Future<GateEmergencyEntity?> getActiveEmergency(int compoundId);

  Future<void> acknowledgeEmergency(
      {required String emergencyId, required int gateId});

  Future<void> logEmergencyVehicle(
      {required int gateId, String? referenceId, String? note});

  Future<void> confirmSosGateOpened(
      {required String sosId, required int gateId});

  /// [photos] (JPEG bytes) are uploaded first, then sent as photo paths.
  Future<int> reportIncident(
      {required int compoundId,
      required GateIncidentType type,
      required String place,
      String? description,
      int? gateId,
      List<Uint8List> photos = const []});

  Future<GatePatrolProgressEntity> startPatrol(String routeKey);

  Future<GatePatrolProgressEntity> scanPatrolPoint(
      {required String runId,
      required String tagCode,
      required GatePatrolResult result});

  Future<List<GateExpectedCourierEntity>> getExpectedCouriers(int compoundId);

  Future<GateCourierExitResultEntity> recordCourierExit(
      {required int gateId, required String courierId});
}

/// Sections W3-01, W3-04 to W3-07 of the API guide (the gate officer).
class GateRemoteDataSourceImpl implements GateRemoteDataSource {
  GateRemoteDataSourceImpl(this._rpc, this._functions, [this._storage]);

  final RpcClient _rpc;
  final EdgeFunctionClient _functions;

  /// Needed only to upload incident photos.
  final StorageFiles? _storage;

  /// Scan ids and walk-in ids are made by the app (idempotency keys).
  static String _newId() => const Uuid().v7();

  static String _now() => DateTime.now().toUtc().toIso8601String();

  Future<GateScanOutcomeEntity> _scan(String path, DataMap body) async {
    final scanId = _newId();
    final data = await _functions.invokeEdgeFunction(
      path,
      body: {...body, 'scan_id': scanId, 'scanned_at': _now()},
    );
    return GateScanOutcomeModel.fromJson(data, scanId: scanId);
  }

  @override
  Future<GateScanOutcomeEntity> scanPassToken({
    required int gateId,
    required String token,
  }) =>
      _scan('gate-scan/scan', {'gate_id': gateId, 'token': token});

  @override
  Future<GateScanOutcomeEntity> checkPassCode({
    required int gateId,
    required String code,
  }) =>
      _scan('gate-scan/code', {'gate_id': gateId, 'code': code.trim()});

  /// `gate-scan` has no /plate: the plate is checked by `record_plate`,
  /// which needs the officer's own profile id (`auth_profile_id`).
  @override
  Future<GateScanOutcomeEntity> checkPlate({
    required int gateId,
    required String letters,
    required String digits,
  }) async {
    final scanId = _newId();
    final officerProfileId =
        await _rpc.callRpcFunctionReturningScalar<int>('auth_profile_id');
    final data = await _rpc.callRpcFunction('record_plate', {
      'p_actor_profile_id': officerProfileId,
      'p_scan_id': scanId,
      'p_gate_id': gateId,
      'p_plate_letters': letters.trim(),
      'p_plate_digits': digits.trim(),
      'p_scanned_at': _now(),
    });
    return GateScanOutcomeModel.fromJson(data, scanId: scanId);
  }

  @override
  Future<void> admitScannedEntry(String scanId) =>
      _rpc.callRpcFunction('admit_entry', {'p_scan_id': scanId});

  @override
  Future<void> refuseScannedEntry({
    required String scanId,
    required String reasonCode,
    String? note,
  }) =>
      _rpc.callRpcFunction('refuse_entry', {
        'p_scan_id': scanId,
        'p_reason_code': reasonCode,
        'p_note': (note?.trim().isEmpty ?? true) ? null : note!.trim(),
      });

  @override
  Future<List<GateExpectedPassEntity>> getExpectedArrivals(
    int compoundId,
  ) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'expected_arrivals',
      {'p_compound_id': compoundId},
    );
    return rows.map(GateRowsModel.expectedPass).toList(growable: false);
  }

  @override
  Future<List<GateInsideEntryEntity>> getInsideNow(int compoundId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'inside_now',
      {'p_compound_id': compoundId},
    );
    return rows.map(GateRowsModel.insideEntry).toList(growable: false);
  }

  @override
  Future<GateInsideCountsEntity> getInsideNowCounts(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
      'inside_now_counts',
      {'p_compound_id': compoundId},
    );
    return GateRowsModel.insideCounts(json);
  }

  @override
  Future<List<GateLogEventEntity>> getGateLog({
    required int gateId,
    required DateTime from,
    required DateTime to,
    GateLogFilter? filter,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('gate_log', {
      'p_gate_id': gateId,
      'p_from': from.toUtc().toIso8601String(),
      'p_to': to.toUtc().toIso8601String(),
      'p_filter': filter?.code,
    });
    return rows.map(GateRowsModel.logEvent).toList(growable: false);
  }

  @override
  Future<List<GateResidentMatchEntity>> searchResidents({
    required int compoundId,
    required String query,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('search_residents', {
      'p_compound_id': compoundId,
      'p_query': query.trim(),
    });
    return rows.map(GateRowsModel.residentMatch).toList(growable: false);
  }

  @override
  Future<GateWalkinRequestEntity> requestWalkin({
    required int gateId,
    required int unitId,
    required String visitorName,
    int? hostProfileId,
    String? note,
  }) async {
    final requestId = _newId();
    final json = await _rpc.callRpcFunctionReturningObject('request_walkin', {
      'p_id': requestId,
      'p_gate_id': gateId,
      'p_unit_id': unitId,
      'p_visitor_name': visitorName.trim(),
      'p_host_profile_id': hostProfileId,
      'p_note': (note?.trim().isEmpty ?? true) ? null : note!.trim(),
    });
    return GateWalkinRequestEntity(
      requestId:
          json?.readMapOrNull('request')?.readStringOrNull('id') ?? requestId,
      hostPhone: json?.readStringOrNull('host_phone'),
    );
  }

  @override
  Future<List<GatePendingWalkinEntity>> getPendingWalkins(int gateId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'pending_walkins',
      {'p_gate_id': gateId},
    );
    return rows.map(GateRowsModel.pendingWalkin).toList(growable: false);
  }

  @override
  Future<List<String>> getRecentWalkinVisitors(int unitId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'recent_walkin_visitors',
      {'p_unit_id': unitId},
    );
    return [
      for (final row in rows)
        if (row.readStringOrNull('visitor_name') case final name?) name,
    ];
  }

  @override
  Future<void> admitWalkin(String requestId) =>
      _rpc.callRpcFunction('admit_walkin', {
        'p_request_id': requestId,
        'p_scan_id': _newId(),
      });

  @override
  Future<void> cancelWalkin(String requestId) =>
      _rpc.callRpcFunction('cancel_walkin', {'p_request_id': requestId});

  @override
  Future<void> logWalkinNoAnswer(String requestId) =>
      _rpc.callRpcFunction('log_walkin_no_answer', {'p_request_id': requestId});

  @override
  Future<List<GateRecentPlateEntity>> getRecentPlates(int gateId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'recent_plates',
      {'p_gate_id': gateId},
    );
    return rows.map(GateRowsModel.recentPlate).toList(growable: false);
  }

  @override
  Future<GateEmergencyEntity?> getActiveEmergency(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
      'active_emergency_info',
      {'p_compound_id': compoundId},
    );
    return GateRowsModel.emergency(json);
  }

  @override
  Future<void> acknowledgeEmergency({
    required String emergencyId,
    required int gateId,
  }) =>
      _rpc.callRpcFunction('acknowledge_emergency', {
        'p_emergency_id': emergencyId,
        'p_gate_id': gateId,
      });

  @override
  Future<void> logEmergencyVehicle({
    required int gateId,
    String? referenceId,
    String? note,
  }) =>
      _rpc.callRpcFunction('log_emergency_vehicle', {
        'p_gate_id': gateId,
        'p_reference_id': referenceId,
        'p_note': note,
      });

  @override
  Future<void> confirmSosGateOpened({
    required String sosId,
    required int gateId,
  }) =>
      _rpc.callRpcFunction('sos_gate_opened', {
        'p_id': sosId,
        'p_gate_id': gateId,
      });

  /// report_incident: {incident_id, similar_open_incident_id}.
  @override
  Future<int> reportIncident({
    required int compoundId,
    required GateIncidentType type,
    required String place,
    String? description,
    int? gateId,
    List<Uint8List> photos = const [],
  }) async {
    // gate-captures/{compound}/incidents/{uuid}.jpg (security staff only).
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
      'p_client_id': _newId(),
      'p_compound_id': compoundId,
      'p_type_code': type.code,
      'p_place': place,
      'p_description': description,
      'p_gate_id': gateId,
      if (photoPaths.isNotEmpty) 'p_photo_paths': photoPaths,
    });
    final incidentId = json?.readIntOrNull('incident_id');
    if (incidentId == null) {
      throw const FormatException('report_incident: no incident id');
    }
    return incidentId;
  }

  /// start_patrol returns the patrol_runs row; my_patrol returns
  /// {done, total, next_point: {name, what_to_check} | null}.
  @override
  Future<GatePatrolProgressEntity> startPatrol(String routeKey) async {
    final run = await _rpc.callRpcFunctionReturningObject(
      'start_patrol',
      {'p_route_key': routeKey},
    );
    final runId = run?.readStringOrNull('id');
    if (runId == null) throw const FormatException('start_patrol: no run id');
    return _patrolProgress(runId);
  }

  @override
  Future<GatePatrolProgressEntity> scanPatrolPoint({
    required String runId,
    required String tagCode,
    required GatePatrolResult result,
  }) async {
    await _rpc.callRpcFunction('scan_patrol_point', {
      'p_id': _newId(),
      'p_run_id': runId,
      'p_tag_code': tagCode,
      'p_result': result.code,
      'p_scanned_at': _now(),
    });
    return _patrolProgress(runId);
  }

  Future<GatePatrolProgressEntity> _patrolProgress(String runId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'my_patrol',
          {'p_run_id': runId},
        ) ??
        const <String, dynamic>{};
    final next = json.readMapOrNull('next_point');
    return GatePatrolProgressEntity(
      runId: runId,
      doneCount: json.readIntOrNull('done') ?? 0,
      totalCount: json.readIntOrNull('total') ?? 0,
      nextPointName: next?.readStringOrNull('name'),
      nextPointCheck: next?.readStringOrNull('what_to_check'),
    );
  }

  @override
  Future<List<GateExpectedCourierEntity>> getExpectedCouriers(
    int compoundId,
  ) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'expected_couriers',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        GateExpectedCourierEntity(
          courierId: row.readStringOrDefault('courier_id'),
          courierName: row.readStringOrDefault('courier_name'),
          photoPath: row.readStringOrNull('photo_path'),
          shopId: row.readStringOrNull('shop_id'),
          shopName: row.readStringOrNull('shop_name'),
          deliveriesCount: row.readListOfMaps('deliveries').length,
          windowEndsAt: row.readLocalDateTimeOrNull('window_ends_at'),
        ),
    ];
  }

  @override
  Future<GateCourierExitResultEntity> recordCourierExit({
    required int gateId,
    required String courierId,
  }) async {
    final actorProfileId =
        await _rpc.callRpcFunctionReturningScalar<int>('auth_profile_id');
    final json = await _rpc.callRpcFunctionReturningObject(
          'record_courier_exit',
          {
            'p_actor_profile_id': actorProfileId,
            'p_scan_id': _newId(),
            'p_gate_id': gateId,
            'p_courier_id': courierId,
            'p_scanned_at': _now(),
          },
        ) ??
        const <String, dynamic>{};
    return GateCourierExitResultEntity(
      gateEventId: json.readStringOrDefault('gate_event_id'),
      courierId: json.readStringOrDefault('courier_id', courierId),
      closedPermits: json.readIntOrNull('closed_permits') ?? 0,
      openPermits: json.readIntOrNull('open_permits') ?? 0,
      duplicate: json.readBoolOrDefault('duplicate'),
    );
  }
}

class GateRepositoryImpl implements GateRepository {
  GateRepositoryImpl(this._remote);

  final GateRemoteDataSource _remote;

  @override
  ResultFuture<GateScanOutcomeEntity> scanPassToken(
          {required int gateId, required String token}) =>
      runAndCatchFailure(
          () => _remote.scanPassToken(gateId: gateId, token: token));

  @override
  ResultFuture<GateScanOutcomeEntity> checkPassCode(
          {required int gateId, required String code}) =>
      runAndCatchFailure(
          () => _remote.checkPassCode(gateId: gateId, code: code));

  @override
  ResultFuture<GateScanOutcomeEntity> checkPlate(
          {required int gateId,
          required String letters,
          required String digits}) =>
      runAndCatchFailure(() =>
          _remote.checkPlate(gateId: gateId, letters: letters, digits: digits));

  @override
  ResultVoid admitScannedEntry(String scanId) =>
      runAndCatchFailure(() => _remote.admitScannedEntry(scanId));

  @override
  ResultVoid refuseScannedEntry(
          {required String scanId, required String reasonCode, String? note}) =>
      runAndCatchFailure(() => _remote.refuseScannedEntry(
          scanId: scanId, reasonCode: reasonCode, note: note));

  @override
  ResultFuture<List<GateExpectedPassEntity>> getExpectedArrivals(
          int compoundId) =>
      runAndCatchFailure(() => _remote.getExpectedArrivals(compoundId));

  @override
  ResultFuture<List<GateInsideEntryEntity>> getInsideNow(int compoundId) =>
      runAndCatchFailure(() => _remote.getInsideNow(compoundId));

  @override
  ResultFuture<GateInsideCountsEntity> getInsideNowCounts(int compoundId) =>
      runAndCatchFailure(() => _remote.getInsideNowCounts(compoundId));

  @override
  ResultFuture<List<GateLogEventEntity>> getGateLog(
          {required int gateId,
          required DateTime from,
          required DateTime to,
          GateLogFilter? filter}) =>
      runAndCatchFailure(() => _remote.getGateLog(
          gateId: gateId, from: from, to: to, filter: filter));

  @override
  ResultFuture<List<GateResidentMatchEntity>> searchResidents(
          {required int compoundId, required String query}) =>
      runAndCatchFailure(
          () => _remote.searchResidents(compoundId: compoundId, query: query));

  @override
  ResultFuture<GateWalkinRequestEntity> requestWalkin(
          {required int gateId,
          required int unitId,
          required String visitorName,
          int? hostProfileId,
          String? note}) =>
      runAndCatchFailure(() => _remote.requestWalkin(
          gateId: gateId,
          unitId: unitId,
          visitorName: visitorName,
          hostProfileId: hostProfileId,
          note: note));

  @override
  ResultFuture<List<GatePendingWalkinEntity>> getPendingWalkins(int gateId) =>
      runAndCatchFailure(() => _remote.getPendingWalkins(gateId));

  @override
  ResultFuture<List<String>> getRecentWalkinVisitors(int unitId) =>
      runAndCatchFailure(() => _remote.getRecentWalkinVisitors(unitId));

  @override
  ResultVoid admitWalkin(String requestId) =>
      runAndCatchFailure(() => _remote.admitWalkin(requestId));

  @override
  ResultVoid cancelWalkin(String requestId) =>
      runAndCatchFailure(() => _remote.cancelWalkin(requestId));

  @override
  ResultVoid logWalkinNoAnswer(String requestId) =>
      runAndCatchFailure(() => _remote.logWalkinNoAnswer(requestId));

  @override
  ResultFuture<List<GateRecentPlateEntity>> getRecentPlates(int gateId) =>
      runAndCatchFailure(() => _remote.getRecentPlates(gateId));

  @override
  ResultFuture<GateEmergencyEntity?> getActiveEmergency(int compoundId) =>
      runAndCatchFailure(() => _remote.getActiveEmergency(compoundId));

  @override
  ResultVoid acknowledgeEmergency(
          {required String emergencyId, required int gateId}) =>
      runAndCatchFailure(() => _remote.acknowledgeEmergency(
          emergencyId: emergencyId, gateId: gateId));

  @override
  ResultVoid logEmergencyVehicle(
          {required int gateId, String? referenceId, String? note}) =>
      runAndCatchFailure(() => _remote.logEmergencyVehicle(
          gateId: gateId, referenceId: referenceId, note: note));

  @override
  ResultVoid confirmSosGateOpened(
          {required String sosId, required int gateId}) =>
      runAndCatchFailure(
          () => _remote.confirmSosGateOpened(sosId: sosId, gateId: gateId));

  @override
  ResultFuture<int> reportIncident(
          {required int compoundId,
          required GateIncidentType type,
          required String place,
          String? description,
          int? gateId,
          List<Uint8List> photos = const []}) =>
      runAndCatchFailure(() => _remote.reportIncident(
          compoundId: compoundId,
          type: type,
          place: place,
          description: description,
          gateId: gateId,
          photos: photos));

  @override
  ResultFuture<GatePatrolProgressEntity> startPatrol(String routeKey) =>
      runAndCatchFailure(() => _remote.startPatrol(routeKey));

  @override
  ResultFuture<GatePatrolProgressEntity> scanPatrolPoint(
          {required String runId,
          required String tagCode,
          required GatePatrolResult result}) =>
      runAndCatchFailure(() => _remote.scanPatrolPoint(
          runId: runId, tagCode: tagCode, result: result));

  @override
  ResultFuture<List<GateExpectedCourierEntity>> getExpectedCouriers(
          int compoundId) =>
      runAndCatchFailure(() => _remote.getExpectedCouriers(compoundId));

  @override
  ResultFuture<GateCourierExitResultEntity> recordCourierExit(
          {required int gateId, required String courierId}) =>
      runAndCatchFailure(() =>
          _remote.recordCourierExit(gateId: gateId, courierId: courierId));
}

/// Where the gate officer works: the compound of the session and the gate
/// of the running shift's post.
abstract final class GateBackendContext {
  static int? get compoundId =>
      serviceLocator<StaffSessionCubit>().state.access?.compoundId;

  static int? get gateId => serviceLocator<MyShiftCubit>().state.shift?.gateId;

  static String? get gateName =>
      serviceLocator<MyShiftCubit>().state.shift?.postName;

  static DateTime? get shiftStartedAt {
    final shift = serviceLocator<MyShiftCubit>().state.shift;
    return shift?.session?.startedAt ?? shift?.startsAt;
  }

  static ResultFuture<T> withCompound<T>(
    ResultFuture<T> Function(int compoundId) call,
  ) async {
    final id = compoundId;
    if (id == null) return Left(const UnauthenticatedFailure());
    return call(id);
  }

  static ResultFuture<T> withGate<T>(
    ResultFuture<T> Function(int gateId) call,
  ) async {
    final id = gateId;
    if (id == null) {
      return Left(const BusinessRuleFailure(code: 'no_gate_post'));
    }
    return call(id);
  }
}

/// Texts and icons for values the gate calls return.
abstract final class GateBackendTexts {
  static String reason(String? code) => switch (code) {
        'expired' ||
        'pass_expired' ||
        'window_ended' =>
          LocaleKeys.gateReasonsExpired.tr(),
        'used' ||
        'already_used' ||
        'pass_used' =>
          LocaleKeys.gateReasonsUsed.tr(),
        'not_started' ||
        'too_early' ||
        'window_not_started' =>
          LocaleKeys.gateReasonsNotStarted.tr(),
        'services_restricted' ||
        'restricted' =>
          LocaleKeys.gateReasonsServicesRestricted.tr(),
        'compound_lockdown' => LocaleKeys.gateReasonsCompoundLockdown.tr(),
        'unknown_plate' => LocaleKeys.gateReasonsUnknownPlate.tr(),
        'revoked' || 'pass_revoked' => LocaleKeys.gateReasonsRevoked.tr(),
        'blocked' || 'credential_blocked' => LocaleKeys.gateReasonsBlocked.tr(),
        'not_on_duty' => LocaleKeys.gateReasonsNotOnDuty.tr(),
        'invalid_token' ||
        'invalid_code' ||
        'not_found' ||
        'unknown_code' =>
          LocaleKeys.gateReasonsInvalid.tr(),
        'visitor_rules' ||
        'outside_hours' ||
        'blocked_day' =>
          LocaleKeys.gateReasonsOutsideRules.tr(),
        'unit_suspended' => LocaleKeys.gateReasonsUnitSuspended.tr(),
        _ => LocaleKeys.gateReasonsOther.tr(),
      };

  static String kind(String? code) => switch (code) {
        'worker' => LocaleKeys.gateKindsWorker.tr(),
        'delivery' => LocaleKeys.gateKindsDelivery.tr(),
        'visitor_vehicle' || 'vehicle' => LocaleKeys.gateKindsVehicle.tr(),
        'ride' => LocaleKeys.gateKindsRide.tr(),
        'truck' => LocaleKeys.gateKindsTruck.tr(),
        'resident' ||
        'app_qr' ||
        'nfc' ||
        'card' ||
        'rfid_fob' ||
        'plate' =>
          LocaleKeys.gateKindsResident.tr(),
        'courier' => LocaleKeys.gateKindsCourier.tr(),
        'visitor' || 'guest' => LocaleKeys.gateKindsGuest.tr(),
        _ => LocaleKeys.gateKindsGuest.tr(),
      };

  static IconData kindIcon(String? code) => switch (code) {
        'worker' => AppIcons.wrench,
        'delivery' || 'courier' => AppIcons.package,
        'visitor_vehicle' || 'vehicle' || 'ride' || 'plate' => AppIcons.car,
        'truck' => AppIcons.truck,
        _ => AppIcons.user,
      };

  /// «زائر، فيلا 27» — whatever is known.
  static String kindAndUnit(String? kindCode, String? unitName) =>
      unitName == null
          ? kind(kindCode)
          : LocaleKeys.gateBackendUnitLine
              .tr(namedArgs: {'kind': kind(kindCode), 'unit': unitName});

  /// «من 16:00 إلى 20:00».
  static String window(DateTime? from, DateTime? to) {
    if (from == null || to == null) return '--';
    return formatTimeRange(clockOf(from), clockOf(to));
  }

  /// «منذ 5 د», «منذ 3 س».
  static String timeAgo(DateTime? moment) {
    if (moment == null) return '';
    final minutes = DateTime.now().difference(moment).inMinutes;
    if (minutes < 1) return LocaleKeys.commonJustNow.tr();
    if (minutes < 60) {
      return LocaleKeys.commonMinutesAgo
          .tr(namedArgs: {'count': ltrIsolate('$minutes')});
    }
    return LocaleKeys.commonHoursAgo
        .tr(namedArgs: {'count': ltrIsolate('${minutes ~/ 60}')});
  }
}

/// What the gate home shows: the two lime figures and the walk-ins
/// waiting for a resident's answer.
class GateHomeSnapshot extends Equatable {
  const GateHomeSnapshot({
    required this.insideCounts,
    required this.expectedWithinHour,
    required this.waitingWalkins,
    this.emergency,
    this.unreadNotificationsCount = 0,
  });

  final GateInsideCountsEntity insideCounts;
  final int expectedWithinHour;
  final List<GatePendingWalkinEntity> waitingWalkins;

  /// The compound emergency, if one is active.
  final GateEmergencyEntity? emergency;
  final int unreadNotificationsCount;

  @override
  List<Object?> get props => [
        insideCounts,
        expectedWithinHour,
        waitingWalkins,
        emergency,
        unreadNotificationsCount,
      ];
}

/// Reads the three parts at once; the walk-ins need the gate of the shift.
ResultFuture<GateHomeSnapshot> loadGateHomeSnapshot() =>
    GateBackendContext.withCompound((compoundId) async {
      final countsFuture = serviceLocator<GetInsideNowCounts>()(compoundId);
      final expectedFuture = serviceLocator<GetExpectedArrivals>()(compoundId);
      final gateId = GateBackendContext.gateId;
      final ResultFuture<List<GatePendingWalkinEntity>> walkinsFuture =
          gateId == null
              ? Future.value(const Right([]))
              : serviceLocator<GetPendingWalkins>()(gateId);
      final emergencyFuture = serviceLocator<GetActiveEmergency>()(compoundId);
      final unreadFuture =
          serviceLocator<GetUnreadNotificationCount>()(const NoParams());
      final counts = await countsFuture;
      final expected = await expectedFuture;
      final walkins = await walkinsFuture;
      final emergency = await emergencyFuture;
      final unread = await unreadFuture;
      final failure = counts.getLeft().toNullable() ??
          expected.getLeft().toNullable() ??
          walkins.getLeft().toNullable();
      if (failure != null) return Left(failure);
      final now = DateTime.now();
      final inOneHour = now.add(const Duration(hours: 1));
      final expectedSoon = expected.getOrElse((_) => const []).where((pass) {
        final at = pass.expectedAt ?? pass.windowStartsAt;
        return at != null && !at.isAfter(inOneHour);
      }).length;
      return Right(GateHomeSnapshot(
        insideCounts: counts.getOrElse((_) => const GateInsideCountsEntity()),
        expectedWithinHour: expectedSoon,
        waitingWalkins: walkins
            .getOrElse((_) => const [])
            .where((walkin) => walkin.status.isWaiting)
            .toList(growable: false),
        // The emergency banner is extra: its failure does not hide the home.
        emergency: emergency.getOrElse((_) => null),
        unreadNotificationsCount: unread.getOrElse((_) => 0),
      ));
    });

/// Which of the designed result cards fits the server's decision.
GateScanStatus gateScanStatusOf(GateScanOutcomeEntity outcome) {
  if (outcome.isLockdown) return GateScanStatus.lockdown;
  return switch (outcome.decision) {
    GateScanDecision.residentLogged => GateScanStatus.resident,
    GateScanDecision.refused => GateScanStatus.refused,
    GateScanDecision.valid ||
    GateScanDecision.needsDecision =>
      outcome.isWorker ? GateScanStatus.worker : GateScanStatus.allowed,
  };
}

/// The resident's answer to a walk-in request.
///
/// `pending_walkins` lists only the requests still waiting, so the answer
/// is not in it: a request that leaves the list before its time is up was
/// answered. A refusal writes a `walkin_refused` refusal in `gate_log` in
/// the same transaction; an approval writes nothing until the officer
/// admits. A wrong «approved» cannot open the gate: `admit_walkin` refuses
/// any request that is not approved.
abstract final class GateWalkinAnswer {
  static const String refusedReasonCode = 'walkin_refused';

  /// Phone and server clocks differ a little, so the refusals are read
  /// from a bit before the request was sent.
  static const Duration clockMargin = Duration(minutes: 1);

  /// Refused when a walk-in refusal for [unitId] was logged since [since].
  static GateResidentAnswer fromRefusals(
    List<GateLogEventEntity> refusals, {
    required int unitId,
    required DateTime since,
  }) {
    final isRefused = refusals.any(
      (event) =>
          event.reasonCode == refusedReasonCode &&
          event.unitId == unitId &&
          !event.occurredAt.isBefore(since),
    );
    return isRefused ? GateResidentAnswer.refused : GateResidentAnswer.approved;
  }

  /// Reads the gate's refusals since the request was sent at [sentAt].
  static ResultFuture<GateResidentAnswer> read({
    required int unitId,
    required DateTime sentAt,
  }) {
    final since = sentAt.subtract(clockMargin);
    return GateBackendContext.withGate((gateId) async {
      final result = await serviceLocator<GetGateLog>()(GetGateLogParams(
        gateId: gateId,
        from: since,
        to: DateTime.now().add(clockMargin),
        filter: GateLogFilter.refusals,
      ));
      return result.map(
        (refusals) => fromRefusals(refusals, unitId: unitId, since: since),
      );
    });
  }
}

/// What the walk-in screens pass along: the request on the server and the
/// names typed on the walk-in screen.
class GateWalkinSession {
  const GateWalkinSession({
    required this.request,
    required this.visitorName,
    required this.resident,
    this.note,
  });

  final GateWalkinRequestEntity request;
  final String visitorName;
  final GateResidentMatchEntity resident;
  final String? note;
}

abstract final class GateRoutes {
  static const String home = '/gate/home';
  static const String inside = '/gate/inside';
  static const String expected = '/gate/expected';
  static const String filterQuery = 'filter';

  /// «توصيل» on the home: the expected screen showing deliveries only.
  static const String expectedDeliveries = '$expected?$filterQuery=deliveries';
  static const String shiftLog = '/gate/log';
  static const String more = '/gate/more';
  static const String scannerSegment = 'scanner';
  static const String scanner = '$home/$scannerSegment';
  static const String modeQuery = 'mode';
  static const String statusParam = 'status';
  static const String resultSegment = 'result/:$statusParam';
  static const String walkInSegment = 'walk-in';
  static const String walkIn = '$home/$walkInSegment';
  static const String refuseReasonSegment = 'refuse-reason';
  static const String refuseReason = '$home/$refuseReasonSegment';
  static const String waitingSegment = 'waiting';
  static const String waiting = '$home/$waitingSegment';
  static const String answerParam = 'answer';
  static const String residentAnswerSegment = 'resident-answer/:$answerParam';

  static const String searchSegment = 'search';
  static const String search = '$home/$searchSegment';
  static const String plateSegment = 'plate';
  static const String plate = '$home/$plateSegment';
  static const String plateResultParam = 'result';
  static const String plateResultSegment = 'plate-result/:$plateResultParam';

  static String plateResult(GatePlateResult result) =>
      '$home/plate-result/${result.pathValue}';

  static const String kindParam = 'kind';
  static const String arrivalSegment = 'arrival/:$kindParam';

  static String arrival(GateArrivalKind kind) =>
      '$expected/arrival/${kind.pathValue}';

  static const String patrolSegment = 'patrol';
  static const String patrol = '$more/$patrolSegment';
  static const String patrolRecordedSegment = 'patrol-recorded';
  static const String patrolRecorded = '$more/$patrolRecordedSegment';
  static const String reportIssueSegment = 'report';
  static const String reportIssue = '$more/$reportIssueSegment';
  static const String helpSegment = 'help';
  static const String help = '$more/$helpSegment';
  static const String alertSegment = 'alert/:$kindParam';

  static String alert(GateAlertKind kind) => '$home/alert/${kind.pathValue}';

  static const String notificationsSegment = 'notifications';
  static const String notifications = '$home/$notificationsSegment';
  static const String emergencyAccessSegment = 'emergency-access';
  static const String emergencyAccess = '$home/$emergencyAccessSegment';

  static String residentAnswer(GateResidentAnswer answer) =>
      '$home/resident-answer/${answer.pathValue}';

  static String result(GateScanStatus status) =>
      '$home/result/${status.pathValue}';

  static String homeWithMode(GateHomeMode mode) => mode == GateHomeMode.normal
      ? home
      : '$home?$modeQuery=${mode.queryValue}';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return GateHomeScreen(
            mode: GateHomeMode.fromQuery(state.uri.queryParameters[modeQuery]));
      case 'inside':
        return AppEnv.hasBackend
            ? const StaffGateInsideScreen()
            : const GateInsideScreen();
      case 'expected':
        return AppEnv.hasBackend
            ? StaffGateExpectedScreen(
                initialFilter: state.uri.queryParameters[filterQuery])
            : const GateExpectedScreen();
      case 'log':
        return AppEnv.hasBackend
            ? const StaffGateShiftLogScreen()
            : const GateShiftLogScreen();
      case 'more':
        return const GateMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    if (segment == 'expected') {
      return [
        GoRoute(
          path: arrivalSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final kind =
                GateArrivalKind.fromPath(state.pathParameters[kindParam]);
            if (AppEnv.hasBackend && kind == GateArrivalKind.delivery) {
              return const StaffGateArrivalScreen();
            }
            return GateArrivalScreen(kind: kind);
          },
        ),
      ];
    }
    if (segment == 'more') {
      return [
        GoRoute(
          path: patrolSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffGatePatrolScreen()
              : const GatePatrolScreen(),
        ),
        GoRoute(
          path: patrolRecordedSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            final args = state.extra;
            if (AppEnv.hasBackend && args is StaffGatePatrolRecordedArgs) {
              return StaffGatePatrolRecordedScreen(args: args);
            }
            return const GatePatrolRecordedScreen();
          },
        ),
        GoRoute(
            path: helpSegment, builder: (context, state) => const HelpScreen()),
        GoRoute(
          path: reportIssueSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffGateReportIssueScreen()
              : const GateReportIssueScreen(),
        ),
      ];
    }
    if (segment != 'home') return const [];
    return [
      GoRoute(
        path: scannerSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? const StaffGateScannerScreen()
            : const GateScannerScreen(),
      ),
      GoRoute(
        path: resultSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final outcome = state.extra;
          if (outcome is GateScanOutcomeEntity) {
            return StaffGateScanResultScreen(outcome: outcome);
          }
          return GateScanResultScreen(
              status:
                  GateScanStatus.fromPath(state.pathParameters[statusParam]));
        },
      ),
      GoRoute(
        path: refuseReasonSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final outcome = state.extra;
          return outcome is GateScanOutcomeEntity
              ? StaffGateRefuseReasonScreen(outcome: outcome)
              : const GateRefuseReasonScreen();
        },
      ),
      GoRoute(
        path: waitingSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final session = state.extra;
          return session is GateWalkinSession
              ? StaffGateWaitingScreen(session: session)
              : const GateWaitingScreen();
        },
      ),
      GoRoute(
        path: residentAnswerSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final answer =
              GateResidentAnswer.fromPath(state.pathParameters[answerParam]);
          final session = state.extra;
          return session is GateWalkinSession
              ? StaffGateResidentAnswerScreen(answer: answer, session: session)
              : GateResidentAnswerScreen(answer: answer);
        },
      ),
      GoRoute(
          path: searchSegment,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffGateSearchScreen()
              : const GateSearchScreen()),
      GoRoute(
        path: plateSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? const StaffGatePlateScreen()
            : const GatePlateScreen(),
      ),
      GoRoute(
        path: plateResultSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final args = state.extra;
          if (AppEnv.hasBackend && args is StaffGatePlateResultArgs) {
            return StaffGatePlateResultScreen(args: args);
          }
          return GatePlateResultScreen(
              result: GatePlateResult.fromPath(
                  state.pathParameters[plateResultParam]));
        },
      ),
      GoRoute(
        path: alertSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final kind = GateAlertKind.fromPath(state.pathParameters[kindParam]);
          return AppEnv.hasBackend && kind == GateAlertKind.lockdown
              ? const StaffGateLockdownAlertScreen()
              : GateAlertScreen(kind: kind);
        },
      ),
      GoRoute(
          path: notificationsSegment,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffGateNotificationsScreen()
              : const GateNotificationsScreen()),
      GoRoute(
        path: emergencyAccessSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const GateEmergencyAccessScreen(),
      ),
      GoRoute(
        path: walkInSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? const StaffGateWalkInScreen()
            : const GateWalkInScreen(),
      ),
    ];
  }
}

class GateAlertScreen extends StatelessWidget {
  const GateAlertScreen({super.key, required this.kind});

  final GateAlertKind kind;

  List<GateFactEntity> get _facts {
    final officer = LocaleKeys.rolesEmergencyStaff.tr();
    return switch (kind) {
      GateAlertKind.ambulance => [
          GateFactEntity(
            icon: AppIcons.heartPulse,
            label: LocaleKeys.gateAlertCase.tr(),
            value: LocaleKeys.gateSampleMedicalVilla27.tr(),
          ),
          GateFactEntity(
            icon: AppIcons.user,
            label: LocaleKeys.gateAlertEmergencyOfficer.tr(),
            value: LocaleKeys.gateAlertOfficerOnTheWay
                .tr(namedArgs: {'name': officer}),
          ),
          GateFactEntity(
            icon: AppIcons.clock,
            label: LocaleKeys.gateAlertEta.tr(),
            value: LocaleKeys.gateAlertWithinMinutes
                .tr(namedArgs: {'count': ltrIsolate('6')}),
          ),
        ],
      GateAlertKind.lockdown => [
          GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateAlertStarted.tr(),
              value: formatClock('16:42')),
          GateFactEntity(
              icon: AppIcons.user,
              label: LocaleKeys.gateAlertAnnouncedBy.tr(),
              value: officer),
          GateFactEntity(
            icon: AppIcons.ban,
            label: LocaleKeys.gateAlertInstructions.tr(),
            value: LocaleKeys.gateSampleLockdownExitOnly.tr(),
          ),
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      body: GateAlertBody(
        icon: kind == GateAlertKind.ambulance
            ? AppIcons.ambulance
            : AppIcons.siren,
        title: kind == GateAlertKind.ambulance
            ? LocaleKeys.gateAlertAmbulanceTitle.tr()
            : LocaleKeys.gateAlertLockdownTitle.tr(),
        line: kind == GateAlertKind.ambulance
            ? LocaleKeys.gateAlertAmbulanceLine
                .tr(namedArgs: {'gate': LocaleKeys.gateGateName.tr()})
            : LocaleKeys.gateSampleLockdownReasonValue.tr(),
        facts: _facts,
      ),
      pinned: GateAlertActionsWidget(
          kind: kind, onConfirmPressed: () => context.go(GateRoutes.home)),
    );
  }
}

class GateArrivalScreen extends StatelessWidget {
  const GateArrivalScreen({super.key, required this.kind});

  final GateArrivalKind kind;

  List<GateFactEntity> get _rideFacts => [
        GateFactEntity(
            icon: AppIcons.car,
            label: LocaleKeys.gateArrivalCar.tr(),
            value: LocaleKeys.gateSampleElantra.tr()),
        GateFactEntity(
          icon: AppIcons.rectangleHorizontal,
          label: LocaleKeys.gateArrivalPlate.tr(),
          value: formatPlate(LocaleKeys.gateSamplePlateLettersC.tr(), '6612'),
        ),
        GateFactEntity(
          icon: AppIcons.user,
          label: LocaleKeys.gateArrivalDriver.tr(),
          value: LocaleKeys.gateSampleDriverName.tr(),
        ),
      ];

  GateArrivalEntity get _arrival {
    final omar = LocaleKeys.gateSampleOmarName.tr();
    final karim = LocaleKeys.gateSampleKarimName.tr();
    final rideWindow = formatTimeRange('18:30', '19:00');
    return switch (kind) {
      GateArrivalKind.rideOnTime => GateArrivalEntity(
          kind: kind,
          heroLine: LocaleKeys.gateSampleUberName.tr(),
          residentName: omar,
          explanation: LocaleKeys.gateArrivalRideHint
              .tr(namedArgs: {'minutes': ltrIsolate('4'), 'name': omar}),
          facts: [
            ..._rideFacts,
            GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateArrivalAllowedWindow.tr(),
                value: rideWindow),
          ],
        ),
      GateArrivalKind.rideOutsideWindow => GateArrivalEntity(
          kind: kind,
          heroLine: LocaleKeys.gateArrivalRideOutsideLine
              .tr(namedArgs: {'range': rideWindow}),
          residentName: omar,
          explanation:
              LocaleKeys.gateArrivalRideLateHint.tr(namedArgs: {'name': omar}),
          facts: _rideFacts,
        ),
      GateArrivalKind.truck => GateArrivalEntity(
          kind: kind,
          heroLine: LocaleKeys.gateSampleTruck1Name.tr(),
          residentName: karim,
          explanation: LocaleKeys.gateArrivalTruckHint.tr(),
          facts: [
            GateFactEntity(
              icon: AppIcons.rectangleHorizontal,
              label: LocaleKeys.gateArrivalPlate.tr(),
              value: formatPlate(
                  LocaleKeys.gateSampleTruckPlateLetters.tr(), '2277'),
            ),
            GateFactEntity(
              icon: AppIcons.mapPin,
              label: LocaleKeys.gateArrivalAllowedGate.tr(),
              value: LocaleKeys.gateSampleServiceGateOnly.tr(),
            ),
            GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateArrivalTime.tr(),
              value: formatTimeRange('10:00', '14:00'),
            ),
            GateFactEntity(
              icon: AppIcons.house,
              label: LocaleKeys.gateWaitingUnit.tr(),
              value: LocaleKeys.gateSampleFlat5bKarim.tr(),
            ),
          ],
        ),
      GateArrivalKind.delivery => GateArrivalEntity(
          kind: kind,
          heroLine: LocaleKeys.gateSampleDeliveryLine.tr(),
          residentName: karim,
          explanation:
              LocaleKeys.gateArrivalDeliveryHint.tr(namedArgs: {'name': karim}),
          facts: [
            GateFactEntity(
              icon: AppIcons.user,
              label: LocaleKeys.gateArrivalCourier.tr(),
              value: LocaleKeys.gateSampleEslamName.tr(),
            ),
            GateFactEntity(
              icon: AppIcons.house,
              label: LocaleKeys.gateWaitingUnit.tr(),
              value: LocaleKeys.gateSampleFlat5b.tr(),
            ),
            GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateArrivalTime.tr(),
                value: formatClock('18:30')),
            GateFactEntity(
              icon: AppIcons.doorOpen,
              label: LocaleKeys.gateArrivalHandover.tr(),
              value: LocaleKeys.gateSampleToTheDoor.tr(),
            ),
          ],
        ),
    };
  }

  String get _title => switch (kind) {
        GateArrivalKind.rideOnTime ||
        GateArrivalKind.rideOutsideWindow =>
          LocaleKeys.gateArrivalRideTitle.tr(),
        GateArrivalKind.truck => LocaleKeys.gateArrivalTruckTitle.tr(),
        GateArrivalKind.delivery => LocaleKeys.gateResultTitle.tr(),
      };

  @override
  Widget build(BuildContext context) {
    final arrival = _arrival;
    return AppScaffold(
      backRow: AppBackRow(title: _title),
      body: GateArrivalBody(arrival: arrival),
      pinned: GateArrivalActionsWidget(
        kind: kind,
        explanation: arrival.explanation,
        residentName: arrival.residentName,
        onAllowPressed: () => context.go(GateRoutes.home),
        onRefusePressed: () => context.go(GateRoutes.home),
        onCallPressed: () {},
      ),
    );
  }
}

class GateEmergencyAccessScreen extends StatelessWidget {
  const GateEmergencyAccessScreen({super.key});

  List<GateFactEntity> get _facts => [
        GateFactEntity(
          icon: AppIcons.user,
          label: LocaleKeys.gateEmergencyAccessRequester.tr(),
          value: LocaleKeys.gateSampleOmarOwner.tr(),
        ),
        GateFactEntity(
          icon: AppIcons.house,
          label: LocaleKeys.gateWaitingUnit.tr(),
          value: LocaleKeys.gateSampleFlat5bRented.tr(),
        ),
        GateFactEntity(
          icon: AppIcons.droplets,
          label: LocaleKeys.gateEmergencyAccessReason.tr(),
          value: LocaleKeys.gateSampleWaterLeak.tr(),
        ),
        GateFactEntity(
          icon: AppIcons.timer,
          label: LocaleKeys.gateEmergencyAccessDuration.tr(),
          value: LocaleKeys.gateSampleAccessDuration.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(
        title: LocaleKeys.gateEmergencyAccessTitle.tr(),
        trailingAction: AppCountdownChip(
          initialSeconds: 524,
          labelBuilder: (time) => LocaleKeys.gateEmergencyAccessRemaining
              .tr(namedArgs: {'time': time}),
        ),
      ),
      body: GateEmergencyAccessBody(
        heroLine: LocaleKeys.gateEmergencyAccessHeroLine.tr(
          namedArgs: {
            'name': LocaleKeys.gateSampleOmarName.tr(),
            'unit': LocaleKeys.gateSampleFlat5b.tr()
          },
        ),
        facts: _facts,
      ),
      pinned: GateEmergencyAccessActionsWidget(
        tenantName: LocaleKeys.gateSampleKarimName.tr(),
        onApprovePressed: () => context.go(GateRoutes.home),
        onRefusePressed: () => context.go(GateRoutes.home),
      ),
    );
  }
}

class GateExpectedScreen extends StatelessWidget {
  const GateExpectedScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.gateExpectedFilterVisitors.tr(),
        LocaleKeys.gateExpectedFilterWorkers.tr(),
        LocaleKeys.gateExpectedFilterRides.tr(),
        LocaleKeys.gateExpectedFilterDeliveries.tr(),
        LocaleKeys.gateExpectedFilterTrucks.tr(),
      ];

  List<GateVisitEntity> get _upcomingVisits => [
        GateVisitEntity(
          letter: LocaleKeys.gateSampleAhmedLetter.tr(),
          title: LocaleKeys.gateSampleAhmedName.tr(),
          subtitle: LocaleKeys.gateSampleAhmedLine.tr(),
          time: '16:00',
        ),
        GateVisitEntity(
          icon: AppIcons.car,
          title: LocaleKeys.gateSampleUberName.tr(),
          subtitle: LocaleKeys.gateSampleUberLine.tr(),
          time: '18:30',
        ),
        GateVisitEntity(
          icon: AppIcons.package,
          title: LocaleKeys.gateSampleMarketName.tr(),
          subtitle: LocaleKeys.gateSampleMarketLine.tr(),
          time: '18:30',
        ),
      ];

  List<GateVisitEntity> get _trucks => [
        GateVisitEntity(
          icon: AppIcons.truck,
          title: LocaleKeys.gateSampleTruck1Name.tr(),
          subtitle: LocaleKeys.gateSampleTruck1Line.tr(),
          time: '10:00',
        ),
        GateVisitEntity(
          icon: AppIcons.truck,
          title: LocaleKeys.gateSampleTruck2Name.tr(),
          subtitle: LocaleKeys.gateSampleTruck2Line.tr(),
          time: '14:00',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: GateExpectedBody(
        filters: _filters,
        upcomingVisits: _upcomingVisits,
        trucks: _trucks,
        onUpcomingPressed: (index) {
          if (index == 1) {
            context.push(GateRoutes.arrival(GateArrivalKind.rideOnTime));
          }
          if (index == 2) {
            context.push(GateRoutes.arrival(GateArrivalKind.delivery));
          }
        },
        onUpcomingLongPressed: (index) {
          if (index == 1) {
            context.push(GateRoutes.arrival(GateArrivalKind.rideOutsideWindow));
          }
        },
        onTruckPressed: (index) =>
            context.push(GateRoutes.arrival(GateArrivalKind.truck)),
      ),
    );
  }
}

class GateHomeScreen extends StatelessWidget {
  const GateHomeScreen({super.key, this.mode = GateHomeMode.normal});

  final GateHomeMode mode;

  List<GateWaitingRequestEntity> get _waitingRequests => [
        GateWaitingRequestEntity(
          letter: LocaleKeys.gateSampleWaitingLetter.tr(),
          visitorName: LocaleKeys.gateSampleWaitingVisitor.tr(),
          destination: LocaleKeys.gateSampleWaitingLine.tr(),
          secondsLeft: 78,
        ),
      ];

  List<GateDemoEventEntity> get _demoEvents => [
        GateDemoEventEntity(
            icon: AppIcons.userCheck,
            label: LocaleKeys.demoResidentApproved.tr()),
        GateDemoEventEntity(
            icon: AppIcons.userX, label: LocaleKeys.demoResidentRefused.tr()),
        GateDemoEventEntity(
            icon: AppIcons.heartPulse, label: LocaleKeys.demoMedicalCall.tr()),
        GateDemoEventEntity(
            icon: AppIcons.wrench,
            label: LocaleKeys.demoMaintenanceRequest.tr()),
        GateDemoEventEntity(
            icon: AppIcons.package, label: LocaleKeys.demoNewParcel.tr()),
        GateDemoEventEntity(
            icon: AppIcons.userPlus, label: LocaleKeys.demoNewResident.tr()),
        GateDemoEventEntity(
            icon: AppIcons.star, label: LocaleKeys.demoTaskRated.tr()),
        GateDemoEventEntity(
            icon: AppIcons.calendarPlus,
            label: LocaleKeys.demoPaidBooking.tr()),
        GateDemoEventEntity(
            icon: AppIcons.calendarX,
            label: LocaleKeys.demoBookingCancelled.tr()),
        GateDemoEventEntity(
            icon: AppIcons.idCard, label: LocaleKeys.demoLostCard.tr()),
        GateDemoEventEntity(
            icon: AppIcons.search, label: LocaleKeys.demoLostItem.tr()),
        GateDemoEventEntity(
            icon: AppIcons.rotateCcw, label: LocaleKeys.demoReset.tr()),
      ];

  String? _demoEventRoute(int index) => switch (index) {
        0 => GateRoutes.residentAnswer(GateResidentAnswer.approved),
        1 => GateRoutes.residentAnswer(GateResidentAnswer.refused),
        2 => GateRoutes.alert(GateAlertKind.ambulance),
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    if (!AppEnv.hasBackend) {
      return _buildHome(
        context,
        mode: mode,
        gateName: LocaleKeys.gateGateName.tr(),
        shiftEndTime: '14:00',
        breakEndTime: '12:30',
        coverName: LocaleKeys.gateSampleCoverName.tr(),
      );
    }
    // With a backend the break comes from the shift, not from the address.
    final myShift = serviceLocator<MyShiftCubit>();
    return BlocProvider(
      create: (_) => LoadCubit<GateHomeSnapshot>(
        loadGateHomeSnapshot,
        refreshEvery: const Duration(seconds: 8),
      )..load(),
      child: BlocConsumer<LoadCubit<GateHomeSnapshot>,
          LoadState<GateHomeSnapshot>>(
        listener: (context, snapshotState) {
          final emergencyId = snapshotState.data?.emergency?.emergencyId;
          if (emergencyId == null ||
              StaffGateLockdownAlertScreen.acknowledgedIds
                  .contains(emergencyId)) {
            return;
          }
          StaffGateLockdownAlertScreen.acknowledgedIds.add(emergencyId);
          context.push(GateRoutes.alert(GateAlertKind.lockdown));
        },
        builder: (context, snapshotState) =>
            BlocBuilder<MyShiftCubit, MyShiftState>(
          bloc: myShift,
          builder: (context, state) {
            final snapshot = snapshotState.data;
            final shift = state.shift;
            final runningBreak = state.runningBreak;
            final breakEndsAt = runningBreak?.endsAt;
            return _buildHome(
              context,
              mode: runningBreak != null
                  ? GateHomeMode.onBreak
                  : mode == GateHomeMode.offline
                      ? GateHomeMode.offline
                      : GateHomeMode.normal,
              gateName: shift?.postName ?? LocaleKeys.gateGateName.tr(),
              shiftEndTime: shift == null ? '--:--' : clockOf(shift.endsAt),
              breakEndTime:
                  breakEndsAt == null ? '--:--' : clockOf(breakEndsAt),
              coverName: null,
              onEndBreakPressed: () => _endBreak(context, myShift),
              insideCount: snapshot?.insideCounts.total ?? 0,
              expectedCount: snapshot?.expectedWithinHour ?? 0,
              hasUnreadNotifications:
                  (snapshot?.unreadNotificationsCount ?? 0) > 0,
              waitingRequests: [
                for (final walkin in snapshot?.waitingWalkins ??
                    const <GatePendingWalkinEntity>[])
                  GateWaitingRequestEntity(
                    requestId: walkin.requestId,
                    letter: firstLetter(walkin.visitorName),
                    visitorName: walkin.visitorName,
                    destination: walkin.unitName ?? '',
                    secondsLeft: walkin.secondsLeft,
                  ),
              ],
              onWaitingRequestCancelled: (request) =>
                  _cancelWalkin(context, request),
            );
          },
        ),
      ),
    );
  }

  Future<void> _cancelWalkin(
    BuildContext context,
    GateWaitingRequestEntity request,
  ) async {
    final requestId = request.requestId;
    if (requestId == null) return;
    final result = await serviceLocator<CancelWalkin>()(requestId);
    if (!context.mounted) return;
    result.match(
      context.showFailureMessage,
      (_) {
        context.showAppMessage(LocaleKeys.gateBackendRequestCancelled.tr());
        context.read<LoadCubit<GateHomeSnapshot>>().load(isSilent: true);
      },
    );
  }

  Future<void> _endBreak(BuildContext context, MyShiftCubit myShift) async {
    final failure = await myShift.endMyBreak();
    if (!context.mounted) return;
    if (failure != null) {
      context.showFailureMessage(failure);
      return;
    }
    context.go(GateRoutes.home);
  }

  Widget _buildHome(
    BuildContext context, {
    required GateHomeMode mode,
    required String gateName,
    required String shiftEndTime,
    required String breakEndTime,
    required String? coverName,
    VoidCallback? onEndBreakPressed,
    int insideCount = 42,
    int expectedCount = 9,
    bool hasUnreadNotifications = false,
    List<GateWaitingRequestEntity>? waitingRequests,
    ValueChanged<GateWaitingRequestEntity>? onWaitingRequestCancelled,
  }) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: GateHomeBody(
        mode: mode,
        staffName: StaffCompound.nameOr(
          LocaleKeys.rolesGateStaff.tr(),
          languageCode: context.locale.languageCode,
        ),
        gateName: gateName,
        shiftEndTime: shiftEndTime,
        insideCount: insideCount,
        expectedCount: expectedCount,
        hasUnreadNotifications: hasUnreadNotifications,
        waitingRequests: waitingRequests ?? _waitingRequests,
        onWaitingRequestCancelled: onWaitingRequestCancelled,
        breakEndTime: breakEndTime,
        coverName: coverName,
        pendingSyncCount: 3,
        onEndBreakPressed: onEndBreakPressed,
        onHeaderLongPressed: () => showAppFloatingSheet<void>(
          context,
          builder: (sheetContext) => GateHomeDemoPanelSheetWidget(
            events: _demoEvents,
            onEventSelected: (index) {
              Navigator.pop(sheetContext);
              final route = _demoEventRoute(index);
              if (route != null) context.push(route);
            },
          ),
        ),
      ),
    );
  }
}

class GateInsideScreen extends StatelessWidget {
  const GateInsideScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.gateInsideFilterAll.tr(namedArgs: {'count': '42'}),
        LocaleKeys.gateInsideFilterVisitors.tr(namedArgs: {'count': '12'}),
        LocaleKeys.gateInsideFilterWorkers.tr(namedArgs: {'count': '8'}),
        LocaleKeys.gateInsideFilterCars.tr(namedArgs: {'count': '15'}),
        LocaleKeys.gateInsideFilterDeliveries.tr(namedArgs: {'count': '7'}),
      ];

  List<GateVisitEntity> get _visits => [
        GateVisitEntity(
          letter: LocaleKeys.gateSampleDinaLetter.tr(),
          title: LocaleKeys.gateSampleDinaName.tr(),
          subtitle: LocaleKeys.gateSampleDinaInsideLine.tr(),
          time: LocaleKeys.gateSampleHours6.tr(),
          isLate: true,
        ),
        GateVisitEntity(
          letter: LocaleKeys.gateSampleAhmedLetter.tr(),
          title: LocaleKeys.gateSampleAhmedName.tr(),
          subtitle: LocaleKeys.gateSampleAhmedLine.tr(),
          time: LocaleKeys.gateSampleHour1.tr(),
        ),
        GateVisitEntity(
          letter: LocaleKeys.gateSampleRaniaLetter.tr(),
          title: LocaleKeys.gateSampleRaniaName.tr(),
          subtitle: LocaleKeys.gateSampleRaniaInsideLine.tr(),
          time: LocaleKeys.gateSampleHours3.tr(),
        ),
        GateVisitEntity(
          icon: AppIcons.car,
          title: LocaleKeys.gateSampleTucsonName.tr(),
          subtitle: LocaleKeys.gateSampleTucsonLine.tr(),
          time: LocaleKeys.gateSampleHours5.tr(),
        ),
        GateVisitEntity(
          icon: AppIcons.package,
          title: LocaleKeys.gateSampleCourierName.tr(),
          subtitle: LocaleKeys.gateSampleCourierLine.tr(),
          time: LocaleKeys.gateSampleMinutes20.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: GateInsideBody(
          totalCount: 42,
          filters: _filters,
          visits: _visits),
    );
  }
}

class GateMoreScreen extends StatelessWidget {
  const GateMoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.light,
      hasTabBar: true,
      body: AppEnv.hasBackend
          ? GateMoreBody(
              shiftEndTime: switch (
                  serviceLocator<MyShiftCubit>().state.shift?.endsAt) {
                final endsAt? => clockOf(endsAt),
                null => '--:--',
              },
            )
          : GateMoreBody(
              nextPatrolTime: '15:00',
              coverName: LocaleKeys.gateSampleCoverName.tr(),
              nextShiftName: LocaleKeys.gateSampleNextShiftName.tr(),
              shiftEndTime: '14:00',
            ),
    );
  }
}

class GateNotificationsScreen extends StatelessWidget {
  const GateNotificationsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.notificationsUnread
            .tr(namedArgs: {'count': ltrIsolate('3')}),
      ];

  List<GateNotificationSectionEntity> get _sections => [
        GateNotificationSectionEntity(
          title: LocaleKeys.commonToday.tr(),
          linkLabel: LocaleKeys.notificationsMarkAllRead.tr(),
          items: [
            GateNotificationEntity(
              icon: AppIcons.userCheck,
              title: LocaleKeys.gateSampleN1Title.tr(),
              line: LocaleKeys.gateSampleN1Line.tr(),
              time: LocaleKeys.gateSampleMinutes5.tr(),
              isUnread: true,
            ),
            GateNotificationEntity(
              icon: AppIcons.car,
              title: LocaleKeys.gateSampleN2Title.tr(),
              line: LocaleKeys.gateSampleN2Line.tr(),
              time: LocaleKeys.gateSampleMinutes12.tr(),
              isUnread: true,
            ),
            GateNotificationEntity(
              icon: AppIcons.truck,
              title: LocaleKeys.gateSampleN3Title.tr(),
              line: LocaleKeys.gateSampleN3Line.tr(),
              time: formatClock('08:10'),
              isUnread: true,
            ),
            GateNotificationEntity(
              icon: AppIcons.package,
              title: LocaleKeys.gateSampleN4Title.tr(),
              line: LocaleKeys.gateSampleN4Line.tr(),
              time: formatClock('07:45'),
            ),
          ],
        ),
        GateNotificationSectionEntity(
          title: LocaleKeys.notificationsYesterday.tr(),
          items: [
            GateNotificationEntity(
              icon: AppIcons.shieldCheck,
              title: LocaleKeys.gateSampleN5Title.tr(),
              line: LocaleKeys.gateSampleN5Line.tr(),
              time: formatClock('22:40'),
            ),
            GateNotificationEntity(
              icon: AppIcons.ban,
              title: LocaleKeys.gateSampleN6Title.tr(),
              line: LocaleKeys.gateSampleN6Line.tr(),
              time: formatClock('18:05'),
            ),
          ],
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      backRow: AppBackRow(title: LocaleKeys.commonNotifications.tr()),
      body: GateNotificationsBody(filters: _filters, sections: _sections),
    );
  }
}

class GatePatrolRecordedScreen extends StatelessWidget {
  const GatePatrolRecordedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.light,
      backRow: AppBackRow(
        title: LocaleKeys.gatePatrolTitle.tr(),
        trailingAction:
            const GatePatrolProgressChipWidget(doneCount: 5, totalCount: 9),
      ),
      body: GatePatrolRecordedBody(
        pointNumber: 5,
        pointName: LocaleKeys.gateSampleStairs5.tr(),
        recordedAt: '22:39',
        nextPointName: LocaleKeys.gateSampleZoneBWall.tr(),
        distanceMeters: 240,
        remainingPoints: 4,
      ),
      pinned: GatePatrolRecordedActionsWidget(
        onNextPressed: () => context.pushReplacement(GateRoutes.patrol),
        onIssuePressed: () => context.push(GateRoutes.reportIssue),
      ),
    );
  }
}

class GatePatrolScreen extends StatelessWidget {
  const GatePatrolScreen({super.key});

  GatePatrolPointEntity get _point => GatePatrolPointEntity(
        number: 5,
        name: LocaleKeys.gateSampleStairs5.tr(),
        checkFor: LocaleKeys.gateSampleStairsCheck.tr(),
        distanceMeters: 180,
        nextPointName: LocaleKeys.gateSampleZoneBWall.tr(),
        doneCount: 4,
        totalCount: 9,
      );

  @override
  Widget build(BuildContext context) {
    final point = _point;
    return AppScaffold(
      surface: AppSurface.light,
      backRow: AppBackRow(
        title: LocaleKeys.gatePatrolTitle.tr(),
        trailingAction: GatePatrolProgressChipWidget(
            doneCount: point.doneCount, totalCount: point.totalCount),
      ),
      body: GatePatrolBody(point: point),
      pinned: GatePatrolActionsWidget(
        onScanPressed: () => context.pushReplacement(GateRoutes.patrolRecorded),
        onCantFindPressed: () {},
      ),
    );
  }
}

class GatePlateResultScreen extends StatelessWidget {
  const GatePlateResultScreen({super.key, required this.result});

  final GatePlateResult result;

  bool get _isRegistered => result == GatePlateResult.registered;

  GatePlateEntity get _plate => _isRegistered
      ? GatePlateEntity(
          letters: LocaleKeys.gateSamplePlateLettersA.tr(), digits: '4821')
      : GatePlateEntity(
          letters: LocaleKeys.gateSamplePlateLettersUnknown.tr(),
          digits: '3051');

  GateResidentEntity get _owner => GateResidentEntity(
        letter: LocaleKeys.gateSampleOmarLetter.tr(),
        name: LocaleKeys.gateSampleOmarName.tr(),
        line: LocaleKeys.gateSampleOmarUnitLine.tr(),
      );

  List<GateFactEntity> get _facts => [
        GateFactEntity(
          icon: AppIcons.squareParking,
          label: LocaleKeys.gateResultParkingSpot.tr(),
          value: LocaleKeys.gateSampleGarageSpot.tr(),
        ),
        GateFactEntity(
          icon: AppIcons.car,
          label: LocaleKeys.gateResultUnitCarsInside.tr(),
          value: LocaleKeys.gateResultCarsCount.tr(
              namedArgs: {'inside': ltrIsolate('2'), 'total': ltrIsolate('3')}),
        ),
        GateFactEntity(
          icon: AppIcons.logOut,
          label: LocaleKeys.gatePlateLastExit.tr(),
          value: LocaleKeys.gatePlateTodayAt
              .tr(namedArgs: {'time': formatClock('07:55')}),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final owner = _owner;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gatePlateResultTitle.tr()),
      body: GatePlateResultBody(
        result: result,
        plate: _plate,
        carName: LocaleKeys.gateSampleCorolla.tr(),
        owner: owner,
        facts: _facts,
      ),
      pinned: GatePlateResultActionsWidget(
        result: result,
        ownerName: owner.name,
        onPrimaryPressed: _isRegistered
            ? () => context.go(GateRoutes.home)
            : () => context.pushReplacement(GateRoutes.walkIn),
        onSecondaryPressed: () {},
      ),
    );
  }
}

class GatePlateScreen extends StatelessWidget {
  const GatePlateScreen({super.key});

  List<GatePlateEntity> get _recentPlates => [
        GatePlateEntity(
            letters: LocaleKeys.gateSamplePlateLettersA.tr(), digits: '4821'),
        GatePlateEntity(
            letters: LocaleKeys.gateSamplePlateLettersB.tr(), digits: '1192'),
        GatePlateEntity(
            letters: LocaleKeys.gateSamplePlateLettersC.tr(), digits: '6612'),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gatePlateTitle.tr()),
      body: GatePlateBody(recentPlates: _recentPlates),
      pinned: GatePlateSearchActionsWidget(
        onSearchPressed: () =>
            context.push(GateRoutes.plateResult(GatePlateResult.registered)),
        onUnknownPreview: () =>
            context.push(GateRoutes.plateResult(GatePlateResult.unknown)),
      ),
    );
  }
}

class GateRefuseReasonScreen extends StatelessWidget {
  const GateRefuseReasonScreen({super.key});

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.idCard,
          title: LocaleKeys.gateRefuseReasonIdMismatch.tr(),
          line: LocaleKeys.gateRefuseReasonIdMismatchLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.userX,
          title: LocaleKeys.gateRefuseReasonResidentBlocked.tr(),
          line: LocaleKeys.gateRefuseReasonResidentBlockedLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleEllipsis,
          title: LocaleKeys.gateRefuseReasonOther.tr(),
          line: LocaleKeys.gateRefuseReasonOtherLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gateRefuseReasonTitle.tr()),
      body: GateRefuseReasonBody(
        personLetter: LocaleKeys.gateSampleAhmedLetter.tr(),
        personName: LocaleKeys.gateSampleAhmedName.tr(),
        personLine: LocaleKeys.gateSampleAhmedLine.tr(),
        reasons: _reasons,
      ),
      pinned: GateRefuseReasonActionsWidget(
        residentName: LocaleKeys.gateSampleOmarName.tr(),
        onLogPressed: () => context.go(GateRoutes.home),
      ),
    );
  }
}

class GateReportIssueScreen extends StatelessWidget {
  const GateReportIssueScreen({super.key});

  List<AppChoiceData> get _issues => [
        AppChoiceData(
          icon: AppIcons.doorOpen,
          title: LocaleKeys.gateReportOpenDoor.tr(),
          line: LocaleKeys.gateReportOpenDoorLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.lightbulbOff,
          title: LocaleKeys.gateReportLightOut.tr(),
          line: LocaleKeys.gateReportLightOutLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.eye,
          title: LocaleKeys.gateReportSuspicious.tr(),
          line: LocaleKeys.gateReportSuspiciousLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleEllipsis,
          title: LocaleKeys.gateReportOther.tr(),
          line: LocaleKeys.gateReportOtherLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gateReportTitle.tr()),
      body: GateReportIssueBody(
          locationName: LocaleKeys.gateSampleStairs5.tr(), issues: _issues),
      pinned: GateReportIssueActionsWidget(
        supervisorName: LocaleKeys.rolesSecurityStaff.tr(),
        onSendPressed: () => context.pop(),
      ),
    );
  }
}

class GateResidentAnswerScreen extends StatelessWidget {
  const GateResidentAnswerScreen({super.key, required this.answer});

  final GateResidentAnswer answer;

  GateVisitRequestEntity get _request => GateVisitRequestEntity(
        visitorLetter: LocaleKeys.gateSampleMostafaLetter.tr(),
        visitorName: LocaleKeys.gateSampleMostafaName.tr(),
        visitorLine: LocaleKeys.gateSampleMostafaVisitLine.tr(),
        residentName: LocaleKeys.gateSampleOmarName.tr(),
        residentPhone: '01012345627',
        unit: LocaleKeys.gateSampleVilla27.tr(),
        note: LocaleKeys.gateSampleAcTechnician.tr(),
      );

  List<GateFactEntity> _facts(GateVisitRequestEntity request) =>
      switch (answer) {
        GateResidentAnswer.approved => [
            GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateAnswerApprovalTime.tr(),
                value: formatClock('16:05')),
            GateFactEntity(
                icon: AppIcons.pencil,
                label: LocaleKeys.gateWaitingNote.tr(),
                value: request.note),
          ],
        GateResidentAnswer.refused => [
            GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateAnswerRefusalTime.tr(),
                value: formatClock('16:06')),
            GateFactEntity(
                icon: AppIcons.house,
                label: LocaleKeys.gateWaitingUnit.tr(),
                value: request.unit),
          ],
        GateResidentAnswer.noAnswer => [
            GateFactEntity(
                icon: AppIcons.user,
                label: LocaleKeys.gateWaitingVisitor.tr(),
                value: request.visitorName),
            GateFactEntity(
                icon: AppIcons.house,
                label: LocaleKeys.gateWaitingUnit.tr(),
                value: request.unit),
            GateFactEntity(
              icon: AppIcons.phone,
              label: LocaleKeys.gateAnswerResidentPhone.tr(),
              value: formatPhone(request.residentPhone),
            ),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final request = _request;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gateAnswerTitle.tr()),
      body: GateResidentAnswerBody(
          answer: answer, request: request, facts: _facts(request)),
      pinned: GateResidentAnswerActionsWidget(
        answer: answer,
        residentName: request.residentName,
        onPrimaryPressed: switch (answer) {
          GateResidentAnswer.approved => () => context.go(GateRoutes.home),
          GateResidentAnswer.refused => () => context.go(GateRoutes.scanner),
          GateResidentAnswer.noAnswer => () {},
        },
        onSecondaryPressed: () => context.go(GateRoutes.home),
      ),
    );
  }
}

class GateScanResultScreen extends StatelessWidget {
  const GateScanResultScreen({super.key, required this.status});

  final GateScanStatus status;

  GateFactEntity get _gateFact => GateFactEntity(
        icon: AppIcons.mapPin,
        label: LocaleKeys.gateResultGateLabel.tr(),
        value: LocaleKeys.gateSampleMainGate.tr(),
      );

  GateScanResultEntity get _result => switch (status) {
        GateScanStatus.allowed => GateScanResultEntity(
            status: status,
            reason: LocaleKeys.gateSampleOneTimeVisit.tr(),
            personLetter: LocaleKeys.gateSampleAhmedLetter.tr(),
            personName: LocaleKeys.gateSampleAhmedName.tr(),
            personLine: LocaleKeys.gateSampleAhmedLine.tr(),
            residentName: LocaleKeys.gateSampleOmarName.tr(),
            facts: [
              GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateResultAllowedTime.tr(),
                value: formatTimeRange('16:00', '20:00'),
              ),
              _gateFact,
            ],
          ),
        GateScanStatus.refused => GateScanResultEntity(
            status: status,
            reason: LocaleKeys.gateSamplePassExpired.tr(),
            personLetter: LocaleKeys.gateSampleTarekLetter.tr(),
            personName: LocaleKeys.gateSampleTarekName.tr(),
            personLine: LocaleKeys.gateSampleTarekResultLine.tr(),
            residentName: LocaleKeys.gateSampleSaraName.tr(),
            facts: [
              GateFactEntity(
                icon: AppIcons.calendarX,
                label: LocaleKeys.gateResultPassEnded.tr(),
                value: LocaleKeys.gateResultYesterdayAt
                    .tr(namedArgs: {'time': formatClock('20:00')}),
              ),
              _gateFact,
            ],
          ),
        GateScanStatus.worker => GateScanResultEntity(
            status: status,
            reason: LocaleKeys.gateSampleWorkerReason.tr(),
            personLetter: LocaleKeys.gateSampleRaniaLetter.tr(),
            personName: LocaleKeys.gateSampleRaniaName.tr(),
            personLine: LocaleKeys.gateSampleRaniaResultLine.tr(),
            residentName: LocaleKeys.gateSampleOmarName.tr(),
            facts: [
              GateFactEntity(
                icon: AppIcons.calendarDays,
                label: LocaleKeys.gateResultWorkDays.tr(),
                value: LocaleKeys.gateSampleWorkDaysValue.tr(),
              ),
              GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateResultWorkHours.tr(),
                value: formatTimeRange('9:00', '17:00'),
              ),
              GateFactEntity(
                icon: AppIcons.calendarCheck,
                label: LocaleKeys.gateResultValidUntil.tr(),
                value: LocaleKeys.gateSampleValidUntilValue.tr(),
              ),
            ],
          ),
        GateScanStatus.resident => GateScanResultEntity(
            status: status,
            reason: LocaleKeys.gateSampleResidentVilla27.tr(),
            personLetter: LocaleKeys.gateSampleOmarLetter.tr(),
            personName: LocaleKeys.gateSampleOmarName.tr(),
            personLine: LocaleKeys.gateSampleOmarUnitLine.tr(),
            facts: [
              GateFactEntity(
                icon: AppIcons.car,
                label: LocaleKeys.gateResultUnitCarsInside.tr(),
                value: LocaleKeys.gateResultCarsCount.tr(namedArgs: {
                  'inside': ltrIsolate('2'),
                  'total': ltrIsolate('3')
                }),
              ),
              GateFactEntity(
                icon: AppIcons.squareParking,
                label: LocaleKeys.gateResultParkingSpot.tr(),
                value: LocaleKeys.gateSampleParkingValue.tr(),
              ),
            ],
          ),
        GateScanStatus.lockdown => GateScanResultEntity(
            status: status,
            reason: LocaleKeys.gateSampleLockdownExitOnly.tr(),
            facts: [
              GateFactEntity(
                icon: AppIcons.flame,
                label: LocaleKeys.gateResultLockdownReason.tr(),
                value: LocaleKeys.gateSampleLockdownReasonValue.tr(),
              ),
              GateFactEntity(
                icon: AppIcons.clock,
                label: LocaleKeys.gateResultLockdownStarted.tr(),
                value: formatClock('16:42'),
              ),
              GateFactEntity(
                icon: AppIcons.user,
                label: LocaleKeys.gateResultLockdownBy.tr(),
                value: LocaleKeys.rolesEmergencyStaff.tr(),
              ),
            ],
          ),
      };

  String _explanation(GateScanResultEntity result) => switch (status) {
        GateScanStatus.allowed => LocaleKeys.gateResultAllowedHint
            .tr(namedArgs: {'name': result.residentName ?? ''}),
        GateScanStatus.refused => LocaleKeys.gateSampleSaraRenewHint.tr(),
        GateScanStatus.worker => LocaleKeys.gateSampleWorkerHint.tr(),
        GateScanStatus.resident => LocaleKeys.gateResultResidentHint.tr(),
        GateScanStatus.lockdown => LocaleKeys.gateResultLockdownHint.tr(),
      };

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final returnsToScanner =
        status == GateScanStatus.resident || status == GateScanStatus.lockdown;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gateResultTitle.tr()),
      body: GateScanResultBody(result: result),
      pinned: GateScanResultActionsWidget(
        status: status,
        explanation: _explanation(result),
        residentName: result.residentName,
        onPrimaryPressed: returnsToScanner
            ? () => context.pop()
            : () => context.go(GateRoutes.home),
        onSecondaryPressed: status.isAllowed
            ? () => context.push(GateRoutes.refuseReason)
            : () {},
      ),
    );
  }
}

class GateScannerScreen extends StatelessWidget {
  const GateScannerScreen({super.key});

  List<GateDemoPassEntity> get _demoPasses => [
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleAhmedLetter.tr(),
          name: LocaleKeys.gateSampleAhmedName.tr(),
          line: LocaleKeys.gateSampleOneTimeVilla.tr(),
          status: GateScanStatus.allowed,
        ),
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleTarekLetter.tr(),
          name: LocaleKeys.gateSampleTarekName.tr(),
          line: LocaleKeys.gateSampleTarekPassLine.tr(),
          status: GateScanStatus.refused,
        ),
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleDinaLetter.tr(),
          name: LocaleKeys.gateSampleDinaName.tr(),
          line: LocaleKeys.gateSampleDinaPassLine.tr(),
          status: GateScanStatus.refused,
        ),
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleLailaLetter.tr(),
          name: LocaleKeys.gateSampleLailaName.tr(),
          line: LocaleKeys.gateSampleLailaPassLine.tr(),
          status: GateScanStatus.refused,
        ),
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleRaniaLetter.tr(),
          name: LocaleKeys.gateSampleRaniaName.tr(),
          line: LocaleKeys.gateSampleRaniaPassLine.tr(),
          status: GateScanStatus.worker,
        ),
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleOmarLetter.tr(),
          name: LocaleKeys.gateSampleOmarName.tr(),
          line: LocaleKeys.gateSampleResidentVilla27.tr(),
          status: GateScanStatus.resident,
        ),
        GateDemoPassEntity(
          letter: LocaleKeys.gateSampleMazenLetter.tr(),
          name: LocaleKeys.gateSampleMazenName.tr(),
          line: LocaleKeys.gateSampleMazenPassLine.tr(),
          status: GateScanStatus.resident,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      backRow: AppBackRow(
        title: LocaleKeys.gateScannerTitle.tr(),
        trailingAction: const AppFlashlightButton(),
      ),
      body: GateScannerBody(
        onCodeScanned: () => showAppFloatingSheet<void>(
          context,
          builder: (sheetContext) => GateScannerDemoPassesSheetWidget(
            passes: _demoPasses,
            onPassSelected: (pass) {
              Navigator.pop(sheetContext);
              context.push(GateRoutes.result(pass.status));
            },
          ),
        ),
        onLockdownPreview: () =>
            context.push(GateRoutes.result(GateScanStatus.lockdown)),
      ),
    );
  }
}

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

class GateShiftLogScreen extends StatelessWidget {
  const GateShiftLogScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.gateLogFilterEntries.tr(),
        LocaleKeys.gateLogFilterRefusals.tr(),
        LocaleKeys.gateLogFilterManual.tr(),
      ];

  List<GateVisitEntity> get _entries => [
        GateVisitEntity(
          icon: AppIcons.logIn,
          title: LocaleKeys.gateSampleMostafaName.tr(),
          subtitle: LocaleKeys.gateSampleMostafaLine.tr(),
          time: '16:06',
        ),
        GateVisitEntity(
          icon: AppIcons.logIn,
          title: LocaleKeys.gateSampleAhmedName.tr(),
          subtitle: LocaleKeys.gateSampleAhmedLogLine.tr(),
          time: '16:02',
        ),
        GateVisitEntity(
          icon: AppIcons.ban,
          title: LocaleKeys.gateSampleTarekName.tr(),
          subtitle: LocaleKeys.gateSampleTarekLine.tr(),
          time: '15:48',
        ),
        GateVisitEntity(
          icon: AppIcons.ban,
          title: LocaleKeys.gateSampleDinaName.tr(),
          subtitle: LocaleKeys.gateSampleDinaLogLine.tr(),
          time: '12:30',
        ),
        GateVisitEntity(
          icon: AppIcons.logIn,
          title: LocaleKeys.gateSampleRaniaName.tr(),
          subtitle: LocaleKeys.gateSampleRaniaLogLine.tr(),
          time: '09:04',
        ),
        GateVisitEntity(
          icon: AppIcons.car,
          title: LocaleKeys.gateSampleOmarName.tr(),
          subtitle: LocaleKeys.gateSampleOmarLine.tr(),
          time: '08:40',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: GateShiftLogBody(
        entriesCount: 128,
        refusalsCount: 2,
        shiftStartTime: '06:00',
        filters: _filters,
        entries: _entries,
      ),
    );
  }
}

class GateWaitingScreen extends StatelessWidget {
  const GateWaitingScreen({super.key});

  GateVisitRequestEntity get _request => GateVisitRequestEntity(
        visitorLetter: LocaleKeys.gateSampleMostafaLetter.tr(),
        visitorName: LocaleKeys.gateSampleMostafaName.tr(),
        visitorLine: LocaleKeys.gateSampleMostafaVisitLine.tr(),
        residentName: LocaleKeys.gateSampleOmarName.tr(),
        residentPhone: '01012345627',
        unit: LocaleKeys.gateSampleVilla27.tr(),
        note: LocaleKeys.gateSampleAcTechnician.tr(),
      );

  @override
  Widget build(BuildContext context) {
    final request = _request;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gateWaitingTitle.tr()),
      body: GateWaitingBody(
        request: request,
        deliveredLine: LocaleKeys.gateSampleOmarDelivered.tr(),
        totalSeconds: 120,
        initialSeconds: 78,
        onTimeUp: () => context.pushReplacement(
            GateRoutes.residentAnswer(GateResidentAnswer.noAnswer)),
        onApprovedPreview: () => context.pushReplacement(
            GateRoutes.residentAnswer(GateResidentAnswer.approved)),
        onRefusedPreview: () => context.pushReplacement(
            GateRoutes.residentAnswer(GateResidentAnswer.refused)),
      ),
      pinned: GateWaitingActionsWidget(
        residentName: request.residentName,
        onCallPressed: () {},
        onCancelPressed: () => context.go(GateRoutes.home),
      ),
    );
  }
}

class GateWalkInScreen extends StatelessWidget {
  const GateWalkInScreen({super.key});

  GateResidentEntity get _resident => GateResidentEntity(
        letter: LocaleKeys.gateSampleOmarLetter.tr(),
        name: LocaleKeys.gateSampleOmarName.tr(),
        line: LocaleKeys.gateSampleOmarUnitLine.tr(),
      );

  List<String> get _previousVisitors =>
      [LocaleKeys.gateSampleAhmedName.tr(), LocaleKeys.gateSampleDinaName.tr()];

  @override
  Widget build(BuildContext context) {
    final resident = _resident;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gateWalkInTitle.tr()),
      body: GateWalkInBody(
          resident: resident, previousVisitors: _previousVisitors),
      pinned: GateWalkInSendActionsWidget(
        residentName: resident.name,
        onSendPressed: () => context.pushReplacement(GateRoutes.waiting),
      ),
    );
  }
}

class StaffGateArrivalScreen extends StatelessWidget {
  const StaffGateArrivalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.gateResultTitle.tr());
    return AppLoadView<List<GateExpectedCourierEntity>>(
      load: () => GateBackendContext.withCompound(
        (compoundId) => serviceLocator<GetExpectedCouriers>()(compoundId),
      ),
      backRow: backRow,
      builder: (context, couriers, reload) {
        final courier = couriers.firstOrNull;
        if (courier == null) {
          return AppScaffold(
            backRow: backRow,
            body: AppStatusBody.message(
              icon: AppIcons.package,
              title: LocaleKeys.gateBackendNoExpectedCouriers.tr(),
              line: '',
            ),
          );
        }
        final windowEnd = courier.windowEndsAt == null
            ? '--'
            : formatClock(clockOf(courier.windowEndsAt!));
        final arrival = GateArrivalEntity(
          kind: GateArrivalKind.delivery,
          heroLine: courier.shopName ?? courier.courierName,
          residentName: courier.courierName,
          explanation: LocaleKeys.gateArrivalDeliveryHint
              .tr(namedArgs: {'name': courier.courierName}),
          facts: [
            GateFactEntity(
              icon: AppIcons.user,
              label: LocaleKeys.gateArrivalCourier.tr(),
              value: courier.courierName,
            ),
            if (courier.shopName case final shop?)
              GateFactEntity(
                icon: AppIcons.store,
                label: LocaleKeys.deskNewParcelCarrier.tr(),
                value: shop,
              ),
            GateFactEntity(
              icon: AppIcons.package,
              label: LocaleKeys.gateArrivalHandover.tr(),
              value: LocaleKeys.gateBackendCourierDeliveriesCount.tr(
                  namedArgs: {
                    'count': ltrIsolate('${courier.deliveriesCount}')
                  }),
            ),
            GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateArrivalTime.tr(),
              value: windowEnd,
            ),
          ],
        );
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: GateArrivalBody(arrival: arrival),
            pinned: GateArrivalActionsWidget(
              kind: GateArrivalKind.delivery,
              explanation: arrival.explanation,
              residentName: arrival.residentName,
              onAllowPressed: isBusy
                  ? null
                  : () => send(
                        () => GateBackendContext.withGate(
                          (gateId) => serviceLocator<RecordCourierExit>()(
                            RecordCourierExitParams(
                              gateId: gateId,
                              courierId: courier.courierId,
                            ),
                          ),
                        ),
                        onSuccess: (_) {
                          context.showAppMessage(
                              LocaleKeys.gateBackendCourierExitDone.tr());
                          context.go(GateRoutes.home);
                        },
                      ),
              onRefusePressed: () => context.pop(),
              onCallPressed: () {},
            ),
          ),
        );
      },
    );
  }
}

/// «الزيارات المتوقعة» with a backend: `expected_arrivals` (next 3 hours),
/// with trucks in their own section. The chosen filter chip lives in a
/// [SelectionCubit], started from the route's `?filter=`.
class StaffGateExpectedScreen extends StatelessWidget {
  const StaffGateExpectedScreen({super.key, this.initialFilter});

  /// `?filter=` of the route: visitors, workers, rides, deliveries, trucks.
  final String? initialFilter;

  static const filterKeys = [
    'all',
    'visitors',
    'workers',
    'rides',
    'deliveries',
    'trucks'
  ];

  static int _indexOf(String? filterKey) {
    final index = filterKeys.indexOf(filterKey ?? '');
    return index < 0 ? 0 : index;
  }

  static bool _matches(GateExpectedPassEntity pass, int filter) =>
      switch (filter) {
        1 => const ['guest', 'booking_guest', 'vehicle', 'emergency_access']
            .contains(pass.kind),
        2 => pass.kind == 'worker',
        3 => pass.kind == 'ride',
        4 => const ['delivery', 'market_delivery', 'courier']
            .contains(pass.kind),
        _ => true,
      };

  static GateVisitEntity _visitOf(GateExpectedPassEntity pass) {
    final title = pass.visitorName ??
        pass.provider ??
        pass.vehicleModel ??
        GateBackendTexts.kind(pass.isTruck ? 'truck' : pass.kind);
    final icon = pass.isTruck
        ? AppIcons.truck
        : pass.kind == 'guest'
            ? null
            : GateBackendTexts.kindIcon(pass.kind);
    final at = pass.expectedAt ?? pass.windowStartsAt;
    return GateVisitEntity(
      letter: icon == null ? firstLetter(title) : null,
      icon: icon,
      title: title,
      subtitle: pass.noteToGuard ??
          GateBackendTexts.kindAndUnit(pass.kind, pass.unitName),
      time: at == null ? '' : clockOf(at),
    );
  }

  @override
  Widget build(BuildContext context) {
    // A new route filter (the delivery button) starts a new selection.
    return BlocProvider(
      key: ValueKey(initialFilter),
      create: (_) => SelectionCubit(_indexOf(initialFilter)),
      child: AppLoadView<List<GateExpectedPassEntity>>(
        load: () => GateBackendContext.withCompound(
            (compoundId) => serviceLocator<GetExpectedArrivals>()(compoundId)),
        hasTabBar: true,
        refreshEvery: const Duration(minutes: 1),
        builder: (context, passes, reload) =>
            BlocBuilder<SelectionCubit, int>(
          builder: (context, filter) => _buildList(context, passes, filter),
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<GateExpectedPassEntity> passes,
    int filter,
  ) {
    final upcomingPasses = [
      for (final pass in passes)
        if (!pass.isTruck && filter != 5 && _matches(pass, filter)) pass
    ];
    final upcoming = [for (final pass in upcomingPasses) _visitOf(pass)];
    final trucks = [
      for (final pass in passes)
        if (pass.isTruck && (filter == 0 || filter == 5)) _visitOf(pass)
    ];
    return AppScaffold(
      hasTabBar: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateExpectedBody(
            filters: [
              LocaleKeys.commonAll.tr(),
              LocaleKeys.gateExpectedFilterVisitors.tr(),
              LocaleKeys.gateExpectedFilterWorkers.tr(),
              LocaleKeys.gateExpectedFilterRides.tr(),
              LocaleKeys.gateExpectedFilterDeliveries.tr(),
              LocaleKeys.gateExpectedFilterTrucks.tr(),
            ],
            upcomingVisits: upcoming,
            trucks: trucks,
            initialFilterIndex: filter,
            onFilterSelected: context.read<SelectionCubit>().select,
            onUpcomingPressed: (index) {
              final pass = upcomingPasses[index];
              if (pass.kind == 'delivery' || pass.kind == 'courier') {
                context.push(GateRoutes.arrival(GateArrivalKind.delivery));
              }
            },
          ),
          if (passes.isEmpty)
            AppStatusBody.message(
              icon: AppIcons.calendarClock,
              title: LocaleKeys.gateBackendNothingExpected.tr(),
              line: LocaleKeys.gateBackendNothingExpectedLine.tr(),
            ),
        ],
      ),
    );
  }
}

typedef _InsideBoard = (GateInsideCountsEntity, List<GateInsideEntryEntity>);

/// «داخل الكمبوند» with a backend: `inside_now` and `inside_now_counts`.
/// There is no check-out: people leave the list when their time ends.
/// The over-time banner and «متأخر» marks were taken out on request. The
/// chosen filter chip lives in a [SelectionCubit].
class StaffGateInsideScreen extends StatelessWidget {
  const StaffGateInsideScreen({super.key});

  /// Index 0 is all, then the chips in order: visitors, workers, cars,
  /// deliveries.
  static const _filterCategories = [
    null,
    GateInsideCategory.visitors,
    GateInsideCategory.workers,
    GateInsideCategory.cars,
    GateInsideCategory.deliveries,
  ];

  static ResultFuture<_InsideBoard> _load() =>
      GateBackendContext.withCompound((compoundId) async {
        final counts = serviceLocator<GetInsideNowCounts>()(compoundId);
        final entries = serviceLocator<GetInsideNow>()(compoundId);
        final countsResult = await counts;
        final entriesResult = await entries;
        final failure = countsResult.getLeft().toNullable() ??
            entriesResult.getLeft().toNullable();
        if (failure != null) return Left(failure);
        return Right((
          countsResult.getOrElse((_) => const GateInsideCountsEntity()),
          entriesResult.getOrElse((_) => const []),
        ));
      });

  static IconData? _iconOf(GateInsideCategory category) => switch (category) {
        GateInsideCategory.cars => AppIcons.car,
        GateInsideCategory.deliveries => AppIcons.package,
        GateInsideCategory.workers || GateInsideCategory.visitors => null,
      };

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SelectionCubit(),
      child: AppLoadView<_InsideBoard>(
        load: _load,
        hasTabBar: true,
        refreshEvery: const Duration(seconds: 30),
        builder: (context, board, reload) =>
            BlocBuilder<SelectionCubit, int>(
          builder: (context, filter) =>
              _buildBoard(context, board, filter),
        ),
      ),
    );
  }

  Widget _buildBoard(BuildContext context, _InsideBoard board, int filter) {
    final (counts, entries) = board;
    final category = _filterCategories[filter];
    return AppScaffold(
      hasTabBar: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateInsideBody(
            totalCount: counts.total,
            onFilterSelected: context.read<SelectionCubit>().select,
            filters: [
              LocaleKeys.gateInsideFilterAll
                  .tr(namedArgs: {'count': ltrIsolate('${counts.total}')}),
              LocaleKeys.gateInsideFilterVisitors.tr(
                  namedArgs: {'count': ltrIsolate('${counts.visitors}')}),
              LocaleKeys.gateInsideFilterWorkers.tr(
                  namedArgs: {'count': ltrIsolate('${counts.workers}')}),
              LocaleKeys.gateInsideFilterCars
                  .tr(namedArgs: {'count': ltrIsolate('${counts.cars}')}),
              LocaleKeys.gateInsideFilterDeliveries.tr(
                  namedArgs: {'count': ltrIsolate('${counts.deliveries}')}),
            ],
            visits: [
              for (final entry in entries)
                if (category == null || entry.category == category)
                GateVisitEntity(
                  letter: _iconOf(entry.category) == null
                      ? firstLetter(entry.label)
                      : null,
                  icon: _iconOf(entry.category),
                  title: entry.label,
                  subtitle: GateBackendTexts.kind(switch (entry.category) {
                    GateInsideCategory.workers => 'worker',
                    GateInsideCategory.cars => 'vehicle',
                    GateInsideCategory.deliveries => 'delivery',
                    GateInsideCategory.visitors => 'guest',
                  }),
                  time: GateBackendTexts.timeAgo(entry.enteredAt),
                ),
            ],
          ),
          if (entries.isEmpty)
            AppStatusBody.message(
              icon: AppIcons.users,
              title: LocaleKeys.gateBackendNobodyInside.tr(),
              line: LocaleKeys.gateBackendNobodyInsideLine.tr(),
            ),
        ],
      ),
    );
  }
}

/// The compound emergency at the gate (`active_emergency_info`). Every
/// scan is refused meanwhile; «تأكيد الاستلام» calls
/// `acknowledge_emergency` for this gate.
class StaffGateLockdownAlertScreen extends StatelessWidget {
  const StaffGateLockdownAlertScreen({super.key});

  /// Emergencies already confirmed on this phone, so the home does not
  /// open the same alert again.
  static final Set<String> acknowledgedIds = {};

  @override
  Widget build(BuildContext context) {
    return AppLoadView<GateEmergencyEntity?>(
      load: () => GateBackendContext.withCompound(
          (compoundId) => serviceLocator<GetActiveEmergency>()(compoundId)),
      surface: AppSurface.dark,
      builder: (context, emergency, reload) {
        final declaredAt = emergency?.declaredAt;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            surface: AppSurface.dark,
            body: GateAlertBody(
              icon: AppIcons.siren,
              title: LocaleKeys.gateAlertLockdownTitle.tr(),
              line: emergency?.place ?? emergency?.kind ?? '',
              facts: [
                if (declaredAt != null)
                  GateFactEntity(
                    icon: AppIcons.clock,
                    label: LocaleKeys.gateAlertStarted.tr(),
                    value: formatClock(clockOf(declaredAt)),
                  ),
                if (emergency?.declaredByName case final name?)
                  GateFactEntity(
                    icon: AppIcons.user,
                    label: LocaleKeys.gateAlertAnnouncedBy.tr(),
                    value: name,
                  ),
                GateFactEntity(
                  icon: AppIcons.ban,
                  label: LocaleKeys.gateAlertInstructions.tr(),
                  value: LocaleKeys.gateSampleLockdownExitOnly.tr(),
                ),
              ],
            ),
            pinned: GateAlertActionsWidget(
              kind: GateAlertKind.lockdown,
              onConfirmPressed: () {
                final emergencyId = emergency?.emergencyId;
                if (emergencyId == null) {
                  context.go(GateRoutes.home);
                  return;
                }
                send(
                  () => GateBackendContext.withGate(
                    (gateId) => serviceLocator<AcknowledgeEmergency>()(
                      AcknowledgeEmergencyParams(
                        emergencyId: emergencyId,
                        gateId: gateId,
                      ),
                    ),
                  ),
                  onSuccess: (_) {
                    acknowledgedIds.add(emergencyId);
                    context.showAppMessage(
                        LocaleKeys.gateBackendEmergencyAcknowledged.tr());
                    context.go(GateRoutes.home);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class StaffGateNotificationsScreen extends StatefulWidget {
  const StaffGateNotificationsScreen({super.key});

  @override
  State<StaffGateNotificationsScreen> createState() =>
      _StaffGateNotificationsScreenState();
}

class _StaffGateNotificationsScreenState
    extends State<StaffGateNotificationsScreen> {
  static const int _pageSize = 50;
  final List<StaffNotificationEntity> _extraPages = [];
  bool _hasMore = true;
  bool _isLoadingMore = false;

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static GateNotificationEntity _itemOf(StaffNotificationEntity notification) {
    final isToday = _isSameDay(notification.createdAt, DateTime.now());
    return GateNotificationEntity(
      id: notification.id,
      icon: notification.type.contains('walkin') ||
              notification.type.contains('gate')
          ? AppIcons.userCheck
          : notification.type.contains('parcel')
              ? AppIcons.package
              : notification.type.contains('emergency') ||
                      notification.type.contains('sos')
                  ? AppIcons.siren
                  : AppIcons.bell,
      title: notification.title ??
          notification.type.replaceAll(RegExp(r'[._]'), ' '),
      line: notification.body ?? '',
      time: isToday
          ? GateBackendTexts.timeAgo(notification.createdAt)
          : formatClock(clockOf(notification.createdAt)),
      isUnread: notification.isUnread,
    );
  }

  Future<void> _loadMore(String lastId) async {
    if (_isLoadingMore) return;
    setState(() => _isLoadingMore = true);
    final result = await serviceLocator<GetMyNotifications>()(
      GetMyNotificationsParams(before: lastId, limit: _pageSize),
    );
    if (!mounted) return;
    setState(() => _isLoadingMore = false);
    result.match(
      context.showFailureMessage,
      (page) => setState(() {
        _extraPages.addAll(page);
        if (page.length < _pageSize) _hasMore = false;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.commonNotifications.tr());
    return AppLoadView<List<StaffNotificationEntity>>(
      load: () => serviceLocator<GetMyNotifications>()(
        const GetMyNotificationsParams(limit: _pageSize),
      ),
      backRow: backRow,
      hasTabBar: true,
      builder: (context, firstPage, reload) {
        final notifications = [...firstPage, ..._extraPages];
        final canLoadMore = _hasMore &&
            (firstPage.length >= _pageSize || _extraPages.isNotEmpty) &&
            notifications.isNotEmpty;
        final now = DateTime.now();
        final today = [
          for (final notification in notifications)
            if (_isSameDay(notification.createdAt, now)) _itemOf(notification),
        ];
        final earlier = [
          for (final notification in notifications)
            if (!_isSameDay(notification.createdAt, now)) _itemOf(notification),
        ];
        final unread =
            notifications.where((notification) => notification.isUnread).length;
        return AppScaffold(
          backRow: backRow,
          hasTabBar: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GateNotificationsBody(
                filters: [
                  LocaleKeys.commonAll.tr(),
                  LocaleKeys.notificationsUnread
                      .tr(namedArgs: {'count': ltrIsolate('$unread')}),
                ],
                sections: [
                  if (today.isNotEmpty)
                    GateNotificationSectionEntity(
                      title: LocaleKeys.commonToday.tr(),
                      linkLabel: LocaleKeys.notificationsMarkAllRead.tr(),
                      items: today,
                    ),
                  if (earlier.isNotEmpty)
                    GateNotificationSectionEntity(
                      title: LocaleKeys.notificationsBackendEarlier.tr(),
                      linkLabel: today.isEmpty
                          ? LocaleKeys.notificationsMarkAllRead.tr()
                          : null,
                      items: earlier,
                    ),
                ],
                onMarkAllReadPressed: () async {
                  final result =
                      await serviceLocator<MarkAllNotificationsRead>()(
                          const NoParams());
                  if (!context.mounted) return;
                  result.match(context.showFailureMessage, (_) {
                    _extraPages.clear();
                    _hasMore = true;
                    reload();
                  });
                },
                onNotificationPressed: (item) async {
                  final id = item.id;
                  if (!item.isUnread || id == null || id.isEmpty) return;
                  final result =
                      await serviceLocator<MarkNotificationsRead>()([id]);
                  if (!context.mounted) return;
                  result.match(context.showFailureMessage, (_) {
                    _extraPages.clear();
                    _hasMore = true;
                    reload();
                  });
                },
              ),
              if (canLoadMore) ...[
                Gap.h16,
                Padding(
                  padding: AppSpace.screenHorizontal,
                  child: AppSecondaryButton(
                    label: LocaleKeys.notificationsBackendLoadMore.tr(),
                    icon: AppIcons.history,
                    onPressed: _isLoadingMore
                        ? null
                        : () => _loadMore(notifications.last.id),
                  ),
                ),
              ],
              if (notifications.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.bell,
                  title: LocaleKeys.notificationsBackendEmpty.tr(),
                  line: LocaleKeys.notificationsBackendEmptyLine.tr(),
                ),
            ],
          ),
        );
      },
    );
  }
}

class StaffGatePatrolRecordedArgs {
  const StaffGatePatrolRecordedArgs({
    required this.pointNumber,
    required this.pointName,
    required this.recordedAt,
    required this.nextPointName,
    required this.doneCount,
    required this.totalCount,
  });

  final int pointNumber;
  final String pointName;
  final String recordedAt;
  final String nextPointName;
  final int doneCount;
  final int totalCount;
}

class StaffGatePatrolRecordedScreen extends StatelessWidget {
  const StaffGatePatrolRecordedScreen({super.key, required this.args});

  final StaffGatePatrolRecordedArgs args;

  @override
  Widget build(BuildContext context) {
    final remaining = args.totalCount - args.doneCount;
    return AppScaffold(
      surface: AppSurface.light,
      backRow: AppBackRow(
        title: LocaleKeys.gatePatrolTitle.tr(),
        trailingAction: GatePatrolProgressChipWidget(
          doneCount: args.doneCount,
          totalCount: args.totalCount,
        ),
      ),
      body: GatePatrolRecordedBody(
        pointNumber: args.pointNumber,
        pointName: args.pointName,
        recordedAt: args.recordedAt,
        nextPointName: args.nextPointName,
        distanceMeters: 0,
        remainingPoints: remaining < 0 ? 0 : remaining,
      ),
      pinned: GatePatrolRecordedActionsWidget(
        onNextPressed: () => context.pop(),
        onIssuePressed: () => context.push(GateRoutes.reportIssue),
      ),
    );
  }
}

/// The night patrol with a backend: `start_patrol` (or the run already
/// going), then one `scan_patrol_point` per tag, with `my_patrol` showing
/// the next point. The tag's code is typed until NFC reading is built.
class StaffGatePatrolScreen extends StatefulWidget {
  const StaffGatePatrolScreen({super.key});

  /// The only route on the dev compound.
  static const String routeKey = 'night';

  @override
  State<StaffGatePatrolScreen> createState() => _StaffGatePatrolScreenState();
}

class _StaffGatePatrolScreenState extends State<StaffGatePatrolScreen> {
  GatePatrolProgressEntity? _progress;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _run(() => serviceLocator<StartPatrol>()(StaffGatePatrolScreen.routeKey));
  }

  /// Runs one call; its new progress replaces the old one.
  Future<void> _run(
      ResultFuture<GatePatrolProgressEntity> Function() call) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final result = await call();
    if (!mounted) return;
    setState(() => _isBusy = false);
    result.match(
      context.showFailureMessage,
      (progress) {
        final previous = _progress;
        setState(() => _progress = progress);
        if (progress.isFinished) {
          context.showAppMessage(LocaleKeys.gateBackendPatrolDone.tr());
          context.pop();
        } else if (previous != null) {
          context.push(
            GateRoutes.patrolRecorded,
            extra: StaffGatePatrolRecordedArgs(
              pointNumber: progress.doneCount,
              pointName: previous.nextPointName ?? '',
              recordedAt: clockOf(DateTime.now()),
              nextPointName: progress.nextPointName ?? '',
              doneCount: progress.doneCount,
              totalCount: progress.totalCount,
            ),
          );
        }
      },
    );
  }

  void _submitTagCode(GatePatrolProgressEntity progress, String tagCode) {
    _run(() => serviceLocator<ScanPatrolPoint>()(
          ScanPatrolPointParams(runId: progress.runId, tagCode: tagCode),
        ));
  }

  void _openQrScanner(GatePatrolProgressEntity progress) {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GatePatrolQrSheetWidget(
        onCodeScanned: (tagCode) {
          Navigator.pop(sheetContext);
          _submitTagCode(progress, tagCode);
        },
        onManualEntryPressed: () {
          Navigator.pop(sheetContext);
          _openTagEntry(progress);
        },
      ),
    );
  }

  void _openTagEntry(GatePatrolProgressEntity progress) {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GateManualCodeSheetWidget(
        onCodeSubmitted: (tagCode) {
          Navigator.pop(sheetContext);
          _submitTagCode(progress, tagCode);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    final backRow = AppBackRow(
      title: LocaleKeys.gatePatrolTitle.tr(),
      trailingAction: progress == null
          ? null
          : GatePatrolProgressChipWidget(
              doneCount: progress.doneCount,
              totalCount: progress.totalCount,
            ),
    );
    if (progress == null || progress.isFinished) {
      return AppScaffold(
        surface: AppSurface.light,
        backRow: backRow,
        body: const AppStatusBody.loading(),
      );
    }
    return AppScaffold(
      surface: AppSurface.light,
      backRow: backRow,
      body: GatePatrolBody(
        point: GatePatrolPointEntity(
          number: progress.doneCount + 1,
          name: progress.nextPointName ?? '',
          checkFor: progress.nextPointCheck ?? '',
          doneCount: progress.doneCount,
          totalCount: progress.totalCount,
        ),
      ),
      pinned: GatePatrolActionsWidget(
        onScanPressed: _isBusy ? null : () => _openQrScanner(progress),
        onCantFindPressed: null,
      ),
    );
  }
}

class StaffGatePlateResultArgs {
  const StaffGatePlateResultArgs({
    required this.outcome,
    required this.plate,
    required this.result,
  });

  final GateScanOutcomeEntity outcome;
  final GatePlateEntity plate;
  final GatePlateResult result;
}

class StaffGatePlateResultScreen extends StatelessWidget {
  const StaffGatePlateResultScreen({super.key, required this.args});

  final StaffGatePlateResultArgs args;

  @override
  Widget build(BuildContext context) {
    final isRegistered = args.result == GatePlateResult.registered;
    final outcome = args.outcome;
    final ownerName = outcome.personName ?? '';
    final owner = GateResidentEntity(
      letter: firstLetter(ownerName.isEmpty ? '#' : ownerName),
      name: ownerName,
      line: outcome.unitName ?? '',
    );
    final facts = <GateFactEntity>[
      if (outcome.parkingBay case final bay?)
        GateFactEntity(
          icon: AppIcons.squareParking,
          label: LocaleKeys.gateResultParkingSpot.tr(),
          value: bay,
        ),
      if (outcome.otherCarsToday.isNotEmpty)
        GateFactEntity(
          icon: AppIcons.car,
          label: LocaleKeys.gateBackendOtherCarsToday.tr(),
          value: outcome.otherCarsToday.join(' · '),
        ),
    ];
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.gatePlateResultTitle.tr()),
      body: GatePlateResultBody(
        result: args.result,
        plate: args.plate,
        carName: outcome.unitName ?? '',
        owner: owner,
        facts: facts,
      ),
      pinned: GatePlateResultActionsWidget(
        result: args.result,
        ownerName: owner.name,
        onPrimaryPressed: isRegistered
            ? () => context.go(GateRoutes.home)
            : () => context.pushReplacement(GateRoutes.walkIn),
        onSecondaryPressed: () => context.pop(),
      ),
    );
  }
}

/// «لوحة سيارة» with a backend: recent plates as chips (`recent_plates`),
/// and the typed plate checked through `gate-scan` /plate. An unknown plate
/// opens the designed «لوحة غير مسجلة» screen (ask the resident).
class StaffGatePlateScreen extends StatefulWidget {
  const StaffGatePlateScreen({super.key});

  @override
  State<StaffGatePlateScreen> createState() => _StaffGatePlateScreenState();
}

class _StaffGatePlateScreenState extends State<StaffGatePlateScreen> {
  final TextEditingController _lettersController = TextEditingController();
  final TextEditingController _digitsController = TextEditingController();

  @override
  void dispose() {
    _lettersController.dispose();
    _digitsController.dispose();
    super.dispose();
  }

  void _openOutcome(
    BuildContext context,
    GateScanOutcomeEntity outcome,
    GatePlateEntity plate,
  ) {
    final isUnknown = outcome.decision == GateScanDecision.refused &&
        outcome.reasonCode == 'unknown_plate';
    if (isUnknown) {
      context.push(
        GateRoutes.plateResult(GatePlateResult.unknown),
        extra: StaffGatePlateResultArgs(
          outcome: outcome,
          plate: plate,
          result: GatePlateResult.unknown,
        ),
      );
      return;
    }
    if (outcome.decision == GateScanDecision.residentLogged ||
        (outcome.decision == GateScanDecision.valid &&
            outcome.passKind == 'resident')) {
      context.push(
        GateRoutes.plateResult(GatePlateResult.registered),
        extra: StaffGatePlateResultArgs(
          outcome: outcome,
          plate: plate,
          result: GatePlateResult.registered,
        ),
      );
      return;
    }
    openScanOutcome(context, outcome);
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.gatePlateTitle.tr());
    return AppLoadView<List<GateRecentPlateEntity>>(
      load: () => GateBackendContext.withGate(
          (gateId) => serviceLocator<GetRecentPlates>()(gateId)),
      backRow: backRow,
      builder: (context, plates, reload) => AppBackendAction(
        builder: (context, isBusy, send) => AppScaffold(
          backRow: backRow,
          body: GatePlateBody(
            recentPlates: [
              for (final plate in plates)
                GatePlateEntity(letters: plate.letters, digits: plate.digits),
            ],
            lettersController: _lettersController,
            digitsController: _digitsController,
          ),
          pinned: GatePlateSearchActionsWidget(
            onSearchPressed: () {
              final letters = _lettersController.text.trim();
              final digits = _digitsController.text.trim();
              if (letters.isEmpty || digits.isEmpty) {
                context.showAppMessage(LocaleKeys.gateBackendTypePlate.tr());
                return;
              }
              send(
                () => GateBackendContext.withGate(
                  (gateId) => serviceLocator<CheckPlate>()(CheckPlateParams(
                    gateId: gateId,
                    letters: letters,
                    digits: digits,
                  )),
                ),
                onSuccess: (GateScanOutcomeEntity outcome) => _openOutcome(
                  context,
                  outcome,
                  GatePlateEntity(letters: letters, digits: digits),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// «لماذا ترفض الدخول؟» with a backend: `refuse_entry` with id_mismatch,
/// resident_asked_block or other, and the optional note.
class StaffGateRefuseReasonScreen extends StatefulWidget {
  const StaffGateRefuseReasonScreen({super.key, required this.outcome});

  final GateScanOutcomeEntity outcome;

  @override
  State<StaffGateRefuseReasonScreen> createState() =>
      _StaffGateRefuseReasonScreenState();
}

class _StaffGateRefuseReasonScreenState
    extends State<StaffGateRefuseReasonScreen> {
  static const List<String> _reasonCodes = [
    'id_mismatch',
    'resident_asked_block',
    'other',
  ];

  final TextEditingController _noteController = TextEditingController();
  int _reasonIndex = 0;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.idCard,
          title: LocaleKeys.gateRefuseReasonIdMismatch.tr(),
          line: LocaleKeys.gateRefuseReasonIdMismatchLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.userX,
          title: LocaleKeys.gateRefuseReasonResidentBlocked.tr(),
          line: LocaleKeys.gateRefuseReasonResidentBlockedLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleEllipsis,
          title: LocaleKeys.gateRefuseReasonOther.tr(),
          line: LocaleKeys.gateRefuseReasonOtherLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final outcome = widget.outcome;
    final name = outcome.personName ?? '';
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.gateRefuseReasonTitle.tr()),
        body: GateRefuseReasonBody(
          personLetter: firstLetter(name),
          personName: name,
          personLine:
              GateBackendTexts.kindAndUnit(outcome.passKind, outcome.unitName),
          reasons: _reasons,
          onReasonChanged: (index) => _reasonIndex = index,
          noteController: _noteController,
        ),
        pinned: GateRefuseReasonActionsWidget(
          residentName: outcome.hostName ?? '',
          onLogPressed: () => send(
            () => serviceLocator<RefuseScannedEntry>()(
              RefuseScannedEntryParams(
                scanId: outcome.scanId,
                reasonCode: _reasonCodes[_reasonIndex],
                note: _noteController.text,
              ),
            ),
            onSuccess: (_) {
              context.showAppMessage(LocaleKeys.gateBackendRefusalLogged.tr());
              context.go(GateRoutes.home);
            },
          ),
        ),
      ),
    );
  }
}

/// «الإبلاغ عن مشكلة» with a backend: `report_incident` at the guard's
/// post, with up to three photos; the report reaches the security
/// supervisor.
class StaffGateReportIssueScreen extends StatefulWidget {
  const StaffGateReportIssueScreen({super.key});

  @override
  State<StaffGateReportIssueScreen> createState() =>
      _StaffGateReportIssueScreenState();
}

class _StaffGateReportIssueScreenState
    extends State<StaffGateReportIssueScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  int _issueIndex = 0;
  final List<Uint8List> _photos = [];

  static const int _maxPhotos = 3;

  /// The design's choices and the server's type for each.
  static const List<GateIncidentType> _types = [
    GateIncidentType.otherProblem,
    GateIncidentType.damage,
    GateIncidentType.suspiciousPerson,
    GateIncidentType.otherProblem,
  ];

  List<AppChoiceData> get _issues => [
        AppChoiceData(
          icon: AppIcons.doorOpen,
          title: LocaleKeys.gateReportOpenDoor.tr(),
          line: LocaleKeys.gateReportOpenDoorLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.lightbulbOff,
          title: LocaleKeys.gateReportLightOut.tr(),
          line: LocaleKeys.gateReportLightOutLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.eye,
          title: LocaleKeys.gateReportSuspicious.tr(),
          line: LocaleKeys.gateReportSuspiciousLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleEllipsis,
          title: LocaleKeys.gateReportOther.tr(),
          line: LocaleKeys.gateReportOtherLine.tr(),
        ),
      ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _attachPhoto() async {
    if (_photos.length >= _maxPhotos) {
      context.showAppMessage(LocaleKeys.gateReportPhotoLimit.tr());
      return;
    }
    final (outcome, bytes) = await pickPhotoBytes(context);
    if (!mounted) return;
    switch (outcome) {
      case PickPhotoOutcome.picked:
        if (bytes != null) setState(() => _photos.add(bytes));
      case PickPhotoOutcome.failed:
        context.showAppMessage(LocaleKeys.gateReportPhotoFailed.tr());
      case PickPhotoOutcome.cancelled:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final issues = _issues;
    final place = GateBackendContext.gateName ?? LocaleKeys.gateGateName.tr();
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.gateReportTitle.tr()),
        body: GateReportIssueBody(
          locationName: place,
          issues: issues,
          onIssueChanged: (index) => _issueIndex = index,
          descriptionController: _descriptionController,
          photos: _photos,
          onAttachPhotoPressed: isBusy ? null : _attachPhoto,
          onRemovePhoto: isBusy
              ? null
              : (index) => setState(() => _photos.removeAt(index)),
        ),
        pinned: GateReportIssueActionsWidget(
          supervisorName: LocaleKeys.rolesSecurityTitle.tr(),
          onSendPressed: isBusy
              ? null
              : () => send(
                    () => StaffCompound.run(
                      (compoundId) => serviceLocator<ReportIncident>()(
                        ReportIncidentParams(
                          compoundId: compoundId,
                          type: _types[_issueIndex],
                          place: place,
                          // The chosen issue is kept in words: the server
                          // types are broader than the design's choices.
                          description: [
                            issues[_issueIndex].title,
                            _descriptionController.text.trim(),
                          ].where((part) => part.isNotEmpty).join(': '),
                          gateId: GateBackendContext.gateId,
                          photos: List.of(_photos),
                        ),
                      ),
                    ),
                    onSuccess: (_) {
                      context.showAppMessage(
                          LocaleKeys.gateBackendReportSent.tr());
                      context.pop();
                    },
                  ),
        ),
      ),
    );
  }
}

/// The resident's answer with a backend. Approved: `admit_walkin`.
/// Refused: already logged by the server. No answer: after calling the
/// resident, «تسجيل الرفض» calls `log_walkin_no_answer`.
class StaffGateResidentAnswerScreen extends StatelessWidget {
  const StaffGateResidentAnswerScreen({
    super.key,
    required this.answer,
    required this.session,
  });

  final GateResidentAnswer answer;
  final GateWalkinSession session;

  GateVisitRequestEntity get _request => GateVisitRequestEntity(
        visitorLetter: firstLetter(session.visitorName),
        visitorName: session.visitorName,
        visitorLine: session.resident.unitName ?? '',
        residentName: session.resident.name,
        residentPhone:
            session.request.hostPhone ?? session.resident.maskedPhone ?? '',
        unit: session.resident.unitName ?? '',
        note: session.note ?? '',
      );

  List<GateFactEntity> _facts(GateVisitRequestEntity request) {
    final now = formatClock(clockOf(DateTime.now()));
    return switch (answer) {
      GateResidentAnswer.approved => [
          GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateAnswerApprovalTime.tr(),
              value: now),
          if (request.note.isNotEmpty)
            GateFactEntity(
                icon: AppIcons.pencil,
                label: LocaleKeys.gateWaitingNote.tr(),
                value: request.note),
        ],
      GateResidentAnswer.refused => [
          GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateAnswerRefusalTime.tr(),
              value: now),
          GateFactEntity(
              icon: AppIcons.house,
              label: LocaleKeys.gateWaitingUnit.tr(),
              value: request.unit),
        ],
      GateResidentAnswer.noAnswer => [
          GateFactEntity(
              icon: AppIcons.user,
              label: LocaleKeys.gateWaitingVisitor.tr(),
              value: request.visitorName),
          GateFactEntity(
              icon: AppIcons.house,
              label: LocaleKeys.gateWaitingUnit.tr(),
              value: request.unit),
          if (request.residentPhone.isNotEmpty)
            GateFactEntity(
              icon: AppIcons.phone,
              label: LocaleKeys.gateAnswerResidentPhone.tr(),
              value: formatPhone(request.residentPhone),
            ),
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final request = _request;
    final requestId = session.request.requestId;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.gateAnswerTitle.tr()),
        body: GateResidentAnswerBody(
            answer: answer, request: request, facts: _facts(request)),
        pinned: GateResidentAnswerActionsWidget(
          answer: answer,
          residentName: request.residentName,
          onPrimaryPressed: switch (answer) {
            GateResidentAnswer.approved => () => send(
                  () => serviceLocator<AdmitWalkin>()(requestId),
                  onSuccess: (_) {
                    context.showAppMessage(LocaleKeys.gateBackendAdmitted.tr());
                    context.go(GateRoutes.home);
                  },
                ),
            GateResidentAnswer.refused => () => context.go(GateRoutes.home),
            GateResidentAnswer.noAnswer => () {},
          },
          onSecondaryPressed: () => send(
            () => serviceLocator<LogWalkinNoAnswer>()(requestId),
            onSuccess: (_) {
              context.showAppMessage(LocaleKeys.gateBackendRefusalLogged.tr());
              context.go(GateRoutes.home);
            },
          ),
        ),
      ),
    );
  }
}

/// The answer of a scan with a backend: «السماح بالدخول» calls
/// `admit_entry`, «تسجيل الرفض» calls `refuse_entry` with the scan's own
/// reason, «رفض الدخول» opens the reason screen.
class StaffGateScanResultScreen extends StatelessWidget {
  const StaffGateScanResultScreen({super.key, required this.outcome});

  final GateScanOutcomeEntity outcome;

  GateScanStatus get _status => gateScanStatusOf(outcome);

  GateFactEntity? get _gateFact {
    final gateName = GateBackendContext.gateName;
    if (gateName == null) return null;
    return GateFactEntity(
      icon: AppIcons.mapPin,
      label: LocaleKeys.gateResultGateLabel.tr(),
      value: gateName,
    );
  }

  GateScanResultEntity _resultFor(String languageCode) {
    final status = _status;
    final name = outcome.personName;
    final hasWindow =
        outcome.windowStartsAt != null && outcome.windowEndsAt != null;
    final gateFact = _gateFact;
    final facts = switch (status) {
      GateScanStatus.allowed => [
          if (hasWindow)
            GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateResultAllowedTime.tr(),
              value: GateBackendTexts.window(
                  outcome.windowStartsAt, outcome.windowEndsAt),
            ),
          if (gateFact != null) gateFact,
        ],
      GateScanStatus.refused => [
          if (outcome.windowEndsAt case final endedAt?)
            GateFactEntity(
              icon: AppIcons.calendarX,
              label: LocaleKeys.gateResultPassEnded.tr(),
              value: formatClock(clockOf(endedAt)),
            ),
          if (gateFact != null) gateFact,
        ],
      GateScanStatus.worker => [
          if (outcome.workDays case final days?)
            GateFactEntity(
              icon: AppIcons.calendarDays,
              label: LocaleKeys.gateResultWorkDays.tr(),
              value: days,
            ),
          if (hasWindow)
            GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateResultWorkHours.tr(),
              value: GateBackendTexts.window(
                  outcome.windowStartsAt, outcome.windowEndsAt),
            ),
          if (outcome.validUntil case final until?)
            GateFactEntity(
              icon: AppIcons.calendarCheck,
              label: LocaleKeys.gateResultValidUntil.tr(),
              value: dayAndDateOf(until, languageCode),
            ),
        ],
      GateScanStatus.resident => [
          if (outcome.parkingBay case final bay?)
            GateFactEntity(
              icon: AppIcons.squareParking,
              label: LocaleKeys.gateResultParkingSpot.tr(),
              value: bay,
            ),
        ],
      GateScanStatus.lockdown => [
          if (outcome.emergencyDeclaredAt case final at?)
            GateFactEntity(
              icon: AppIcons.clock,
              label: LocaleKeys.gateResultLockdownStarted.tr(),
              value: formatClock(clockOf(at)),
            ),
          if (outcome.emergencyDeclaredBy case final by?)
            GateFactEntity(
              icon: AppIcons.user,
              label: LocaleKeys.gateResultLockdownBy.tr(),
              value: by,
            ),
        ],
    };
    return GateScanResultEntity(
      status: status,
      reason: switch (status) {
        GateScanStatus.refused ||
        GateScanStatus.lockdown =>
          GateBackendTexts.reason(outcome.reasonCode),
        _ => GateBackendTexts.kindAndUnit(outcome.passKind, outcome.unitName),
      },
      personLetter: name == null ? null : firstLetter(name),
      personName: name,
      personLine:
          GateBackendTexts.kindAndUnit(outcome.passKind, outcome.unitName),
      residentName: outcome.hostName,
      facts: facts,
    );
  }

  String _explanation(GateScanResultEntity result) => switch (_status) {
        GateScanStatus.allowed => LocaleKeys.gateResultAllowedHint
            .tr(namedArgs: {'name': result.residentName ?? ''}),
        GateScanStatus.refused => GateBackendTexts.reason(outcome.reasonCode),
        GateScanStatus.worker => LocaleKeys.gateSampleWorkerHint.tr(),
        GateScanStatus.resident => LocaleKeys.gateResultResidentHint.tr(),
        GateScanStatus.lockdown => LocaleKeys.gateResultLockdownHint.tr(),
      };

  @override
  Widget build(BuildContext context) {
    final result = _resultFor(context.locale.languageCode);
    final status = _status;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.gateResultTitle.tr()),
        body: GateScanResultBody(result: result),
        pinned: GateScanResultActionsWidget(
          status: status,
          explanation: _explanation(result),
          residentName: result.residentName,
          onPrimaryPressed: switch (status) {
            GateScanStatus.allowed || GateScanStatus.worker => () => send(
                  () => serviceLocator<AdmitScannedEntry>()(outcome.scanId),
                  onSuccess: (_) {
                    context.showAppMessage(LocaleKeys.gateBackendAdmitted.tr());
                    context.go(GateRoutes.home);
                  },
                ),
            GateScanStatus.refused => () => send(
                  () => serviceLocator<RefuseScannedEntry>()(
                    RefuseScannedEntryParams(
                      scanId: outcome.scanId,
                      reasonCode: outcome.reasonCode ?? 'other',
                    ),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.gateBackendRefusalLogged.tr());
                    context.go(GateRoutes.home);
                  },
                ),
            GateScanStatus.resident || GateScanStatus.lockdown => () =>
                context.pop(),
          },
          onSecondaryPressed: status.isAllowed
              ? () => context.push(GateRoutes.refuseReason, extra: outcome)
              : () {},
        ),
      ),
    );
  }
}

/// The scanner with a backend. A QR read by the camera goes to
/// `gate-scan/scan`; a typed code goes to `gate-scan/code`.
class StaffGateScannerScreen extends StatefulWidget {
  const StaffGateScannerScreen({super.key});

  @override
  State<StaffGateScannerScreen> createState() => _StaffGateScannerScreenState();
}

class _StaffGateScannerScreenState extends State<StaffGateScannerScreen> {
  final MobileScannerController _camera = AppQrCamera.newController();
  bool _isChecking = false;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      backRow: AppBackRow(
        title: LocaleKeys.gateScannerTitle.tr(),
        trailingAction:
            AppFlashlightButton(onChanged: (_) => _camera.toggleTorch()),
      ),
      body: GateScannerBody(
        camera: AppQrCamera(controller: _camera, onCode: _onTokenScanned),
        onManualEntryPressed: _openManualEntry,
      ),
    );
  }

  void _openManualEntry() {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GateManualCodeSheetWidget(
        onCodeSubmitted: (code) {
          Navigator.pop(sheetContext);
          _check(() => GateBackendContext.withGate(
                (gateId) => serviceLocator<CheckPassCode>()(
                    CheckPassCodeParams(gateId: gateId, code: code)),
              ));
        },
      ),
    );
  }

  void _onTokenScanned(String token) {
    _check(() => GateBackendContext.withGate(
          (gateId) => serviceLocator<ScanPassToken>()(
              ScanPassTokenParams(gateId: gateId, token: token)),
        ));
  }

  /// Checks one scan at a time, with the camera paused until the guard
  /// comes back from the result screen.
  Future<void> _check(
      ResultFuture<GateScanOutcomeEntity> Function() scan) async {
    if (_isChecking) return;
    _isChecking = true;
    await _camera.stop();
    final result = await scan();
    if (!mounted) return;
    switch (result) {
      case Left(value: final failure):
        context.showFailureMessage(failure);
      case Right(value: final outcome):
        await context.push<void>(GateRoutes.result(gateScanStatusOf(outcome)),
            extra: outcome);
    }
    if (!mounted) return;
    _isChecking = false;
    await _camera.start();
  }
}

/// Opens the result screen of a scan, a code or a plate.
void openScanOutcome(BuildContext context, GateScanOutcomeEntity outcome) {
  context.push(GateRoutes.result(gateScanStatusOf(outcome)), extra: outcome);
}

/// Resident search with a backend (`search_residents`): the residents
/// found, then each one's family and the people registered under them.
class StaffGateSearchScreen extends StatefulWidget {
  const StaffGateSearchScreen({super.key});

  @override
  State<StaffGateSearchScreen> createState() => _StaffGateSearchScreenState();
}

class _StaffGateSearchScreenState extends State<StaffGateSearchScreen> {
  Timer? _debounce;
  List<GateResidentMatchEntity> _matches = const [];
  String _message = LocaleKeys.gateBackendTypeToSearch.tr();
  bool _isSearching = false;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(query));
  }

  Future<void> _search(String query) async {
    if (query.trim().length < 2) {
      setState(() {
        _matches = const [];
        _message = LocaleKeys.gateBackendTypeToSearch.tr();
      });
      return;
    }
    setState(() => _isSearching = true);
    final result = await GateBackendContext.withCompound(
      (compoundId) => serviceLocator<SearchResidents>()(
        SearchResidentsParams(compoundId: compoundId, query: query),
      ),
    );
    if (!mounted) return;
    setState(() {
      _isSearching = false;
      result.match(
        (failure) {
          _matches = const [];
          _message = failure.toLocalizedMessage();
        },
        (matches) {
          _matches = matches;
          _message = LocaleKeys.commonNoResults.tr();
        },
      );
    });
  }

  List<GateSearchSectionEntity> get _sections {
    if (_matches.isEmpty) return const [];
    return [
      GateSearchSectionEntity(
        title: LocaleKeys.gateSearchResidentsSection.tr(),
        people: [
          for (final match in _matches)
            GateResidentEntity(
              letter: firstLetter(match.name),
              name: match.name,
              line: [match.unitName, match.maskedPhone]
                  .whereType<String>()
                  .join('، '),
            ),
        ],
      ),
      for (final match in _matches)
        if (match.household.isNotEmpty)
          GateSearchSectionEntity(
            title: LocaleKeys.gateSearchFamilySection
                .tr(namedArgs: {'name': match.name}),
            people: [
              for (final person in match.household)
                GateResidentEntity(
                  letter: firstLetter(person.name),
                  name: person.name,
                  line: person.line ?? match.unitName ?? '',
                ),
            ],
          ),
      if (_matches.any((match) => match.passHolders.isNotEmpty))
        GateSearchSectionEntity(
          title: LocaleKeys.gateSearchRegisteredSection.tr(),
          people: [
            for (final match in _matches)
              for (final person in match.passHolders)
                GateResidentEntity(
                  letter: firstLetter(person.name),
                  name: person.name,
                  line: person.line ?? match.unitName ?? '',
                ),
          ],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      backRow: AppBackRow(title: LocaleKeys.gateSearchTitle.tr()),
      body: GateSearchBody(
        filters: [
          LocaleKeys.gateSearchFilterResidents.tr(),
          LocaleKeys.gateSearchFilterVisitors.tr(),
          LocaleKeys.gateSearchFilterCars.tr(),
        ],
        sections: _sections,
        onQueryChanged: _onQueryChanged,
        emptyState: _isSearching
            ? const AppStatusBody.loading()
            : AppStatusBody.message(
                icon: AppIcons.search,
                title: _message,
                line: '',
              ),
      ),
    );
  }
}

class StaffGateShiftLogScreen extends StatelessWidget {
  const StaffGateShiftLogScreen({super.key});

  static DateTime get _from {
    final started = GateBackendContext.shiftStartedAt;
    if (started != null) return started;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  static GateVisitEntity _visitOf(GateLogEventEntity event) {
    final title = event.label ?? event.unitName ?? '';
    final subtitle = event.isRefusal
        ? GateBackendTexts.reason(event.reasonCode)
        : [event.unitName, event.officerName].whereType<String>().join('، ');
    return GateVisitEntity(
      icon: event.isRefusal
          ? AppIcons.ban
          : event.method == 'plate'
              ? AppIcons.car
              : AppIcons.logIn,
      title: title,
      subtitle: subtitle,
      time: clockOf(event.occurredAt),
    );
  }

  @override
  Widget build(BuildContext context) {
    final from = _from;
    return AppLoadView<List<GateLogEventEntity>>(
      load: () => GateBackendContext.withGate(
        (gateId) => serviceLocator<GetGateLog>()(
          GetGateLogParams(gateId: gateId, from: from, to: DateTime.now()),
        ),
      ),
      hasTabBar: true,
      builder: (context, events, reload) => AppScaffold(
        hasTabBar: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GateShiftLogBody(
              entriesCount: events.where((event) => !event.isRefusal).length,
              refusalsCount: events.where((event) => event.isRefusal).length,
              shiftStartTime: clockOf(from),
              filters: [
                LocaleKeys.commonAll.tr(),
                LocaleKeys.gateLogFilterEntries.tr(),
                LocaleKeys.gateLogFilterRefusals.tr(),
                LocaleKeys.gateLogFilterManual.tr(),
              ],
              entries: [for (final event in events) _visitOf(event)],
            ),
            if (events.isEmpty)
              AppStatusBody.message(
                icon: AppIcons.history,
                title: LocaleKeys.gateBackendEmptyLog.tr(),
                line: LocaleKeys.gateBackendEmptyLogLine.tr(),
              ),
          ],
        ),
      ),
    );
  }
}

/// Waiting for the resident with a backend: reads `pending_walkins` every
/// 3 seconds. That list holds only the requests still waiting, so when the
/// request leaves it the answer is read from `gate_log` (see
/// [GateWalkinAnswer]). A timeout is never an admit.
class StaffGateWaitingScreen extends StatefulWidget {
  const StaffGateWaitingScreen({super.key, required this.session});

  final GateWalkinSession session;

  /// `walkin_answer_seconds` default.
  static const int answerSeconds = 78;

  @override
  State<StaffGateWaitingScreen> createState() => _StaffGateWaitingScreenState();
}

class _StaffGateWaitingScreenState extends State<StaffGateWaitingScreen> {
  bool _hasLeft = false;

  /// The request was sent just before this screen opened.
  final DateTime _sentAt = DateTime.now();

  /// When the server will time the request out, from its `seconds_left`
  /// (the server's clock, not the phone's).
  late DateTime _timesOutAt = _sentAt
      .add(const Duration(seconds: StaffGateWaitingScreen.answerSeconds));

  /// A request that leaves the list this close to its timeout timed out.
  static const Duration _timeoutMargin = Duration(seconds: 5);

  bool _isReadingAnswer = false;
  bool _isCancelling = false;

  GateVisitRequestEntity get _request {
    final session = widget.session;
    return GateVisitRequestEntity(
      visitorLetter: firstLetter(session.visitorName),
      visitorName: session.visitorName,
      visitorLine: session.resident.unitName ?? '',
      residentName: session.resident.name,
      residentPhone:
          session.request.hostPhone ?? session.resident.maskedPhone ?? '',
      unit: session.resident.unitName ?? '',
      note: session.note ?? '',
    );
  }

  void _openAnswer(GateResidentAnswer answer) {
    if (_hasLeft || !mounted) return;
    _hasLeft = true;
    context.pushReplacement(
      GateRoutes.residentAnswer(answer),
      extra: widget.session,
    );
  }

  void _onWalkinsRead(
    BuildContext context,
    LoadState<List<GatePendingWalkinEntity>> state,
  ) {
    if (state.status != LoadStatus.ready ||
        _hasLeft ||
        _isReadingAnswer ||
        _isCancelling) {
      return;
    }
    final requestId = widget.session.request.requestId;
    for (final walkin in state.data ?? const <GatePendingWalkinEntity>[]) {
      if (walkin.requestId == requestId) {
        _timesOutAt = DateTime.now().add(Duration(seconds: walkin.secondsLeft));
        return;
      }
    }
    _readAnswer();
  }

  /// The request is no longer waiting: it timed out or was answered.
  Future<void> _readAnswer() async {
    if (!DateTime.now().isBefore(_timesOutAt.subtract(_timeoutMargin))) {
      _openAnswer(GateResidentAnswer.noAnswer);
      return;
    }
    _isReadingAnswer = true;
    final result = await GateWalkinAnswer.read(
      unitId: widget.session.resident.unitId,
      sentAt: _sentAt,
    );
    _isReadingAnswer = false;
    if (!mounted || _isCancelling) return;
    // A failed read is tried again with the next list.
    result.match((_) {}, _openAnswer);
  }

  @override
  Widget build(BuildContext context) {
    final request = _request;
    return BlocProvider(
      create: (_) => LoadCubit<List<GatePendingWalkinEntity>>(
        () => GateBackendContext.withGate(
            (gateId) => serviceLocator<GetPendingWalkins>()(gateId)),
        refreshEvery: const Duration(seconds: 3),
      )..load(),
      child: BlocListener<LoadCubit<List<GatePendingWalkinEntity>>,
          LoadState<List<GatePendingWalkinEntity>>>(
        listener: _onWalkinsRead,
        child: AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: AppBackRow(title: LocaleKeys.gateWaitingTitle.tr()),
            body: GateWaitingBody(
              request: request,
              deliveredLine: LocaleKeys.gateSampleOmarDelivered.tr(),
              totalSeconds: StaffGateWaitingScreen.answerSeconds,
              initialSeconds: StaffGateWaitingScreen.answerSeconds,
              onTimeUp: () => _openAnswer(GateResidentAnswer.noAnswer),
            ),
            pinned: GateWaitingActionsWidget(
              residentName: request.residentName,
              onCallPressed: () {},
              onCancelPressed: () async {
                // Cancelling also takes the request off the list, which
                // must not be read as an answer.
                _isCancelling = true;
                await send(
                  () => serviceLocator<CancelWalkin>()(
                      widget.session.request.requestId),
                  onSuccess: (_) {
                    _hasLeft = true;
                    context.showAppMessage(
                        LocaleKeys.gateBackendRequestCancelled.tr());
                    context.go(GateRoutes.home);
                  },
                );
                if (!_hasLeft) _isCancelling = false;
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// «زائر جديد» with a backend: search for the resident (`search_residents`), type
/// the visitor's name (earlier visitors as chips, `recent_walkin_visitors`)
/// and send `request_walkin`; the waiting screen follows the answer.
class StaffGateWalkInScreen extends StatefulWidget {
  const StaffGateWalkInScreen({super.key});

  @override
  State<StaffGateWalkInScreen> createState() => _StaffGateWalkInScreenState();
}

class _StaffGateWalkInScreenState extends State<StaffGateWalkInScreen> {
  final TextEditingController _visitorNameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  GateResidentMatchEntity? _resident;
  List<String> _previousVisitors = const [];

  @override
  void dispose() {
    _visitorNameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _pickResident() {
    if (!mounted) return;
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GateResidentPickerSheetWidget(
        onPicked: (match) {
          Navigator.pop(sheetContext);
          setState(() {
            _resident = match;
            _previousVisitors = const [];
          });
          _loadPreviousVisitors(match.unitId);
        },
      ),
    );
  }

  Future<void> _loadPreviousVisitors(int unitId) async {
    final result = await serviceLocator<GetRecentWalkinVisitors>()(unitId);
    if (!mounted) return;
    result.match((_) {}, (names) => setState(() => _previousVisitors = names));
  }

  Future<void> _callResident() async {
    final resident = _resident;
    if (resident == null) return;
    final phone = resident.maskedPhone;
    if (phone == null || phone.trim().isEmpty) {
      context.showAppMessage(LocaleKeys.gateBackendNoPhone.tr());
      return;
    }
    if (isMaskedPhone(phone)) {
      context.showAppMessage(LocaleKeys.gateBackendPhoneHidden.tr());
      return;
    }
    final opened = await callPhoneNumber(phone);
    if (!opened && mounted) {
      context.showAppMessage(LocaleKeys.gateBackendCallFailed.tr());
    }
  }

  GateResidentEntity get _residentToShow {
    final resident = _resident;
    if (resident == null) {
      final title = LocaleKeys.gateBackendChooseResident.tr();
      return GateResidentEntity(
        letter: firstLetter(title),
        name: title,
        line: LocaleKeys.gateBackendChooseResidentLine.tr(),
      );
    }
    return GateResidentEntity(
      letter: firstLetter(resident.name),
      name: resident.name,
      line: resident.unitName ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final resident = _residentToShow;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.gateWalkInTitle.tr()),
        body: GateWalkInBody(
          resident: resident,
          previousVisitors: _previousVisitors,
          visitorNameController: _visitorNameController,
          noteController: _noteController,
          onChangeResidentPressed: _pickResident,
          onCallResidentPressed: _callResident,
          isResidentChosen: _resident != null,
        ),
        pinned: GateWalkInSendActionsWidget(
          residentName: resident.name,
          explanation: _resident == null
              ? LocaleKeys.gateBackendSendHintNoResident.tr()
              : null,
          onSendPressed: () {
            final resident = _resident;
            final visitorName = _visitorNameController.text.trim();
            if (resident == null) {
              context.showAppMessage(
                  LocaleKeys.gateBackendChooseResidentFirst.tr());
              return;
            }
            if (visitorName.isEmpty) {
              context
                  .showAppMessage(LocaleKeys.gateBackendTypeVisitorName.tr());
              return;
            }
            send(
              () => GateBackendContext.withGate(
                (gateId) => serviceLocator<RequestWalkin>()(
                  RequestWalkinParams(
                    gateId: gateId,
                    unitId: resident.unitId,
                    visitorName: visitorName,
                    hostProfileId:
                        resident.profileId == 0 ? null : resident.profileId,
                    note: _noteController.text,
                  ),
                ),
              ),
              onSuccess: (GateWalkinRequestEntity request) =>
                  context.pushReplacement(
                GateRoutes.waiting,
                extra: GateWalkinSession(
                  request: request,
                  visitorName: visitorName,
                  resident: resident,
                  note: _noteController.text.trim(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class GateAlertActionsWidget extends StatelessWidget {
  const GateAlertActionsWidget(
      {super.key, required this.kind, this.onConfirmPressed});

  final GateAlertKind kind;
  final VoidCallback? onConfirmPressed;

  @override
  Widget build(BuildContext context) {
    final isAmbulance = kind == GateAlertKind.ambulance;
    return AppPinnedActions(
      explanation: isAmbulance
          ? LocaleKeys.gateAlertAmbulanceHint.tr()
          : LocaleKeys.gateAlertLockdownHint.tr(),
      primary: AppPrimaryButton(
        label: isAmbulance
            ? LocaleKeys.gateAlertGateOpened.tr()
            : LocaleKeys.gateAlertReceived.tr(),
        icon: isAmbulance ? AppIcons.doorOpen : AppIcons.check,
        onPressed: onConfirmPressed,
      ),
    );
  }
}

class GateAlertBody extends StatelessWidget {
  const GateAlertBody({
    super.key,
    required this.icon,
    required this.title,
    required this.line,
    required this.facts,
  });

  final IconData icon;
  final String title;
  final String line;
  final List<GateFactEntity> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
          AppSpace.s16, AppSizes.takeoverTop, AppSpace.s16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTakeoverHero(icon: icon, title: title, line: line),
          Gap.h32,
          GatePersonFactsCardWidget(facts: facts),
        ],
      ),
    );
  }
}

class GateArrivalActionsWidget extends StatelessWidget {
  const GateArrivalActionsWidget({
    super.key,
    required this.kind,
    required this.explanation,
    required this.residentName,
    this.onAllowPressed,
    this.onRefusePressed,
    this.onCallPressed,
  });

  final GateArrivalKind kind;
  final String explanation;
  final String residentName;
  final VoidCallback? onAllowPressed;
  final VoidCallback? onRefusePressed;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    final refuseButton = AppSecondaryButton(
      label: LocaleKeys.gateResultRefuseEntry.tr(),
      icon: AppIcons.x,
      onPressed: onRefusePressed,
    );
    final isOutsideWindow = kind == GateArrivalKind.rideOutsideWindow;
    return AppPinnedActions(
      explanation: explanation,
      secondary: isOutsideWindow
          ? AppSecondaryButton(
              label: LocaleKeys.gateResultCallName
                  .tr(namedArgs: {'name': residentName}),
              icon: AppIcons.phone,
              onPressed: onCallPressed,
            )
          : refuseButton,
      secondaryEnd: isOutsideWindow ? refuseButton : null,
      primary: AppPrimaryButton(
        label: switch (kind) {
          GateArrivalKind.rideOnTime => LocaleKeys.gateArrivalAllowCar.tr(),
          GateArrivalKind.rideOutsideWindow =>
            LocaleKeys.gateResultAllowEntry.tr(),
          GateArrivalKind.truck => LocaleKeys.gateArrivalAllowTruck.tr(),
          GateArrivalKind.delivery => LocaleKeys.gateArrivalAllowCourier.tr(),
        },
        icon: kind == GateArrivalKind.truck ? AppIcons.truck : AppIcons.logIn,
        onPressed: onAllowPressed,
      ),
    );
  }
}

class GateArrivalBody extends StatelessWidget {
  const GateArrivalBody({super.key, required this.arrival});

  final GateArrivalEntity arrival;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateArrivalHeroWidget(kind: arrival.kind, line: arrival.heroLine),
          Gap.h12,
          GatePersonFactsCardWidget(facts: arrival.facts),
        ],
      ),
    );
  }
}

class GateArrivalHeroWidget extends StatelessWidget {
  const GateArrivalHeroWidget(
      {super.key, required this.kind, required this.line});

  final GateArrivalKind kind;
  final String line;

  @override
  Widget build(BuildContext context) {
    return AppResultHero(
      isAllowed: kind.isAllowed,
      line: line,
      icon: switch (kind) {
        GateArrivalKind.rideOnTime => AppIcons.car,
        GateArrivalKind.rideOutsideWindow => AppIcons.clockAlert,
        GateArrivalKind.truck => AppIcons.truck,
        GateArrivalKind.delivery => AppIcons.package,
      },
      title: switch (kind) {
        GateArrivalKind.rideOnTime => LocaleKeys.gateArrivalRideOnTime.tr(),
        GateArrivalKind.rideOutsideWindow =>
          LocaleKeys.gateArrivalRideOutside.tr(),
        GateArrivalKind.truck => LocaleKeys.gateArrivalTruckOnTime.tr(),
        GateArrivalKind.delivery => LocaleKeys.gateArrivalDeliveryExpected.tr(),
      },
    );
  }
}

/// «إدخال الرمز يدويًا»: the officer types the code printed on the pass.
class GateManualCodeSheetWidget extends StatefulWidget {
  const GateManualCodeSheetWidget({super.key, required this.onCodeSubmitted});

  final ValueChanged<String> onCodeSubmitted;

  @override
  State<GateManualCodeSheetWidget> createState() =>
      _GateManualCodeSheetWidgetState();
}

class _GateManualCodeSheetWidgetState extends State<GateManualCodeSheetWidget> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _codeController.text.trim();
    if (code.isEmpty) return;
    widget.onCodeSubmitted(code);
  }

  @override
  Widget build(BuildContext context) {
    return AppFloatingSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.gateScannerManualEntry.tr(),
              style: AppTextStyles.title.tint(context.palette.text)),
          Gap.h16,
          AppTextField(
            label: LocaleKeys.gateBackendCodeLabel.tr(),
            hint: LocaleKeys.gateBackendCodeHint.tr(),
            icon: AppIcons.keyboard,
            controller: _codeController,
            isLeftToRight: true,
            autofocus: true,
          ),
          Gap.h16,
          AppPrimaryButton(
            label: LocaleKeys.gateBackendCheckCode.tr(),
            icon: AppIcons.search,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

class GatePatrolQrSheetWidget extends StatefulWidget {
  const GatePatrolQrSheetWidget({
    super.key,
    required this.onCodeScanned,
    required this.onManualEntryPressed,
  });

  final ValueChanged<String> onCodeScanned;
  final VoidCallback onManualEntryPressed;

  @override
  State<GatePatrolQrSheetWidget> createState() =>
      _GatePatrolQrSheetWidgetState();
}

class _GatePatrolQrSheetWidgetState extends State<GatePatrolQrSheetWidget> {
  final MobileScannerController _camera = AppQrCamera.newController();
  bool _handled = false;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _onCode(String code) {
    if (_handled) return;
    _handled = true;
    _camera.stop();
    widget.onCodeScanned(code);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppFloatingSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  LocaleKeys.gateBackendPatrolScanQr.tr(),
                  style: AppTextStyles.title.tint(palette.text),
                ),
              ),
              AppFlashlightButton(onChanged: (_) => _camera.toggleTorch()),
            ],
          ),
          Gap.h8,
          Text(
            LocaleKeys.gateBackendPatrolScanHint.tr(),
            style: AppTextStyles.secondary.tint(palette.textSecondary),
          ),
          Gap.h16,
          SizedBox(
            height: AppSizes.scanFrame,
            child: ClipRRect(
              borderRadius: AppRadii.cardAll,
              child: AppQrCamera(controller: _camera, onCode: _onCode),
            ),
          ),
          Gap.h16,
          AppSecondaryButton(
            label: LocaleKeys.gateBackendPatrolEnterCode.tr(),
            icon: AppIcons.keyboard,
            onPressed: widget.onManualEntryPressed,
          ),
        ],
      ),
    );
  }
}

/// «تغيير الساكن»: search residents by name or unit (`search_residents`)
/// and pick the one the visitor came for.
class GateResidentPickerSheetWidget extends StatefulWidget {
  const GateResidentPickerSheetWidget({super.key, required this.onPicked});

  final ValueChanged<GateResidentMatchEntity> onPicked;

  @override
  State<GateResidentPickerSheetWidget> createState() =>
      _GateResidentPickerSheetWidgetState();
}

class _GateResidentPickerSheetWidgetState
    extends State<GateResidentPickerSheetWidget> {
  Timer? _debounce;
  List<GateResidentMatchEntity> _matches = const [];
  String? _message;
  bool _isSearching = false;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => _search(query));
  }

  Future<void> _search(String query) async {
    if (query.trim().length < 2) {
      setState(() {
        _matches = const [];
        _message = LocaleKeys.gateBackendTypeToSearch.tr();
      });
      return;
    }
    setState(() => _isSearching = true);
    final result = await GateBackendContext.withCompound(
      (compoundId) => serviceLocator<SearchResidents>()(
        SearchResidentsParams(compoundId: compoundId, query: query),
      ),
    );
    if (!mounted) return;
    setState(() {
      _isSearching = false;
      result.match(
        (failure) {
          _matches = const [];
          _message = failure.toLocalizedMessage();
        },
        (matches) {
          _matches = matches;
          _message = matches.isEmpty ? LocaleKeys.commonNoResults.tr() : null;
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppFloatingSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.gateBackendChooseResident.tr(),
              style: AppTextStyles.title.tint(palette.text)),
          Gap.h16,
          AppTextField(
            icon: AppIcons.search,
            hint: LocaleKeys.gateSearchHint.tr(),
            autofocus: true,
            onChanged: _onQueryChanged,
          ),
          Gap.h16,
          if (_isSearching)
            const Center(child: AppLoadingSpinner())
          else if (_message != null)
            Text(_message!,
                style: AppTextStyles.secondary.tint(palette.textSecondary),
                textAlign: TextAlign.center)
          else
            for (var i = 0; i < _matches.length; i++) ...[
              if (i > 0) Gap.h8,
              AppListRowCard(
                letter: firstLetter(_matches[i].name),
                title: _matches[i].name,
                subtitle: _matches[i].unitName ?? '',
                onTap: () => widget.onPicked(_matches[i]),
              ),
            ],
        ],
      ),
    );
  }
}

class GateEmergencyAccessActionsWidget extends StatelessWidget {
  const GateEmergencyAccessActionsWidget({
    super.key,
    required this.tenantName,
    this.onApprovePressed,
    this.onRefusePressed,
  });

  final String tenantName;
  final VoidCallback? onApprovePressed;
  final VoidCallback? onRefusePressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: LocaleKeys.gateEmergencyAccessHint
          .tr(namedArgs: {'name': tenantName}),
      secondary: AppSecondaryButton(
        label: LocaleKeys.gateEmergencyAccessRefuse.tr(),
        icon: AppIcons.x,
        onPressed: onRefusePressed,
      ),
      primary: AppPrimaryButton(
        label: LocaleKeys.gateEmergencyAccessApprove.tr(),
        icon: AppIcons.keyRound,
        onPressed: onApprovePressed,
      ),
    );
  }
}

class GateEmergencyAccessBody extends StatelessWidget {
  const GateEmergencyAccessBody(
      {super.key, required this.heroLine, required this.facts});

  final String heroLine;
  final List<GateFactEntity> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppResultHero(
            isAllowed: false,
            icon: AppIcons.keyRound,
            title: LocaleKeys.gateEmergencyAccessHeroTitle.tr(),
            line: heroLine,
          ),
          Gap.h12,
          GatePersonFactsCardWidget(facts: facts),
        ],
      ),
    );
  }
}

class GateExpectedBody extends StatelessWidget {
  const GateExpectedBody({
    super.key,
    required this.filters,
    required this.upcomingVisits,
    required this.trucks,
    this.onUpcomingPressed,
    this.onUpcomingLongPressed,
    this.onTruckPressed,
    this.initialFilterIndex = 0,
    this.onFilterSelected,
  });

  final List<String> filters;
  final List<GateVisitEntity> upcomingVisits;
  final List<GateVisitEntity> trucks;
  final ValueChanged<int>? onUpcomingPressed;
  final ValueChanged<int>? onUpcomingLongPressed;
  final ValueChanged<int>? onTruckPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.gateExpectedTitle.tr(),
            subtitle: LocaleKeys.gateExpectedSubtitle.tr()),
        AppSelectableFilterChipRow(
            key: ValueKey('filter-$initialFilterIndex'),
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        GateExpectedSectionWidget(
          title: LocaleKeys.gateExpectedSoonSection.tr(),
          visits: upcomingVisits,
          onVisitPressed: onUpcomingPressed,
          onVisitLongPressed: onUpcomingLongPressed,
        ),
        GateExpectedSectionWidget(
          title: LocaleKeys.gateExpectedTrucksSection.tr(),
          visits: trucks,
          onVisitPressed: onTruckPressed,
        ),
      ],
    );
  }
}

class GateExpectedSectionWidget extends StatelessWidget {
  const GateExpectedSectionWidget({
    super.key,
    required this.title,
    required this.visits,
    this.onVisitPressed,
    this.onVisitLongPressed,
  });

  final String title;
  final List<GateVisitEntity> visits;
  final ValueChanged<int>? onVisitPressed;
  final ValueChanged<int>? onVisitLongPressed;

  @override
  Widget build(BuildContext context) {
    if (visits.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSectionHeader(title: title),
        ),
        GateVisitListWidget(
            visits: visits,
            onVisitPressed: onVisitPressed,
            onVisitLongPressed: onVisitLongPressed),
      ],
    );
  }
}

class GateHomeBody extends StatelessWidget {
  const GateHomeBody({
    super.key,
    required this.mode,
    required this.staffName,
    required this.gateName,
    required this.shiftEndTime,
    required this.insideCount,
    required this.expectedCount,
    required this.waitingRequests,
    required this.breakEndTime,
    required this.coverName,
    required this.pendingSyncCount,
    this.hasUnreadNotifications = false,
    this.onHeaderLongPressed,
    this.onEndBreakPressed,
    this.onWaitingRequestPressed,
    this.onWaitingRequestCancelled,
  });

  final GateHomeMode mode;
  final String staffName;
  final String gateName;
  final String shiftEndTime;
  final int insideCount;
  final int expectedCount;
  final List<GateWaitingRequestEntity> waitingRequests;
  final String breakEndTime;
  final String? coverName;
  final int pendingSyncCount;
  final bool hasUnreadNotifications;
  final VoidCallback? onHeaderLongPressed;
  final VoidCallback? onEndBreakPressed;
  final ValueChanged<GateWaitingRequestEntity>? onWaitingRequestPressed;
  final ValueChanged<GateWaitingRequestEntity>? onWaitingRequestCancelled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GateHomeTopSheetWidget(
          mode: mode,
          staffName: staffName,
          gateName: gateName,
          shiftEndTime: shiftEndTime,
          insideCount: insideCount,
          expectedCount: expectedCount,
          hasUnreadNotifications: hasUnreadNotifications,
          onHeaderLongPressed: onHeaderLongPressed,
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: switch (mode) {
            GateHomeMode.onBreak => GateHomeBreakNoticeWidget(
                breakEndTime: breakEndTime,
                coverName: coverName,
                onEndBreakPressed: onEndBreakPressed),
            GateHomeMode.offline =>
              GateHomeOfflineNoticeWidget(pendingSyncCount: pendingSyncCount),
            GateHomeMode.normal => GateHomeWaitingRequestsSectionWidget(
                requests: waitingRequests,
                onCallPressed: onWaitingRequestPressed,
                onCancelPressed: onWaitingRequestCancelled,
              ),
          },
        ),
      ],
    );
  }
}

class GateHomeBreakNoticeWidget extends StatelessWidget {
  const GateHomeBreakNoticeWidget(
      {super.key,
      required this.breakEndTime,
      this.coverName,
      this.onEndBreakPressed});

  final String breakEndTime;

  /// Left out of the line when the cover is not known.
  final String? coverName;

  /// Defaults to going back to the normal home (design build).
  final VoidCallback? onEndBreakPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: AppSpace.s24),
      child: AppNoticeCard(
        icon: AppIcons.coffee,
        title: LocaleKeys.gateHomeBreakTitle.tr(),
        line: coverName == null
            ? LocaleKeys.gateHomeBreakLineNoCover
                .tr(namedArgs: {'time': formatClock(breakEndTime)})
            : LocaleKeys.gateHomeBreakLine.tr(namedArgs: {
                'time': formatClock(breakEndTime),
                'name': coverName!
              }),
        buttonLabel: LocaleKeys.gateHomeEndBreak.tr(),
        buttonIcon: AppIcons.play,
        onButtonPressed: onEndBreakPressed ?? () => context.go(GateRoutes.home),
      ),
    );
  }
}

class GateHomeCounterTilesWidget extends StatelessWidget {
  const GateHomeCounterTilesWidget({
    super.key,
    required this.insideCount,
    required this.expectedCount,
    this.onInsidePressed,
    this.onExpectedPressed,
  });

  final int insideCount;
  final int expectedCount;
  final VoidCallback? onInsidePressed;
  final VoidCallback? onExpectedPressed;

  @override
  Widget build(BuildContext context) {
    return AppLimeTilePair(
      startTile: AppLimeTile(
          number: '$insideCount',
          label: LocaleKeys.gateHomeInsideNow.tr(),
          onTap: onInsidePressed),
      endTile: AppLimeTile(
        number: '$expectedCount',
        label: LocaleKeys.gateHomeExpectedHour.tr(),
        onTap: onExpectedPressed,
      ),
    );
  }
}

class GateHomeDemoPanelSheetWidget extends StatelessWidget {
  const GateHomeDemoPanelSheetWidget(
      {super.key, required this.events, this.onEventSelected});

  final List<GateDemoEventEntity> events;
  final ValueChanged<int>? onEventSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.demoTitle.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(LocaleKeys.demoLine.tr(),
            style: AppTextStyles.secondary.tint(palette.textSecondary)),
        Gap.h12,
        for (var i = 0; i < events.length; i++)
          AppSheetActionRow(
            icon: events[i].icon,
            label: events[i].label,
            onTap: onEventSelected == null ? null : () => onEventSelected!(i),
          ),
      ],
    );
  }
}

class GateHomeOfflineNoticeWidget extends StatelessWidget {
  const GateHomeOfflineNoticeWidget(
      {super.key, required this.pendingSyncCount});

  final int pendingSyncCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: AppSpace.s24),
      child: AppNoticeCard(
        icon: AppIcons.wifiOff,
        title: LocaleKeys.gateHomeOfflineTitle.tr(),
        line: LocaleKeys.gateHomeOfflineLine.tr(),
        extraLines: [
          AppNoticeLineData(
            icon: AppIcons.refreshCw,
            text: LocaleKeys.gateHomeOfflinePending
                .tr(namedArgs: {'count': '$pendingSyncCount'}),
          ),
          AppNoticeLineData(
              icon: AppIcons.phone,
              text: LocaleKeys.gateHomeOfflineCallHint.tr()),
        ],
      ),
    );
  }
}

class GateHomeQuickActionPillWidget extends StatelessWidget {
  const GateHomeQuickActionPillWidget({
    super.key,
    required this.icon,
    required this.label,
    this.isDisabled = false,
    this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool isDisabled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: isDisabled ? null : (onPressed ?? () {}),
      semanticLabel: label,
      builder: (context, pressed) => Container(
        height: AppSizes.primaryButton,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: AppSpace.s8),
        decoration: BoxDecoration(
            border: palette.circleBorder,
            color: pressed ? palette.pressed : palette.circle,
            borderRadius: AppRadii.pillAll),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: AppIconLabel(
            label: label,
            icon: icon,
            style: AppTextStyles.labelStrong,
            color: isDisabled ? palette.disabledText : palette.text,
          ),
        ),
      ),
    );
  }
}

class GateHomeQuickActionsRowWidget extends StatelessWidget {
  const GateHomeQuickActionsRowWidget({
    super.key,
    this.areAllDisabled = false,
    this.isNewVisitorDisabled = false,
    this.onNewVisitorPressed,
    this.onDeliveryPressed,
    this.onPlatePressed,
  });

  final bool areAllDisabled;
  final bool isNewVisitorDisabled;
  final VoidCallback? onNewVisitorPressed;
  final VoidCallback? onDeliveryPressed;
  final VoidCallback? onPlatePressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GateHomeQuickActionPillWidget(
            icon: AppIcons.userPlus,
            label: LocaleKeys.gateHomeNewVisitor.tr(),
            isDisabled: areAllDisabled || isNewVisitorDisabled,
            onPressed: onNewVisitorPressed,
          ),
        ),
        Gap.w8,
        Expanded(
          child: GateHomeQuickActionPillWidget(
            icon: AppIcons.package,
            label: LocaleKeys.gateHomeDelivery.tr(),
            isDisabled: areAllDisabled,
            onPressed: onDeliveryPressed,
          ),
        ),
        Gap.w8,
        Expanded(
          child: GateHomeQuickActionPillWidget(
            icon: AppIcons.car,
            label: LocaleKeys.gateHomePlate.tr(),
            isDisabled: areAllDisabled,
            onPressed: onPlatePressed,
          ),
        ),
      ],
    );
  }
}

class GateHomeScanHeroArrowWidget extends StatelessWidget {
  const GateHomeScanHeroArrowWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.cardButton,
      height: AppSizes.cardButton,
      alignment: Alignment.center,
      decoration:
          const BoxDecoration(color: AppColors.lime, shape: BoxShape.circle),
      child: Icon(shortcutArrowIcon(context),
          size: AppSizes.icon, color: AppColors.ink),
    );
  }
}

class GateHomeScanHeroCardWidget extends StatelessWidget {
  const GateHomeScanHeroCardWidget({
    super.key,
    required this.title,
    required this.line,
    this.isDisabled = false,
    this.onTap,
  });

  final String title;
  final String line;
  final bool isDisabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = isDisabled ? palette.disabledText : AppColors.white;
    return AppPressable(
      onTap: isDisabled ? null : onTap,
      semanticLabel: title,
      builder: (context, pressed) => AnimatedContainer(
        duration: AppConstants.pressAnimation,
        height: AppSizes.scanHero,
        padding: EdgeInsets.all(AppSpace.s20),
        decoration: BoxDecoration(
          color: isDisabled
              ? palette.disabled
              : (pressed ? AppColors.charcoal : AppColors.ink),
          borderRadius: AppRadii.cardAll,
        ),
        child: Row(
          children: [
            GateHomeScanHeroIconWidget(isDisabled: isDisabled),
            Gap.w16,
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.title.tint(foreground)),
                  Text(
                    line,
                    style: AppTextStyles.secondary.tint(
                        isDisabled ? palette.disabledText : AppColors.grey400),
                  ),
                ],
              ),
            ),
            if (!isDisabled) ...[Gap.w12, const GateHomeScanHeroArrowWidget()],
          ],
        ),
      ),
    );
  }
}

class GateHomeScanHeroIconWidget extends StatelessWidget {
  const GateHomeScanHeroIconWidget({super.key, required this.isDisabled});

  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: AppSizes.heroCircle,
      height: AppSizes.heroCircle,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: isDisabled ? palette.circleOnPage : AppColors.lime,
          shape: BoxShape.circle),
      child: Icon(
        AppIcons.scanLine,
        size: AppSizes.iconLarge,
        color: isDisabled ? palette.disabledText : AppColors.ink,
      ),
    );
  }
}

class GateHomeTopSheetWidget extends StatelessWidget {
  const GateHomeTopSheetWidget({
    super.key,
    required this.mode,
    required this.staffName,
    required this.gateName,
    required this.shiftEndTime,
    required this.insideCount,
    required this.expectedCount,
    this.hasUnreadNotifications = false,
    this.onHeaderLongPressed,
  });

  final GateHomeMode mode;
  final String staffName;
  final String gateName;
  final String shiftEndTime;
  final int insideCount;
  final int expectedCount;
  final bool hasUnreadNotifications;
  final VoidCallback? onHeaderLongPressed;

  bool get _isOnBreak => mode == GateHomeMode.onBreak;

  String get _scanLine => switch (mode) {
        GateHomeMode.onBreak => LocaleKeys.gateHomeScanStoppedLine.tr(),
        GateHomeMode.offline => LocaleKeys.gateHomeScanLineOffline.tr(),
        GateHomeMode.normal => LocaleKeys.gateHomeScanLine.tr(),
      };

  @override
  Widget build(BuildContext context) {
    return AppTopSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onLongPress: onHeaderLongPressed,
            child: AppHomeHeader(
              letter: firstLetter(staffName),
              greeting: LocaleKeys.commonGoodMorning
                  .tr(namedArgs: {'name': staffName.split(' ').first}),
              line: LocaleKeys.gateHomeShiftLine.tr(namedArgs: {
                'gate': gateName,
                'time': formatClock(shiftEndTime)
              }),
              onNotificationsPressed: () =>
                  context.push(GateRoutes.notifications),
              onNotificationsLongPressed: () =>
                  context.push(GateRoutes.emergencyAccess),
              hasUnreadNotifications: hasUnreadNotifications,
              extraActions: [
                AppRoundIconButton(
                  icon: AppIcons.search,
                  semanticLabel: LocaleKeys.commonSearch.tr(),
                  isOnCard: true,
                  onPressed: () => context.push(GateRoutes.search),
                ),
              ],
            ),
          ),
          Gap.h16,
          GestureDetector(
            onLongPress: () =>
                context.push(GateRoutes.alert(GateAlertKind.lockdown)),
            child: GateHomeScanHeroCardWidget(
              title: _isOnBreak
                  ? LocaleKeys.gateHomeScanStopped.tr()
                  : LocaleKeys.gateHomeScanTitle.tr(),
              line: _scanLine,
              isDisabled: _isOnBreak,
              onTap: () => context.push(GateRoutes.scanner),
            ),
          ),
          Gap.h12,
          GateHomeQuickActionsRowWidget(
            areAllDisabled: _isOnBreak,
            isNewVisitorDisabled: mode == GateHomeMode.offline,
            onNewVisitorPressed: () => context.push(GateRoutes.walkIn),
            onDeliveryPressed: () => context.go(GateRoutes.expectedDeliveries),
            onPlatePressed: () => context.push(GateRoutes.plate),
          ),
          Gap.h12,
          GateHomeCounterTilesWidget(
            insideCount: insideCount,
            expectedCount: expectedCount,
            onInsidePressed: () => context.go(GateRoutes.inside),
            onExpectedPressed: () => context.go(GateRoutes.expected),
          ),
        ],
      ),
    );
  }
}

class GateHomeWaitingRequestActionsWidget extends StatelessWidget {
  const GateHomeWaitingRequestActionsWidget(
      {super.key, this.onCallPressed, this.onCancelPressed});

  final VoidCallback? onCallPressed;
  final VoidCallback? onCancelPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: AppCardPillButton(
            label: LocaleKeys.gateHomeCallResident.tr(),
            icon: AppIcons.phone,
            backgroundColor: AppColors.lime,
            foregroundColor: AppColors.ink,
            onPressed: onCallPressed ?? () {},
          ),
        ),
        Gap.w8,
        Expanded(
          child: AppCardPillButton(
            label: LocaleKeys.gateHomeCancelRequest.tr(),
            icon: AppIcons.x,
            backgroundColor: palette.circle,
            foregroundColor: palette.text,
            onPressed: onCancelPressed ?? () {},
          ),
        ),
      ],
    );
  }
}

class GateHomeWaitingRequestCardWidget extends StatelessWidget {
  const GateHomeWaitingRequestCardWidget(
      {super.key,
      required this.request,
      this.onCallPressed,
      this.onCancelPressed});

  final GateWaitingRequestEntity request;
  final VoidCallback? onCallPressed;
  final VoidCallback? onCancelPressed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateHomeWaitingRequestHeaderWidget(request: request),
          Gap.h16,
          GateHomeWaitingRequestActionsWidget(
              onCallPressed: onCallPressed, onCancelPressed: onCancelPressed),
        ],
      ),
    );
  }
}

class GateHomeWaitingRequestHeaderWidget extends StatelessWidget {
  const GateHomeWaitingRequestHeaderWidget({super.key, required this.request});

  final GateWaitingRequestEntity request;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        AppLetterAvatar(letter: request.letter),
        Gap.w12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(request.visitorName,
                  style: AppTextStyles.rowTitle.tint(palette.text)),
              Text(request.destination,
                  style: AppTextStyles.secondary.tint(palette.textSecondary)),
            ],
          ),
        ),
        Gap.w12,
        AppCountdownChip(initialSeconds: request.secondsLeft),
      ],
    );
  }
}

class GateHomeWaitingRequestsSectionWidget extends StatelessWidget {
  const GateHomeWaitingRequestsSectionWidget(
      {super.key,
      required this.requests,
      this.onSeeAllPressed,
      this.onCallPressed,
      this.onCancelPressed});

  final List<GateWaitingRequestEntity> requests;
  final VoidCallback? onSeeAllPressed;
  final ValueChanged<GateWaitingRequestEntity>? onCallPressed;
  final ValueChanged<GateWaitingRequestEntity>? onCancelPressed;

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: LocaleKeys.gateHomeWaitingTitle.tr(),
          linkLabel: LocaleKeys.commonAll.tr(),
          onLinkPressed: onSeeAllPressed ?? () {},
        ),
        AppSpacedColumn(children: [
          for (final request in requests)
            GateHomeWaitingRequestCardWidget(
              request: request,
              onCallPressed:
                  onCallPressed == null ? null : () => onCallPressed!(request),
              onCancelPressed: onCancelPressed == null
                  ? null
                  : () => onCancelPressed!(request),
            )
        ]),
      ],
    );
  }
}

class GateInsideBody extends StatelessWidget {
  const GateInsideBody({
    super.key,
    required this.totalCount,
    required this.filters,
    required this.visits,
    this.onFilterSelected,
  });

  final int totalCount;
  final List<String> filters;
  final List<GateVisitEntity> visits;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.gateInsideTitle.tr(),
          subtitle: LocaleKeys.gateInsideSubtitle
              .tr(namedArgs: {'count': '$totalCount'}),
        ),
        AppSelectableFilterChipRow(
            labels: filters, onSelected: onFilterSelected),
        Gap.h16,
        GateVisitListWidget(visits: visits),
      ],
    );
  }
}

class GateInsideOverstayBannerWidget extends StatelessWidget {
  const GateInsideOverstayBannerWidget(
      {super.key, required this.overstayedCount, this.onViewPressed});

  final int overstayedCount;
  final VoidCallback? onViewPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppDarkCard(
        child: Builder(
          builder: (context) => Row(
            children: [
              const AppIconCircle(icon: AppIcons.clockAlert),
              Gap.w12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocaleKeys.gateInsideOverstayTitle
                          .tr(namedArgs: {'count': '$overstayedCount'}),
                      style: AppTextStyles.rowTitle.tint(context.palette.text),
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.fade,
                    ),
                    Text(
                      LocaleKeys.gateInsideOverstayLine.tr(),
                      style: AppTextStyles.secondary
                          .tint(context.palette.textSecondary),
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              Gap.w12,
              AppSmallPillButton(
                  label: LocaleKeys.commonView.tr(),
                  isFilled: false,
                  onPressed: onViewPressed ?? () {}),
            ],
          ),
        ),
      ),
    );
  }
}

class GateMoreBody extends StatelessWidget {
  const GateMoreBody({
    super.key,
    this.nextPatrolTime,
    this.coverName,
    this.nextShiftName,
    required this.shiftEndTime,
  });

  final String? nextPatrolTime;
  final String? coverName;
  final String? nextShiftName;
  final String shiftEndTime;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onLongPress: () => context.push(GateRoutes.help),
          child: AppPageHeader(title: LocaleKeys.commonMore.tr()),
        ),
        GateMoreMenuListWidget(
          nextPatrolTime: nextPatrolTime,
          coverName: coverName,
          nextShiftName: nextShiftName,
          shiftEndTime: shiftEndTime,
        ),
        Gap.h24,
        const GateMoreSignOutButtonWidget(),
      ],
    );
  }
}

class GateMoreMenuListWidget extends StatelessWidget {
  const GateMoreMenuListWidget({
    super.key,
    this.nextPatrolTime,
    this.coverName,
    this.nextShiftName,
    required this.shiftEndTime,
  });

  /// Null with a backend (no patrol schedule, cover or next person yet):
  /// the rows then show a general line instead of a name or a time.
  final String? nextPatrolTime;
  final String? coverName;
  final String? nextShiftName;
  final String shiftEndTime;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppSpacedColumn(
        children: [
          AppListRowCard(
            icon: AppIcons.route,
            title: LocaleKeys.gateMorePatrol.tr(),
            subtitle: nextPatrolTime == null
                ? LocaleKeys.gateMorePatrolLineBackend.tr()
                : LocaleKeys.gateMorePatrolLine
                    .tr(namedArgs: {'time': formatClock(nextPatrolTime!)}),
            onTap: () => context.push(GateRoutes.patrol),
          ),
          AppListRowCard(
            icon: AppIcons.triangleAlert,
            title: LocaleKeys.gateMoreReport.tr(),
            subtitle: LocaleKeys.gateMoreReportLine.tr(),
            onTap: () => context.push(GateRoutes.reportIssue),
          ),
          AppListRowCard(
            icon: AppIcons.coffee,
            title: LocaleKeys.gateMoreStartBreak.tr(),
            subtitle: coverName == null
                ? LocaleKeys.gateMoreStartBreakLineBackend.tr()
                : LocaleKeys.gateMoreStartBreakLine
                    .tr(namedArgs: {'name': coverName!}),
            onTap: () => context.push(AppRoutes.breakFor(StaffRole.gate)),
          ),
          AppListRowCard(
            icon: AppIcons.arrowLeftRight,
            title: LocaleKeys.gateMoreHandover.tr(),
            subtitle: nextShiftName == null
                ? LocaleKeys.gateMoreHandoverLineBackend
                    .tr(namedArgs: {'time': formatClock(shiftEndTime)})
                : LocaleKeys.gateMoreHandoverLine.tr(
                    namedArgs: {
                      'name': nextShiftName!,
                      'time': formatClock(shiftEndTime)
                    },
                  ),
            onTap: () => context.push(AppRoutes.shiftEndFor(StaffRole.gate)),
          ),
        ],
      ),
    );
  }
}

class GateMoreSignOutButtonWidget extends StatelessWidget {
  const GateMoreSignOutButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppSecondaryButton(
        label: LocaleKeys.commonSignOut.tr(),
        icon: AppIcons.logOut,
        onPressed: () => context.go(AppRoutes.rolePicker),
      ),
    );
  }
}

class GateNotificationsBody extends StatelessWidget {
  const GateNotificationsBody({
    super.key,
    required this.filters,
    required this.sections,
    this.onMarkAllReadPressed,
    this.onNotificationPressed,
  });

  final List<String> filters;
  final List<GateNotificationSectionEntity> sections;
  final VoidCallback? onMarkAllReadPressed;
  final ValueChanged<GateNotificationEntity>? onNotificationPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSelectableSegmentedControl(labels: filters),
          for (final section in sections)
            GateNotificationsSectionWidget(
              section: section,
              onLinkPressed: onMarkAllReadPressed,
              onNotificationPressed: onNotificationPressed,
            ),
        ],
      ),
    );
  }
}

class GateNotificationsSectionWidget extends StatelessWidget {
  const GateNotificationsSectionWidget({
    super.key,
    required this.section,
    this.onLinkPressed,
    this.onNotificationPressed,
  });

  final GateNotificationSectionEntity section;
  final VoidCallback? onLinkPressed;
  final ValueChanged<GateNotificationEntity>? onNotificationPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: section.title,
          linkLabel: section.linkLabel,
          onLinkPressed:
              section.linkLabel == null ? null : (onLinkPressed ?? () {}),
        ),
        for (var i = 0; i < section.items.length; i++) ...[
          if (i > 0) Gap.h8,
          AppNotificationCard(
            newLabel: LocaleKeys.notificationsNewBadge.tr(),
            onTap: onNotificationPressed == null
                ? null
                : () => onNotificationPressed!(section.items[i]),
            data: AppNotificationData(
              icon: section.items[i].icon,
              title: section.items[i].title,
              line: section.items[i].line,
              time: section.items[i].time,
              isUnread: section.items[i].isUnread,
            ),
          ),
        ],
      ],
    );
  }
}

class GatePatrolActionsWidget extends StatelessWidget {
  const GatePatrolActionsWidget(
      {super.key, this.onScanPressed, this.onCantFindPressed});

  final VoidCallback? onScanPressed;
  final VoidCallback? onCantFindPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      secondary: AppSecondaryButton(
        label: LocaleKeys.gatePatrolCantFindTag.tr(),
        icon: AppIcons.circleHelp,
        onPressed: onCantFindPressed,
      ),
      primary: AppPrimaryButton(
        label: LocaleKeys.gatePatrolScanTag.tr(),
        icon: AppIcons.nfc,
        onPressed: onScanPressed,
      ),
    );
  }
}

class GatePatrolBody extends StatelessWidget {
  const GatePatrolBody({super.key, required this.point});

  final GatePatrolPointEntity point;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: GatePatrolTargetWidget()),
          Gap.h24,
          GatePatrolPointHeadingWidget(number: point.number, name: point.name),
          Gap.h24,
          AppCard(
            child: AppInfoList(
              lines: [
                AppInfoLineData(
                  icon: AppIcons.searchCheck,
                  label: LocaleKeys.gatePatrolCheckFor.tr(),
                  value: point.checkFor,
                ),
                if (point.distanceMeters case final meters?)
                  AppInfoLineData(
                    icon: AppIcons.footprints,
                    label: LocaleKeys.gatePatrolDistance.tr(),
                    value: LocaleKeys.gatePatrolMeters
                        .tr(namedArgs: {'count': ltrIsolate('$meters')}),
                  ),
                if (point.nextPointName case final next?)
                  AppInfoLineData(
                    icon: forwardArrowIcon(context),
                    label: LocaleKeys.gatePatrolNextPoint.tr(),
                    value: next,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GatePatrolPointHeadingWidget extends StatelessWidget {
  const GatePatrolPointHeadingWidget(
      {super.key, required this.number, required this.name});

  final int number;
  final String name;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Text(
          LocaleKeys.gatePatrolPointTitle
              .tr(namedArgs: {'number': ltrIsolate('$number'), 'name': name}),
          textAlign: TextAlign.center,
          style: AppTextStyles.title.tint(palette.text),
        ),
        Gap.h4,
        Text(
          LocaleKeys.gatePatrolTapHint.tr(),
          textAlign: TextAlign.center,
          style: AppTextStyles.body.tint(palette.textSecondary),
        ),
      ],
    );
  }
}

class GatePatrolProgressChipWidget extends StatelessWidget {
  const GatePatrolProgressChipWidget(
      {super.key, required this.doneCount, required this.totalCount});

  final int doneCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return AppStatusChip(
      icon: AppIcons.route,
      label: LocaleKeys.gatePatrolProgress.tr(
        namedArgs: {
          'done': ltrIsolate('$doneCount'),
          'total': ltrIsolate('$totalCount')
        },
      ),
    );
  }
}

class GatePatrolTargetWidget extends StatelessWidget {
  const GatePatrolTargetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.patrolOuterRing,
      height: AppSizes.patrolOuterRing,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.graphite, width: AppSizes.hairline),
      ),
      child: Container(
        width: AppSizes.patrolInnerRing,
        height: AppSizes.patrolInnerRing,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border:
              Border.all(color: AppColors.graphite, width: AppSizes.hairline),
        ),
        child: Container(
          width: AppSizes.patrolTarget,
          height: AppSizes.patrolTarget,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
              color: AppColors.charcoal, shape: BoxShape.circle),
          child: Icon(AppIcons.nfc,
              size: AppSizes.takeoverIcon, color: AppColors.lime),
        ),
      ),
    );
  }
}

class GatePatrolRecordedActionsWidget extends StatelessWidget {
  const GatePatrolRecordedActionsWidget(
      {super.key, this.onNextPressed, this.onIssuePressed});

  final VoidCallback? onNextPressed;
  final VoidCallback? onIssuePressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      secondary: AppSecondaryButton(
        label: LocaleKeys.gatePatrolIssueHere.tr(),
        icon: AppIcons.triangleAlert,
        onPressed: onIssuePressed,
      ),
      primary: AppPrimaryButton(
        label: LocaleKeys.gatePatrolAllGoodNext.tr(),
        icon: forwardArrowIcon(context),
        onPressed: onNextPressed,
      ),
    );
  }
}

class GatePatrolRecordedBody extends StatelessWidget {
  const GatePatrolRecordedBody({
    super.key,
    required this.pointNumber,
    required this.pointName,
    required this.recordedAt,
    required this.nextPointName,
    required this.distanceMeters,
    required this.remainingPoints,
  });

  final int pointNumber;
  final String pointName;
  final String recordedAt;
  final String nextPointName;
  final int distanceMeters;
  final int remainingPoints;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTakeoverHero(
            icon: AppIcons.check,
            title: LocaleKeys.gatePatrolRecordedTitle
                .tr(namedArgs: {'number': ltrIsolate('$pointNumber')}),
            line: LocaleKeys.gatePatrolRecordedLine.tr(namedArgs: {
              'name': pointName,
              'time': formatClock(recordedAt)
            }),
          ),
          Gap.h32,
          AppCard(
            child: AppInfoList(
              lines: [
                AppInfoLineData(
                  icon: forwardArrowIcon(context),
                  label: LocaleKeys.gatePatrolNextPoint.tr(),
                  value: nextPointName,
                ),
                AppInfoLineData(
                  icon: AppIcons.footprints,
                  label: LocaleKeys.gatePatrolDistance.tr(),
                  value: LocaleKeys.gatePatrolMeters
                      .tr(namedArgs: {'count': ltrIsolate('$distanceMeters')}),
                ),
                AppInfoLineData(
                  icon: AppIcons.route,
                  label: LocaleKeys.gatePatrolRemaining.tr(),
                  value: LocaleKeys.gatePatrolRemainingPoints
                      .tr(namedArgs: {'count': ltrIsolate('$remainingPoints')}),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GatePlateBody extends StatelessWidget {
  const GatePlateBody(
      {super.key,
      required this.recentPlates,
      this.onCameraPressed,
      this.lettersController,
      this.digitsController});

  final List<GatePlateEntity> recentPlates;
  final VoidCallback? onCameraPressed;
  final TextEditingController? lettersController;
  final TextEditingController? digitsController;

  @override
  Widget build(BuildContext context) {
    return GatePlateFormWidget(
      recentPlates: recentPlates,
      onCameraPressed: onCameraPressed,
      lettersController: lettersController,
      digitsController: digitsController,
    );
  }
}

class GatePlateEntryCardWidget extends StatelessWidget {
  const GatePlateEntryCardWidget({
    super.key,
    required this.lettersController,
    required this.digitsController,
    this.onCameraPressed,
  });

  final TextEditingController lettersController;
  final TextEditingController digitsController;
  final VoidCallback? onCameraPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.gatePlateLabel.tr(),
              style: AppTextStyles.label.tint(palette.textSecondary)),
          Gap.h8,
          AppPlateField(
            lettersController: lettersController,
            digitsController: digitsController,
            lettersHint: LocaleKeys.gateSamplePlateLettersA.tr(),
            digitsHint: '4821',
          ),
          Gap.h8,
          Text(LocaleKeys.gatePlateHelper.tr(),
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
          Gap.h16,
          AppSecondaryButton(
            label: LocaleKeys.gatePlateCamera.tr(),
            icon: AppIcons.camera,
            isOnCard: true,
            height: AppSizes.cardButton,
            onPressed: onCameraPressed ?? () {},
          ),
        ],
      ),
    );
  }
}

class GatePlateFormWidget extends StatefulWidget {
  const GatePlateFormWidget(
      {super.key,
      required this.recentPlates,
      this.onCameraPressed,
      this.lettersController,
      this.digitsController});

  final List<GatePlateEntity> recentPlates;
  final VoidCallback? onCameraPressed;

  /// Given by the screen when it checks the plate; else kept here.
  final TextEditingController? lettersController;
  final TextEditingController? digitsController;

  @override
  State<GatePlateFormWidget> createState() => _GatePlateFormWidgetState();
}

class _GatePlateFormWidgetState extends State<GatePlateFormWidget> {
  late final TextEditingController _ownLetters = TextEditingController();
  late final TextEditingController _ownDigits = TextEditingController();

  TextEditingController get _lettersController =>
      widget.lettersController ?? _ownLetters;

  TextEditingController get _digitsController =>
      widget.digitsController ?? _ownDigits;

  void _fillPlate(GatePlateEntity plate) {
    _lettersController.text = plate.letters;
    _digitsController.text = plate.digits;
  }

  @override
  void dispose() {
    _ownLetters.dispose();
    _ownDigits.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GatePlateEntryCardWidget(
            lettersController: _lettersController,
            digitsController: _digitsController,
            onCameraPressed: widget.onCameraPressed,
          ),
          AppSectionHeader(title: LocaleKeys.gatePlateRecent.tr()),
          GatePlateRecentPlatesWidget(
              plates: widget.recentPlates, onPlateSelected: _fillPlate),
        ],
      ),
    );
  }
}

class GatePlateRecentPlatesWidget extends StatelessWidget {
  const GatePlateRecentPlatesWidget(
      {super.key, required this.plates, this.onPlateSelected});

  final List<GatePlateEntity> plates;
  final ValueChanged<GatePlateEntity>? onPlateSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        for (final plate in plates)
          AppFilterChip(
            label: formatPlate(plate.letters, plate.digits),
            icon: AppIcons.car,
            onTap:
                onPlateSelected == null ? null : () => onPlateSelected!(plate),
          ),
      ],
    );
  }
}

class GatePlateSearchActionsWidget extends StatelessWidget {
  const GatePlateSearchActionsWidget(
      {super.key, this.onSearchPressed, this.onUnknownPreview});

  final VoidCallback? onSearchPressed;
  final VoidCallback? onUnknownPreview;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      primary: GestureDetector(
        onLongPress: onUnknownPreview,
        child: AppPrimaryButton(
          label: LocaleKeys.gatePlateSearch.tr(),
          icon: AppIcons.search,
          onPressed: onSearchPressed,
        ),
      ),
    );
  }
}

class GatePlateResultActionsWidget extends StatelessWidget {
  const GatePlateResultActionsWidget({
    super.key,
    required this.result,
    required this.ownerName,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
  });

  final GatePlateResult result;
  final String ownerName;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    final isRegistered = result == GatePlateResult.registered;
    return AppPinnedActions(
      secondary: AppSecondaryButton(
        label: isRegistered
            ? LocaleKeys.gatePlateOpenProfile.tr(namedArgs: {'name': ownerName})
            : LocaleKeys.gatePlateReportCar.tr(),
        icon: isRegistered ? AppIcons.user : AppIcons.triangleAlert,
        onPressed: onSecondaryPressed,
      ),
      primary: AppPrimaryButton(
        label: isRegistered
            ? LocaleKeys.gatePlateLogCarEntry.tr()
            : LocaleKeys.gatePlateRegisterVisitor.tr(),
        icon: isRegistered ? AppIcons.logIn : AppIcons.userPlus,
        onPressed: onPrimaryPressed,
      ),
    );
  }
}

class GatePlateResultBody extends StatelessWidget {
  const GatePlateResultBody({
    super.key,
    required this.result,
    required this.plate,
    required this.carName,
    required this.owner,
    required this.facts,
  });

  final GatePlateResult result;
  final GatePlateEntity plate;
  final String carName;
  final GateResidentEntity owner;
  final List<GateFactEntity> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GatePlateResultPlateCardWidget(
              result: result, plate: plate, carName: carName),
          Gap.h12,
          switch (result) {
            GatePlateResult.registered => GatePersonFactsCardWidget(
                letter: owner.letter,
                name: owner.name,
                line: owner.line,
                facts: facts,
              ),
            GatePlateResult.unknown =>
              const GatePlateResultVisitorHintCardWidget(),
          },
        ],
      ),
    );
  }
}

class GatePlateResultPlateCardWidget extends StatelessWidget {
  const GatePlateResultPlateCardWidget({
    super.key,
    required this.result,
    required this.plate,
    required this.carName,
  });

  final GatePlateResult result;
  final GatePlateEntity plate;
  final String carName;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPlateField(letters: plate.letters, digits: plate.digits),
          Gap.h12,
          switch (result) {
            GatePlateResult.registered =>
              GatePlateResultRegisteredStatusWidget(carName: carName),
            GatePlateResult.unknown =>
              const GatePlateResultUnknownStatusWidget(),
          },
        ],
      ),
    );
  }
}

class GatePlateResultRegisteredStatusWidget extends StatelessWidget {
  const GatePlateResultRegisteredStatusWidget(
      {super.key, required this.carName});

  final String carName;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppStatusChip(
            icon: AppIcons.badgeCheck,
            label: LocaleKeys.gatePlateRegistered.tr()),
        Gap.w12,
        Expanded(
          child: Text(
            carName,
            textAlign: TextAlign.end,
            style: AppTextStyles.rowTitle.tint(context.palette.text),
          ),
        ),
      ],
    );
  }
}

class GatePlateResultUnknownStatusWidget extends StatelessWidget {
  const GatePlateResultUnknownStatusWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppStatusChip(
            icon: AppIcons.circleHelp, label: LocaleKeys.gatePlateUnknown.tr()),
        Gap.h8,
        Text(LocaleKeys.gatePlateUnknownLine.tr(),
            style: AppTextStyles.body.tint(context.palette.textSecondary)),
      ],
    );
  }
}

class GatePlateResultVisitorHintCardWidget extends StatelessWidget {
  const GatePlateResultVisitorHintCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return AppDarkCard(
      child: Builder(
        builder: (context) => Row(
          children: [
            const AppIconCircle(icon: AppIcons.info),
            Gap.w12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.gatePlateVisitorHintTitle.tr(),
                    style: AppTextStyles.rowTitle.tint(context.palette.text),
                  ),
                  Text(
                    LocaleKeys.gatePlateVisitorHintLine.tr(),
                    style: AppTextStyles.secondary
                        .tint(context.palette.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GateRefuseReasonActionsWidget extends StatelessWidget {
  const GateRefuseReasonActionsWidget(
      {super.key, required this.residentName, this.onLogPressed});

  final String residentName;
  final VoidCallback? onLogPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation:
          LocaleKeys.gateRefuseReasonHint.tr(namedArgs: {'name': residentName}),
      primary: AppPrimaryButton(
        label: LocaleKeys.gateResultLogRefusal.tr(),
        icon: AppIcons.check,
        onPressed: onLogPressed,
      ),
    );
  }
}

class GateRefuseReasonBody extends StatelessWidget {
  const GateRefuseReasonBody({
    super.key,
    required this.personLetter,
    required this.personName,
    required this.personLine,
    required this.reasons,
    this.onReasonChanged,
    this.noteController,
  });

  final String personLetter;
  final String personName;
  final String personLine;
  final List<AppChoiceData> reasons;
  final ValueChanged<int>? onReasonChanged;
  final TextEditingController? noteController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
              child: GatePersonHeaderWidget(
                  letter: personLetter, name: personName, line: personLine)),
          AppSectionHeader(title: LocaleKeys.gateRefuseReasonQuestion.tr()),
          AppChoiceList(choices: reasons, onChanged: onReasonChanged),
          Gap.h12,
          GateRefuseReasonNoteCardWidget(controller: noteController),
        ],
      ),
    );
  }
}

class GateRefuseReasonNoteCardWidget extends StatelessWidget {
  const GateRefuseReasonNoteCardWidget({super.key, this.controller});

  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AppTextField(
        label: LocaleKeys.gateRefuseReasonNote.tr(),
        icon: AppIcons.pencil,
        hint: LocaleKeys.gateRefuseReasonNoteHint.tr(),
        controller: controller,
      ),
    );
  }
}

class GateReportIssueActionsWidget extends StatelessWidget {
  const GateReportIssueActionsWidget(
      {super.key, required this.supervisorName, this.onSendPressed});

  final String supervisorName;
  final VoidCallback? onSendPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation:
          LocaleKeys.gateReportHint.tr(namedArgs: {'name': supervisorName}),
      primary: AppPrimaryButton(
        label: LocaleKeys.gateReportSend.tr(),
        icon: AppIcons.send,
        onPressed: onSendPressed,
      ),
    );
  }
}

class GateReportIssueBody extends StatelessWidget {
  const GateReportIssueBody({
    super.key,
    required this.locationName,
    required this.issues,
    this.onIssueChanged,
    this.descriptionController,
    this.photos = const [],
    this.onAttachPhotoPressed,
    this.onRemovePhoto,
  });

  final String locationName;
  final List<AppChoiceData> issues;
  final ValueChanged<int>? onIssueChanged;
  final TextEditingController? descriptionController;
  final List<Uint8List> photos;
  final VoidCallback? onAttachPhotoPressed;
  final ValueChanged<int>? onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateReportIssueLocationCardWidget(locationName: locationName),
          AppSectionHeader(title: LocaleKeys.gateReportQuestion.tr()),
          AppChoiceList(choices: issues, onChanged: onIssueChanged),
          Gap.h12,
          GateReportIssueDetailsCardWidget(
            descriptionController: descriptionController,
            photos: photos,
            onAttachPhotoPressed: onAttachPhotoPressed,
            onRemovePhoto: onRemovePhoto,
          ),
        ],
      ),
    );
  }
}

class GateReportIssueDetailsCardWidget extends StatelessWidget {
  const GateReportIssueDetailsCardWidget({
    super.key,
    this.onAttachPhotoPressed,
    this.descriptionController,
    this.photos = const [],
    this.maxPhotos = 3,
    this.onRemovePhoto,
  });

  final VoidCallback? onAttachPhotoPressed;
  final TextEditingController? descriptionController;

  /// The attached photos, shown as small squares above the button.
  final List<Uint8List> photos;
  final int maxPhotos;
  final ValueChanged<int>? onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppNoteField(
            label: LocaleKeys.gateReportDescription.tr(),
            hint: LocaleKeys.gateReportDescriptionHint.tr(),
            controller: descriptionController,
            isOnCard: true,
          ),
          if (photos.isNotEmpty) ...[
            Gap.h16,
            Wrap(
              spacing: AppSpace.s8,
              runSpacing: AppSpace.s8,
              children: [
                for (var index = 0; index < photos.length; index++)
                  _PhotoThumb(
                    bytes: photos[index],
                    onRemovePressed: onRemovePhoto == null
                        ? null
                        : () => onRemovePhoto!(index),
                  ),
              ],
            ),
            Gap.h8,
            Text(
              LocaleKeys.gateReportPhotosCount
                  .tr(namedArgs: {'count': '${photos.length}'}),
              style: AppTextStyles.secondary.tint(palette.textSecondary),
            ),
          ],
          if (photos.length < maxPhotos) ...[
            Gap.h16,
            AppSecondaryButton(
              label: photos.isEmpty
                  ? LocaleKeys.gateReportAttachPhoto.tr()
                  : LocaleKeys.gateReportAttachAnother.tr(),
              icon: AppIcons.camera,
              isOnCard: true,
              height: AppSizes.cardButton,
              onPressed: onAttachPhotoPressed ?? () {},
            ),
          ],
        ],
      ),
    );
  }
}

class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({required this.bytes, this.onRemovePressed});

  final Uint8List bytes;
  final VoidCallback? onRemovePressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final side = AppSpace.s64 + AppSpace.s8;
    return SizedBox(
      width: side,
      height: side,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: AppRadii.tileAll,
              child: Image.memory(bytes, fit: BoxFit.cover),
            ),
          ),
          if (onRemovePressed != null)
            PositionedDirectional(
              top: AppSpace.s4,
              end: AppSpace.s4,
              child: AppPressable(
                onTap: onRemovePressed,
                semanticLabel: LocaleKeys.gateReportRemovePhoto.tr(),
                builder: (context, pressed) => Container(
                  width: AppSizes.smallRoundButton * 0.75,
                  height: AppSizes.smallRoundButton * 0.75,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: pressed ? palette.pressed : palette.card,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(AppIcons.x,
                      size: AppSizes.icon * 0.7, color: palette.iconPlain),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class GateReportIssueLocationCardWidget extends StatelessWidget {
  const GateReportIssueLocationCardWidget(
      {super.key, required this.locationName});

  final String locationName;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(icon: AppIcons.mapPin, label: locationName),
          Gap.h8,
          Text(
            LocaleKeys.gateReportAutoLocation.tr(),
            style: AppTextStyles.secondary.tint(context.palette.textSecondary),
          ),
        ],
      ),
    );
  }
}

class GateResidentAnswerActionsWidget extends StatelessWidget {
  const GateResidentAnswerActionsWidget({
    super.key,
    required this.answer,
    required this.residentName,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
  });

  final GateResidentAnswer answer;
  final String residentName;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: switch (answer) {
        GateResidentAnswer.approved => LocaleKeys.gateResultAllowedHint
            .tr(namedArgs: {'name': residentName}),
        GateResidentAnswer.refused => LocaleKeys.gateAnswerRefusedHint.tr(),
        GateResidentAnswer.noAnswer => LocaleKeys.gateAnswerNoAnswerHint.tr(),
      },
      secondary: answer == GateResidentAnswer.noAnswer
          ? AppSecondaryButton(
              label: LocaleKeys.gateResultLogRefusal.tr(),
              icon: AppIcons.x,
              onPressed: onSecondaryPressed,
            )
          : null,
      primary: switch (answer) {
        GateResidentAnswer.approved => AppPrimaryButton(
            label: LocaleKeys.gateResultAllowEntry.tr(),
            icon: AppIcons.logIn,
            onPressed: onPrimaryPressed,
          ),
        GateResidentAnswer.refused => AppPrimaryButton(
            label: LocaleKeys.gateResultBackToScan.tr(),
            icon: AppIcons.scanLine,
            onPressed: onPrimaryPressed,
          ),
        GateResidentAnswer.noAnswer => AppPrimaryButton(
            label: LocaleKeys.gateResultCallName
                .tr(namedArgs: {'name': residentName}),
            icon: AppIcons.phone,
            onPressed: onPrimaryPressed,
          ),
      },
    );
  }
}

class GateResidentAnswerBody extends StatelessWidget {
  const GateResidentAnswerBody(
      {super.key,
      required this.answer,
      required this.request,
      required this.facts});

  final GateResidentAnswer answer;
  final GateVisitRequestEntity request;
  final List<GateFactEntity> facts;

  @override
  Widget build(BuildContext context) {
    final showsVisitor = answer == GateResidentAnswer.approved;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateResidentAnswerHeroWidget(
            answer: answer,
            residentName: request.residentName,
            visitorName: request.visitorName,
          ),
          Gap.h12,
          GatePersonFactsCardWidget(
            letter: showsVisitor ? request.visitorLetter : null,
            name: showsVisitor ? request.visitorName : null,
            line: showsVisitor ? request.visitorLine : null,
            facts: facts,
          ),
        ],
      ),
    );
  }
}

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

class GateScanResultActionsWidget extends StatelessWidget {
  const GateScanResultActionsWidget({
    super.key,
    required this.status,
    required this.explanation,
    this.residentName,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
  });

  final GateScanStatus status;
  final String explanation;
  final String? residentName;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: explanation,
      secondary: switch (status) {
        GateScanStatus.allowed || GateScanStatus.worker => AppSecondaryButton(
            label: LocaleKeys.gateResultRefuseEntry.tr(),
            icon: AppIcons.x,
            onPressed: onSecondaryPressed,
          ),
        GateScanStatus.refused => AppSecondaryButton(
            label: LocaleKeys.gateResultCallName
                .tr(namedArgs: {'name': residentName ?? ''}),
            icon: AppIcons.phone,
            onPressed: onSecondaryPressed,
          ),
        GateScanStatus.lockdown => AppSecondaryButton(
            label: LocaleKeys.gateResultCallControlRoom.tr(),
            icon: AppIcons.phone,
            onPressed: onSecondaryPressed,
          ),
        GateScanStatus.resident => null,
      },
      primary: switch (status) {
        GateScanStatus.allowed => AppPrimaryButton(
            label: LocaleKeys.gateResultAllowEntry.tr(),
            icon: AppIcons.logIn,
            onPressed: onPrimaryPressed,
          ),
        GateScanStatus.worker => AppPrimaryButton(
            label: LocaleKeys.gateResultKeepIdAndAllow.tr(),
            icon: AppIcons.idCard,
            onPressed: onPrimaryPressed,
          ),
        GateScanStatus.refused => AppPrimaryButton(
            label: LocaleKeys.gateResultLogRefusal.tr(),
            icon: AppIcons.check,
            onPressed: onPrimaryPressed,
          ),
        GateScanStatus.resident => AppPrimaryButton(
            label: LocaleKeys.gateResultScanNext.tr(),
            icon: AppIcons.scanLine,
            onPressed: onPrimaryPressed,
          ),
        GateScanStatus.lockdown => AppPrimaryButton(
            label: LocaleKeys.gateResultBackToScan.tr(),
            icon: AppIcons.scanLine,
            onPressed: onPrimaryPressed,
          ),
      },
    );
  }
}

class GateScanResultBody extends StatelessWidget {
  const GateScanResultBody({super.key, required this.result});

  final GateScanResultEntity result;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateScanResultHeroWidget(
              status: result.status, reason: result.reason),
          Gap.h12,
          GatePersonFactsCardWidget(
            letter: result.personLetter,
            name: result.personName,
            line: result.personLine,
            facts: result.facts,
          ),
        ],
      ),
    );
  }
}

class GateScanResultHeroWidget extends StatelessWidget {
  const GateScanResultHeroWidget(
      {super.key, required this.status, required this.reason});

  final GateScanStatus status;
  final String reason;

  @override
  Widget build(BuildContext context) {
    return AppResultHero(
      isAllowed: status.isAllowed,
      icon: status == GateScanStatus.lockdown ? AppIcons.siren : null,
      line: reason,
      title: switch (status) {
        GateScanStatus.allowed ||
        GateScanStatus.worker =>
          LocaleKeys.gateResultAllowedTitle.tr(),
        GateScanStatus.resident => LocaleKeys.gateResultWelcomeBack.tr(),
        GateScanStatus.refused => LocaleKeys.gateResultRefusedTitle.tr(),
        GateScanStatus.lockdown => LocaleKeys.gateResultLockdownTitle.tr(),
      },
    );
  }
}

class GateScannerBody extends StatelessWidget {
  const GateScannerBody(
      {super.key,
      this.onCodeScanned,
      this.onLockdownPreview,
      this.onManualEntryPressed,
      this.camera});

  final VoidCallback? onCodeScanned;
  final VoidCallback? onLockdownPreview;
  final VoidCallback? onManualEntryPressed;
  final Widget? camera;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onCodeScanned,
            onLongPress: onLockdownPreview,
            child: AppScanViewfinder(
                hint: LocaleKeys.gateScannerHint.tr(), camera: camera),
          ),
          Gap.h24,
          AppSecondaryButton(
            label: LocaleKeys.gateScannerManualEntry.tr(),
            icon: AppIcons.keyboard,
            onPressed: onManualEntryPressed ?? () {},
          ),
        ],
      ),
    );
  }
}

class GateScannerDemoPassesSheetWidget extends StatelessWidget {
  const GateScannerDemoPassesSheetWidget(
      {super.key, required this.passes, this.onPassSelected});

  final List<GateDemoPassEntity> passes;
  final ValueChanged<GateDemoPassEntity>? onPassSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.gateScannerDemoTitle.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(LocaleKeys.gateScannerDemoLine.tr(),
            style: AppTextStyles.secondary.tint(palette.textSecondary)),
        Gap.h12,
        for (final pass in passes)
          AppSheetListRow(
            letter: pass.letter,
            title: pass.name,
            subtitle: pass.line,
            onTap: onPassSelected == null ? null : () => onPassSelected!(pass),
          ),
      ],
    );
  }
}

class GateSearchBody extends StatelessWidget {
  const GateSearchBody(
      {super.key,
      required this.filters,
      required this.sections,
      this.onPersonPressed,
      this.onPersonSelected,
      this.onQueryChanged,
      this.emptyState});

  final List<String> filters;
  final List<GateSearchSectionEntity> sections;
  final VoidCallback? onPersonPressed;
  final ValueChanged<GateResidentEntity>? onPersonSelected;
  final ValueChanged<String>? onQueryChanged;

  /// Shown under the field when there are no sections.
  final Widget? emptyState;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppTextField(
            icon: AppIcons.search,
            hint: LocaleKeys.gateSearchHint.tr(),
            isOnPage: true,
            autofocus: true,
            onChanged: onQueryChanged,
          ),
        ),
        Gap.h16,
        AppSelectableFilterChipRow(labels: filters),
        for (final section in sections)
          GateSearchResultsSectionWidget(
              section: section,
              onPersonPressed: onPersonPressed,
              onPersonSelected: onPersonSelected),
        if (sections.isEmpty && emptyState != null) emptyState!,
      ],
    );
  }
}

class GateSearchResultsSectionWidget extends StatelessWidget {
  const GateSearchResultsSectionWidget(
      {super.key,
      required this.section,
      this.onPersonPressed,
      this.onPersonSelected});

  final GateSearchSectionEntity section;
  final VoidCallback? onPersonPressed;
  final ValueChanged<GateResidentEntity>? onPersonSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(title: section.title),
          for (var i = 0; i < section.people.length; i++) ...[
            if (i > 0) Gap.h8,
            AppListRowCard(
              letter: section.people[i].letter,
              title: section.people[i].name,
              subtitle: section.people[i].line,
              onTap: onPersonSelected != null
                  ? () => onPersonSelected!(section.people[i])
                  : onPersonPressed ?? () {},
            ),
          ],
        ],
      ),
    );
  }
}

class GatePersonFactsCardWidget extends StatelessWidget {
  const GatePersonFactsCardWidget(
      {super.key, required this.facts, this.letter, this.name, this.line});

  final List<GateFactEntity> facts;
  final String? letter;
  final String? name;
  final String? line;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (letter != null && name != null && line != null) ...[
            GatePersonHeaderWidget(letter: letter!, name: name!, line: line!),
            Gap.h12,
          ],
          AppInfoList(
            lines: [
              for (final fact in facts)
                AppInfoLineData(
                    icon: fact.icon, label: fact.label, value: fact.value),
            ],
          ),
        ],
      ),
    );
  }
}

class GatePersonHeaderWidget extends StatelessWidget {
  const GatePersonHeaderWidget(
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
      ],
    );
  }
}

class GateVisitListWidget extends StatelessWidget {
  const GateVisitListWidget(
      {super.key,
      required this.visits,
      this.onVisitPressed,
      this.onVisitLongPressed});

  final List<GateVisitEntity> visits;
  final ValueChanged<int>? onVisitPressed;
  final ValueChanged<int>? onVisitLongPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppSpacedColumn(
        children: [
          for (var i = 0; i < visits.length; i++)
            GateVisitRowCardWidget(
              visit: visits[i],
              onTap: onVisitPressed == null ? null : () => onVisitPressed!(i),
              onLongPress: onVisitLongPressed == null
                  ? null
                  : () => onVisitLongPressed!(i),
            ),
        ],
      ),
    );
  }
}

class GateVisitRowCardWidget extends StatelessWidget {
  const GateVisitRowCardWidget(
      {super.key, required this.visit, this.onTap, this.onLongPress});

  final GateVisitEntity visit;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: AppListRowCard(
        letter: visit.letter,
        icon: visit.icon,
        title: visit.title,
        subtitle: visit.subtitle,
        onTap: onTap ?? () {},
        trailing: AppRowTimeTrailing(time: visit.time, isLate: visit.isLate),
      ),
    );
  }
}

class GateShiftLogBody extends StatelessWidget {
  const GateShiftLogBody({
    super.key,
    required this.entriesCount,
    required this.refusalsCount,
    required this.shiftStartTime,
    required this.filters,
    required this.entries,
  });

  final int entriesCount;
  final int refusalsCount;
  final String shiftStartTime;
  final List<String> filters;
  final List<GateVisitEntity> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
          title: LocaleKeys.gateLogTitle.tr(),
          trailingAction: AppRoundIconButton(
            icon: AppIcons.download,
            semanticLabel: LocaleKeys.gateLogDownload.tr(),
            onPressed: () {},
          ),
        ),
        AppSelectableFilterChipRow(labels: filters),
        Gap.h16,
        GateShiftLogSummaryWidget(
          entriesCount: entriesCount,
          refusalsCount: refusalsCount,
          shiftStartTime: shiftStartTime,
        ),
        Gap.h12,
        GateVisitListWidget(visits: entries),
      ],
    );
  }
}

class GateShiftLogSummaryWidget extends StatelessWidget {
  const GateShiftLogSummaryWidget({
    super.key,
    required this.entriesCount,
    required this.refusalsCount,
    required this.shiftStartTime,
  });

  final int entriesCount;
  final int refusalsCount;
  final String shiftStartTime;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: AppSummaryCard(
        title: '$entriesCount',
        line: LocaleKeys.gateLogSummary.tr(
          namedArgs: {
            'entries': '$entriesCount',
            'refusals': '$refusalsCount',
            'time': formatClock(shiftStartTime),
          },
        ),
      ),
    );
  }
}

class GateWaitingActionsWidget extends StatelessWidget {
  const GateWaitingActionsWidget(
      {super.key,
      required this.residentName,
      this.onCallPressed,
      this.onCancelPressed});

  final String residentName;
  final VoidCallback? onCallPressed;
  final VoidCallback? onCancelPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: LocaleKeys.gateWaitingHint.tr(),
      secondary: AppSecondaryButton(
        label: LocaleKeys.gateHomeCancelRequest.tr(),
        icon: AppIcons.x,
        onPressed: onCancelPressed,
      ),
      primary: AppPrimaryButton(
        label:
            LocaleKeys.gateResultCallName.tr(namedArgs: {'name': residentName}),
        icon: AppIcons.phone,
        onPressed: onCallPressed,
      ),
    );
  }
}

class GateWaitingBody extends StatelessWidget {
  const GateWaitingBody({
    super.key,
    required this.request,
    required this.deliveredLine,
    required this.totalSeconds,
    required this.initialSeconds,
    this.onTimeUp,
    this.onApprovedPreview,
    this.onRefusedPreview,
  });

  final GateVisitRequestEntity request;
  final String deliveredLine;
  final int totalSeconds;
  final int initialSeconds;
  final VoidCallback? onTimeUp;
  final VoidCallback? onApprovedPreview;
  final VoidCallback? onRefusedPreview;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onApprovedPreview,
            onLongPress: onRefusedPreview,
            child: GateWaitingCountdownHeroWidget(
              residentName: request.residentName,
              deliveredLine: deliveredLine,
              totalSeconds: totalSeconds,
              initialSeconds: initialSeconds,
              onTimeUp: onTimeUp,
            ),
          ),
          Gap.h12,
          GateWaitingDetailsCardWidget(request: request),
        ],
      ),
    );
  }
}

class GateWaitingCountdownHeroWidget extends StatefulWidget {
  const GateWaitingCountdownHeroWidget({
    super.key,
    required this.residentName,
    required this.deliveredLine,
    required this.totalSeconds,
    required this.initialSeconds,
    this.onTimeUp,
  });

  final String residentName;
  final String deliveredLine;
  final int totalSeconds;
  final int initialSeconds;
  final VoidCallback? onTimeUp;

  @override
  State<GateWaitingCountdownHeroWidget> createState() =>
      _GateWaitingCountdownHeroWidgetState();
}

class _GateWaitingCountdownHeroWidgetState
    extends State<GateWaitingCountdownHeroWidget> {
  late int _secondsLeft = widget.initialSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_secondsLeft <= 1) {
      _timer?.cancel();
      setState(() => _secondsLeft = 0);
      widget.onTimeUp?.call();
      return;
    }
    setState(() => _secondsLeft--);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppWaitingHero(
      remainingSeconds: _secondsLeft,
      totalSeconds: widget.totalSeconds,
      title: LocaleKeys.gateWaitingHeroTitle
          .tr(namedArgs: {'name': widget.residentName}),
      line: widget.deliveredLine,
      steps: [
        AppStepData(label: LocaleKeys.gateWaitingStepSent.tr(), isDone: true),
        AppStepData(
            label: LocaleKeys.gateWaitingStepDelivered.tr(), isDone: true),
        AppStepData(label: LocaleKeys.gateWaitingStepSeen.tr(), isDone: false),
      ],
    );
  }
}

class GateWaitingDetailsCardWidget extends StatelessWidget {
  const GateWaitingDetailsCardWidget({super.key, required this.request});

  final GateVisitRequestEntity request;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: AppInfoList(
        lines: [
          AppInfoLineData(
              icon: AppIcons.user,
              label: LocaleKeys.gateWaitingVisitor.tr(),
              value: request.visitorName),
          AppInfoLineData(
              icon: AppIcons.house,
              label: LocaleKeys.gateWaitingUnit.tr(),
              value: request.unit),
          AppInfoLineData(
              icon: AppIcons.pencil,
              label: LocaleKeys.gateWaitingNote.tr(),
              value: request.note),
        ],
      ),
    );
  }
}

class GateWalkInBody extends StatelessWidget {
  const GateWalkInBody(
      {super.key,
      required this.resident,
      required this.previousVisitors,
      this.visitorNameController,
      this.noteController,
      this.onChangeResidentPressed,
      this.onCallResidentPressed,
      this.isResidentChosen = true});

  final GateResidentEntity resident;
  final List<String> previousVisitors;
  final TextEditingController? visitorNameController;
  final TextEditingController? noteController;
  final VoidCallback? onChangeResidentPressed;
  final VoidCallback? onCallResidentPressed;
  final bool isResidentChosen;

  @override
  Widget build(BuildContext context) {
    return GateWalkInFormWidget(
      resident: resident,
      previousVisitors: previousVisitors,
      visitorNameController: visitorNameController,
      noteController: noteController,
      onChangeResidentPressed: onChangeResidentPressed,
      onCallResidentPressed: onCallResidentPressed,
      isResidentChosen: isResidentChosen,
    );
  }
}

class GateWalkInDetailsCardWidget extends StatelessWidget {
  const GateWalkInDetailsCardWidget({
    super.key,
    required this.resident,
    required this.visitorNameController,
    this.noteController,
    this.onChangeResidentPressed,
    this.onCallResidentPressed,
    this.isResidentChosen = true,
  });

  final GateResidentEntity resident;
  final TextEditingController visitorNameController;
  final TextEditingController? noteController;
  final VoidCallback? onChangeResidentPressed;
  final VoidCallback? onCallResidentPressed;

  /// False until a resident is picked: the card then shows a search button
  /// in place of the resident, the call button and «تغيير الساكن».
  final bool isResidentChosen;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.gateWalkInForWhom.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          if (isResidentChosen) ...[
            GateWalkInResidentPillWidget(
                resident: resident,
                onCallPressed: onCallResidentPressed ?? () {}),
            Gap.h8,
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppTextLink(
                label: LocaleKeys.gateWalkInChangeResident.tr(),
                onPressed: onChangeResidentPressed ?? () {},
              ),
            ),
          ] else
            AppSecondaryButton(
              label: LocaleKeys.gateBackendSearchResident.tr(),
              icon: AppIcons.search,
              isOnCard: true,
              onPressed: onChangeResidentPressed ?? () {},
            ),
          Gap.h16,
          AppTextField(
            label: LocaleKeys.gateWalkInVisitorName.tr(),
            icon: AppIcons.user,
            controller: visitorNameController,
          ),
          Gap.h16,
          AppTextField(
            label: LocaleKeys.gateWalkInNote.tr(),
            icon: AppIcons.pencil,
            hint: LocaleKeys.gateWalkInNoteHint.tr(),
            controller: noteController,
          ),
        ],
      ),
    );
  }
}

class GateWalkInFormWidget extends StatefulWidget {
  const GateWalkInFormWidget(
      {super.key,
      required this.resident,
      required this.previousVisitors,
      this.visitorNameController,
      this.noteController,
      this.onChangeResidentPressed,
      this.onCallResidentPressed,
      this.isResidentChosen = true});

  final GateResidentEntity resident;
  final List<String> previousVisitors;

  /// Given by the screen when it sends the request; else kept here.
  final TextEditingController? visitorNameController;
  final TextEditingController? noteController;
  final VoidCallback? onChangeResidentPressed;
  final VoidCallback? onCallResidentPressed;

  /// Earlier visitors belong to a resident, so they show once one is picked.
  final bool isResidentChosen;

  @override
  State<GateWalkInFormWidget> createState() => _GateWalkInFormWidgetState();
}

class _GateWalkInFormWidgetState extends State<GateWalkInFormWidget> {
  late final TextEditingController _ownController = TextEditingController();

  TextEditingController get _visitorNameController =>
      widget.visitorNameController ?? _ownController;

  void _fillVisitorName(String name) {
    _visitorNameController
      ..text = name
      ..selection = TextSelection.collapsed(offset: name.length);
  }

  @override
  void dispose() {
    _ownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GateWalkInDetailsCardWidget(
              resident: widget.resident,
              visitorNameController: _visitorNameController,
              noteController: widget.noteController,
              onChangeResidentPressed: widget.onChangeResidentPressed,
              onCallResidentPressed: widget.onCallResidentPressed,
              isResidentChosen: widget.isResidentChosen),
          if (widget.isResidentChosen && widget.previousVisitors.isNotEmpty) ...[
            AppSectionHeader(
                title: LocaleKeys.gateWalkInPreviousVisitors
                    .tr(namedArgs: {'name': widget.resident.name})),
            GateWalkInPreviousVisitorsWidget(
                names: widget.previousVisitors,
                onNameSelected: _fillVisitorName),
          ],
        ],
      ),
    );
  }
}

class GateWalkInPreviousVisitorsWidget extends StatelessWidget {
  const GateWalkInPreviousVisitorsWidget(
      {super.key, required this.names, this.onNameSelected});

  final List<String> names;
  final ValueChanged<String>? onNameSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        for (final name in names)
          AppFilterChip(
            label: name,
            icon: AppIcons.history,
            onTap: onNameSelected == null ? null : () => onNameSelected!(name),
          ),
      ],
    );
  }
}

class GateWalkInResidentPillWidget extends StatelessWidget {
  const GateWalkInResidentPillWidget(
      {super.key, required this.resident, this.onCallPressed});

  final GateResidentEntity resident;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: AppSizes.residentPill,
      padding: EdgeInsets.symmetric(horizontal: AppSpace.s12),
      decoration:
          BoxDecoration(color: palette.field, borderRadius: AppRadii.pillAll),
      child: Row(
        children: [
          AppLetterAvatar(letter: resident.letter, isOnCard: false),
          Gap.w12,
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resident.name,
                  style: AppTextStyles.rowTitle.tint(palette.text),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                ),
                Text(
                  resident.line,
                  style: AppTextStyles.secondary.tint(palette.textSecondary),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                ),
              ],
            ),
          ),
          Gap.w12,
          AppSmallPillButton(
              label: LocaleKeys.commonCall.tr(),
              icon: AppIcons.phone,
              onPressed: onCallPressed),
        ],
      ),
    );
  }
}

class GateWalkInSendActionsWidget extends StatelessWidget {
  const GateWalkInSendActionsWidget(
      {super.key,
      required this.residentName,
      this.onSendPressed,
      this.explanation});

  final String residentName;

  /// Replaces «يصل الطلب إلى هاتف …» (before a resident is picked).
  final String? explanation;
  final VoidCallback? onSendPressed;

  @override
  Widget build(BuildContext context) {
    return AppPinnedActions(
      explanation: explanation ??
          LocaleKeys.gateWalkInSendHint.tr(namedArgs: {'name': residentName}),
      primary: AppPrimaryButton(
        label: LocaleKeys.gateWalkInSend.tr(),
        icon: AppIcons.send,
        onPressed: onSendPressed,
      ),
    );
  }
}
