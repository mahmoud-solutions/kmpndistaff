import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/call_contact.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/location/location_choice.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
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
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_data.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_list.dart';
import 'package:kmpndi_staff/core/widgets/app_floating_sheet_frame.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_info_list.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_note_field.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_row_time_trailing.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_toggle_row.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_takeover_hero.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/gate/presentation/backend/gate_backend_texts.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';
import 'package:kmpndi_staff/features/staff_more/presentation/screens/staff_more_screen.dart';

/// Everything the Emergency feature needs, created on first use.
void registerEmergencyFeature() {
  serviceLocator
    ..registerLazySingleton<EmergencyRemoteDataSource>(
      () => EmergencyRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<EmergencyRepository>(
      () =>
          EmergencyRepositoryImpl(serviceLocator<EmergencyRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetEmergencyCases(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => GetCompoundEmergency(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => DeclareEmergency(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => EndEmergency(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => SetSosOnTheWay(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => SetSosArrived(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => RequestSosGateOpen(serviceLocator<EmergencyRepository>()))
    ..registerLazySingleton(
        () => EndSosCase(serviceLocator<EmergencyRepository>()));
}

class EmergencyCaseEntity {
  const EmergencyCaseEntity(
      {required this.icon,
      required this.title,
      required this.line,
      required this.time});

  final IconData icon;
  final String title;
  final String line;
  final String time;
}

class EmergencyContactEntity {
  const EmergencyContactEntity(
      {required this.icon, required this.title, required this.number});

  final IconData icon;
  final String title;
  final String number;
}

/// The steps of a medical SOS case.
enum SosCaseStatus {
  raised,
  onTheWay,
  arrived,
  ended;

  static SosCaseStatus fromCode(String? value) => switch (value) {
        'on_the_way' => onTheWay,
        'arrived' => arrived,
        'ended' || 'closed' => ended,
        _ => raised,
      };
}

/// A row of `emergency_cases`.
class SosCaseEntity extends Equatable {
  const SosCaseEntity({
    required this.id,
    required this.status,
    required this.version,
    this.unitName,
    this.raisedByName,
    this.raisedByPhone,
    this.nearestGateId,
    this.nearestGateName,
    this.outcome,
    this.note,
    this.raisedAt,
    this.gateOpenRequestedAt,
    this.gateOpenedAt,
    this.endedAt,
    this.durationSeconds,
  });

  final String id;
  final SosCaseStatus status;

  /// Sent back with every step (optimistic locking).
  final int version;
  final String? unitName;
  final String? raisedByName;
  final String? raisedByPhone;
  final int? nearestGateId;
  final String? nearestGateName;

  /// handled_on_site, transferred_to_hospital or false_alarm.
  final String? outcome;
  final String? note;
  final DateTime? raisedAt;
  final DateTime? gateOpenRequestedAt;
  final DateTime? gateOpenedAt;
  final DateTime? endedAt;
  final int? durationSeconds;

  @override
  List<Object?> get props => [id, status, version, endedAt];
}

/// `active_emergency_info` with the declaring id, and `emergency_status`.
class CompoundEmergencyEntity extends Equatable {
  const CompoundEmergencyEntity({
    this.emergencyId,
    this.kind,
    this.place,
    this.declaredAt,
    this.declaredByName,
    this.acknowledgedGates = 0,
    this.totalGates = 0,
    this.missingGateNames = const [],
    this.missingOfficerName,
    this.missingOfficerPhone,
  });

  final String? emergencyId;
  final String? kind;
  final String? place;
  final DateTime? declaredAt;
  final String? declaredByName;
  final int acknowledgedGates;
  final int totalGates;
  final List<String> missingGateNames;
  final String? missingOfficerName;
  final String? missingOfficerPhone;

  @override
  List<Object?> get props =>
      [emergencyId, kind, place, declaredAt, acknowledgedGates, totalGates];
}

abstract interface class EmergencyRepository {
  /// emergency_cases: open ones, or the finished log.
  ResultFuture<List<SosCaseEntity>> getCases(
      {required int compoundId, required bool openOnly});

  /// active_emergency_info + emergency_status (gates that confirmed).
  ResultFuture<CompoundEmergencyEntity?> getActiveEmergency(int compoundId);

  /// declare_emergency: returns the emergency id.
  ResultFuture<String> declareEmergency(
      {required int compoundId,
      required String kind,
      required String place,
      required String message,
      required bool pausePasses});

  /// end_emergency: only who declared it.
  ResultVoid endEmergency(String emergencyId);

  /// sos_on_the_way.
  ResultVoid setOnTheWay({required String caseId, required int version});

  /// sos_arrived.
  ResultVoid setArrived({required String caseId, required int version});

  /// sos_request_gate_open for the ambulance.
  ResultVoid requestGateOpen(String caseId);

  /// end_sos with an outcome and a note.
  ResultVoid endSos(
      {required String caseId,
      required String outcome,
      required String note,
      required int version});
}

class DeclareEmergencyParams extends Equatable {
  const DeclareEmergencyParams({
    required this.compoundId,
    required this.kind,
    required this.place,
    required this.message,
    required this.pausePasses,
  });

  final int compoundId;
  final String kind;
  final String place;
  final String message;
  final bool pausePasses;

  @override
  List<Object?> get props => [compoundId, kind, place, message, pausePasses];
}

/// declare_emergency: returns the emergency id.
class DeclareEmergency extends UseCase<String, DeclareEmergencyParams> {
  const DeclareEmergency(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultFuture<String> call(DeclareEmergencyParams params) =>
      _repository.declareEmergency(
          compoundId: params.compoundId,
          kind: params.kind,
          place: params.place,
          message: params.message,
          pausePasses: params.pausePasses);
}

/// end_emergency: only who declared it.
class EndEmergency extends UseCase<void, String> {
  const EndEmergency(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultVoid call(String params) => _repository.endEmergency(params);
}

class EndSosCaseParams extends Equatable {
  const EndSosCaseParams({
    required this.caseId,
    required this.outcome,
    required this.note,
    required this.version,
  });

  final String caseId;
  final String outcome;
  final String note;
  final int version;

  @override
  List<Object?> get props => [caseId, outcome, note, version];
}

/// end_sos with an outcome and a note.
class EndSosCase extends UseCase<void, EndSosCaseParams> {
  const EndSosCase(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultVoid call(EndSosCaseParams params) => _repository.endSos(
      caseId: params.caseId,
      outcome: params.outcome,
      note: params.note,
      version: params.version);
}

/// active_emergency_info + emergency_status (gates that confirmed).
class GetCompoundEmergency extends UseCase<CompoundEmergencyEntity?, int> {
  const GetCompoundEmergency(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultFuture<CompoundEmergencyEntity?> call(int params) =>
      _repository.getActiveEmergency(params);
}

class GetEmergencyCasesParams extends Equatable {
  const GetEmergencyCasesParams({
    required this.compoundId,
    required this.openOnly,
  });

  final int compoundId;
  final bool openOnly;

  @override
  List<Object?> get props => [compoundId, openOnly];
}

/// emergency_cases: open ones, or the finished log.
class GetEmergencyCases
    extends UseCase<List<SosCaseEntity>, GetEmergencyCasesParams> {
  const GetEmergencyCases(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultFuture<List<SosCaseEntity>> call(GetEmergencyCasesParams params) =>
      _repository.getCases(
          compoundId: params.compoundId, openOnly: params.openOnly);
}

/// sos_request_gate_open for the ambulance.
class RequestSosGateOpen extends UseCase<void, String> {
  const RequestSosGateOpen(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultVoid call(String params) => _repository.requestGateOpen(params);
}

class SetSosArrivedParams extends Equatable {
  const SetSosArrivedParams({
    required this.caseId,
    required this.version,
  });

  final String caseId;
  final int version;

  @override
  List<Object?> get props => [caseId, version];
}

/// sos_arrived.
class SetSosArrived extends UseCase<void, SetSosArrivedParams> {
  const SetSosArrived(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultVoid call(SetSosArrivedParams params) =>
      _repository.setArrived(caseId: params.caseId, version: params.version);
}

class SetSosOnTheWayParams extends Equatable {
  const SetSosOnTheWayParams({
    required this.caseId,
    required this.version,
  });

  final String caseId;
  final int version;

  @override
  List<Object?> get props => [caseId, version];
}

/// sos_on_the_way.
class SetSosOnTheWay extends UseCase<void, SetSosOnTheWayParams> {
  const SetSosOnTheWay(this._repository);

  final EmergencyRepository _repository;

  @override
  ResultVoid call(SetSosOnTheWayParams params) =>
      _repository.setOnTheWay(caseId: params.caseId, version: params.version);
}

/// Calls of the Emergency feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class EmergencyRemoteDataSource {
  Future<List<SosCaseEntity>> getCases(
      {required int compoundId, required bool openOnly});

  Future<CompoundEmergencyEntity?> getActiveEmergency(int compoundId);

  Future<String> declareEmergency(
      {required int compoundId,
      required String kind,
      required String place,
      required String message,
      required bool pausePasses});

  Future<void> endEmergency(String emergencyId);

  Future<void> setOnTheWay({required String caseId, required int version});

  Future<void> setArrived({required String caseId, required int version});

  Future<void> requestGateOpen(String caseId);

  Future<void> endSos(
      {required String caseId,
      required String outcome,
      required String note,
      required int version});
}

/// Section W3-06 of the API guide (compound emergency and medical SOS).
class EmergencyRemoteDataSourceImpl implements EmergencyRemoteDataSource {
  EmergencyRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  static SosCaseEntity _caseOf(DataMap json) => SosCaseEntity(
        id: json.readStringOrDefault('id'),
        status: SosCaseStatus.fromCode(json.readStringOrNull('status')),
        version: json.readIntOrNull('version') ?? 0,
        unitName: json.readStringOrNull('unit_name'),
        raisedByName: json.readStringOrNull('raised_by_name'),
        raisedByPhone: json.readStringOrNull('raised_by_phone'),
        nearestGateId: json.readIntOrNull('nearest_gate_id'),
        nearestGateName: json.readStringOrNull('nearest_gate_name'),
        outcome: json.readStringOrNull('outcome'),
        note: json.readStringOrNull('note'),
        raisedAt: json.readLocalDateTimeOrNull('raised_at'),
        gateOpenRequestedAt:
            json.readLocalDateTimeOrNull('gate_open_requested_at'),
        gateOpenedAt: json.readLocalDateTimeOrNull('gate_opened_at'),
        endedAt: json.readLocalDateTimeOrNull('ended_at'),
        durationSeconds: json.readIntOrNull('duration_seconds'),
      );

  @override
  Future<List<SosCaseEntity>> getCases({
    required int compoundId,
    required bool openOnly,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('emergency_cases', {
      'p_compound_id': compoundId,
      'p_open': openOnly,
    });
    return rows.map(_caseOf).toList(growable: false);
  }

  @override
  Future<CompoundEmergencyEntity?> getActiveEmergency(int compoundId) async {
    final info = await _rpc.callRpcFunctionReturningObject(
      'active_emergency_info',
      {'p_compound_id': compoundId},
    );
    // {emergency_id, kind, place, declared_at, declared_by_name} or null.
    final emergencyId = info?.readStringOrNull('emergency_id');
    if (info == null || emergencyId == null) return null;
    final status = await _rpc.callRpcFunctionReturningObject(
      'emergency_status',
      {'p_emergency_id': emergencyId},
    );
    final missingGates = status?.readListOfMaps('missing') ?? const <DataMap>[];
    final firstOfficer = missingGates
        .map((gate) => gate.readMapOrNull('officer'))
        .where((officer) => officer != null)
        .firstOrNull;
    final missing = [
      for (final gate in missingGates)
        if (gate.readStringOrNull('gate_name_a') ??
                gate.readStringOrNull('gate_name')
            case final name?)
          name,
    ];
    return CompoundEmergencyEntity(
      emergencyId: emergencyId,
      kind: info.readStringOrNull('kind'),
      place: info.readStringOrNull('place'),
      declaredAt: info.readLocalDateTimeOrNull('declared_at'),
      declaredByName: info.readStringOrNull('declared_by_name'),
      acknowledgedGates: status?.readIntOrNull('acknowledged') ?? 0,
      totalGates: status?.readIntOrNull('total') ?? 0,
      missingGateNames: missing,
      missingOfficerName: firstOfficer?.readStringOrNull('name'),
      missingOfficerPhone: firstOfficer?.readStringOrNull('phone'),
    );
  }

  @override
  Future<String> declareEmergency({
    required int compoundId,
    required String kind,
    required String place,
    required String message,
    required bool pausePasses,
  }) async {
    final id = const Uuid().v7();
    final row = await _rpc.callRpcFunctionReturningObject('declare_emergency', {
      'p_id': id,
      'p_compound_id': compoundId,
      'p_kind': kind,
      'p_place': place.trim(),
      'p_message': message.trim(),
      'p_pause_passes': pausePasses,
    });
    return row?.readStringOrNull('id') ?? id;
  }

  @override
  Future<void> endEmergency(String emergencyId) =>
      _rpc.callRpcFunction('end_emergency', {'p_emergency_id': emergencyId});

  @override
  Future<void> setOnTheWay({required String caseId, required int version}) =>
      _rpc.callRpcFunction('sos_on_the_way', {
        'p_id': caseId,
        'p_expected_version': version,
      });

  @override
  Future<void> setArrived({required String caseId, required int version}) =>
      _rpc.callRpcFunction('sos_arrived', {
        'p_id': caseId,
        'p_expected_version': version,
      });

  @override
  Future<void> requestGateOpen(String caseId) =>
      _rpc.callRpcFunction('sos_request_gate_open', {'p_id': caseId});

  @override
  Future<void> endSos({
    required String caseId,
    required String outcome,
    required String note,
    required int version,
  }) =>
      _rpc.callRpcFunction('end_sos', {
        'p_id': caseId,
        'p_outcome': outcome,
        'p_note': note.trim(),
        'p_expected_version': version,
      });
}

class EmergencyRepositoryImpl implements EmergencyRepository {
  EmergencyRepositoryImpl(this._remote);

  final EmergencyRemoteDataSource _remote;

  @override
  ResultFuture<List<SosCaseEntity>> getCases(
          {required int compoundId, required bool openOnly}) =>
      runAndCatchFailure(
          () => _remote.getCases(compoundId: compoundId, openOnly: openOnly));

  @override
  ResultFuture<CompoundEmergencyEntity?> getActiveEmergency(int compoundId) =>
      runAndCatchFailure(() => _remote.getActiveEmergency(compoundId));

  @override
  ResultFuture<String> declareEmergency(
          {required int compoundId,
          required String kind,
          required String place,
          required String message,
          required bool pausePasses}) =>
      runAndCatchFailure(() => _remote.declareEmergency(
          compoundId: compoundId,
          kind: kind,
          place: place,
          message: message,
          pausePasses: pausePasses));

  @override
  ResultVoid endEmergency(String emergencyId) =>
      runAndCatchFailure(() => _remote.endEmergency(emergencyId));

  @override
  ResultVoid setOnTheWay({required String caseId, required int version}) =>
      runAndCatchFailure(
          () => _remote.setOnTheWay(caseId: caseId, version: version));

  @override
  ResultVoid setArrived({required String caseId, required int version}) =>
      runAndCatchFailure(
          () => _remote.setArrived(caseId: caseId, version: version));

  @override
  ResultVoid requestGateOpen(String caseId) =>
      runAndCatchFailure(() => _remote.requestGateOpen(caseId));

  @override
  ResultVoid endSos(
          {required String caseId,
          required String outcome,
          required String note,
          required int version}) =>
      runAndCatchFailure(() => _remote.endSos(
          caseId: caseId, outcome: outcome, note: note, version: version));
}

/// Texts for emergency values from the server.
abstract final class EmergencyBackendTexts {
  static const List<String> kindCodes = [
    'fire',
    'gas',
    'security_threat',
    'other',
  ];

  static String kindTitle(String? kind) => switch (kind) {
        'fire' => LocaleKeys.emergencyDeclareFire.tr(),
        'gas' => LocaleKeys.emergencyDeclareGas.tr(),
        'security_threat' => LocaleKeys.emergencyDeclareThreat.tr(),
        _ => LocaleKeys.emergencyDeclareOther.tr(),
      };

  static IconData kindIcon(String? kind) => switch (kind) {
        'fire' => AppIcons.flame,
        'gas' => AppIcons.wind,
        'security_threat' => AppIcons.shieldAlert,
        _ => AppIcons.siren,
      };

  static String outcome(String? code) => switch (code) {
        'handled_on_site' => LocaleKeys.emergencyBackendOutcomeHandled.tr(),
        'transferred_to_hospital' =>
          LocaleKeys.emergencyBackendOutcomeHospital.tr(),
        'false_alarm' => LocaleKeys.emergencyBackendOutcomeFalseAlarm.tr(),
        _ => '',
      };

  static String sosTitle(SosCaseEntity sos) =>
      LocaleKeys.emergencySosTitle.tr(namedArgs: {'unit': sos.unitName ?? ''});

  static String raisedBy(SosCaseEntity sos) {
    final name = sos.raisedByName ?? '';
    final phone = sos.raisedByPhone;
    if (phone == null) return name;
    return LocaleKeys.emergencyBackendRaisedBy
        .tr(namedArgs: {'name': name, 'phone': formatPhone(phone)});
  }

  static EmergencyCaseEntity openCaseRow(SosCaseEntity sos) =>
      EmergencyCaseEntity(
        icon: AppIcons.heartPulse,
        title: sosTitle(sos),
        line: raisedBy(sos),
        time: sos.raisedAt == null ? '' : formatClock(clockOf(sos.raisedAt!)),
      );

  static EmergencyCaseEntity finishedCaseRow(SosCaseEntity sos) {
    final minutes = ((sos.durationSeconds ?? 0) / 60).round();
    final at = sos.endedAt ?? sos.raisedAt;
    return EmergencyCaseEntity(
      icon:
          sos.outcome == 'false_alarm' ? AppIcons.circleX : AppIcons.heartPulse,
      title: sosTitle(sos),
      line: [
        outcome(sos.outcome),
        LocaleKeys.emergencyBackendDuration
            .tr(namedArgs: {'minutes': ltrIsolate('$minutes')}),
      ].where((part) => part.isNotEmpty).join('، '),
      time: at == null ? '' : formatClock(clockOf(at)),
    );
  }
}

typedef EmergencyBoard = (
  List<SosCaseEntity>,
  CompoundEmergencyEntity?,
  int,
);

ResultFuture<EmergencyBoard> loadEmergencyBoard() =>
    StaffCompound.run((compoundId) async {
      final casesFuture = serviceLocator<GetEmergencyCases>()(
        GetEmergencyCasesParams(compoundId: compoundId, openOnly: true),
      );
      final endedFuture = serviceLocator<GetEmergencyCases>()(
        GetEmergencyCasesParams(compoundId: compoundId, openOnly: false),
      );
      final emergencyFuture =
          serviceLocator<GetCompoundEmergency>()(compoundId);
      final cases = await casesFuture;
      final ended = await endedFuture;
      final emergency = await emergencyFuture;
      final failure = cases.getLeft().toNullable() ??
          ended.getLeft().toNullable() ??
          emergency.getLeft().toNullable();
      if (failure != null) return Left(failure);
      final now = DateTime.now();
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final today = DateTime(now.year, now.month, now.day);
      final yesterdayCount = ended
          .getOrElse((_) => const [])
          .where((sos) =>
              sos.raisedAt != null &&
              !sos.raisedAt!.isBefore(yesterday) &&
              sos.raisedAt!.isBefore(today))
          .length;
      return Right((
        cases.getOrElse((_) => const []),
        emergency.getOrElse((_) => null),
        yesterdayCount,
      ));
    });

abstract final class EmergencyRoutes {
  static const String home = '/emergency/home';
  static const String cases = '/emergency/cases';
  static const String sosSegment = 'sos';
  static const String declareSegment = 'declare';
  static const String activeSegment = 'active';
  static const String sos = '$home/$sosSegment';
  static const String declare = '$home/$declareSegment';
  static const String active = '$home/$activeSegment';
  static const String casesSos = '$cases/$sosSegment';
  static const String casesActive = '$cases/$activeSegment';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'more':
        return const StaffMoreScreen(role: StaffRole.emergency);
      case 'home':
        return AppEnv.hasBackend
            ? const StaffEmergencyHomeScreen()
            : const EmergencyHomeScreen();
      case 'cases':
        return AppEnv.hasBackend
            ? const StaffEmergencyCasesScreen()
            : const EmergencyCasesScreen();
      case 'log':
        return AppEnv.hasBackend
            ? const StaffEmergencyLogScreen()
            : const EmergencyLogScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    if (segment != 'home' && segment != 'cases') return const [];
    return [
      GoRoute(
        path: sosSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final sos = state.extra;
          return sos is SosCaseEntity
              ? StaffEmergencySosScreen(sos: sos)
              : const EmergencySosScreen();
        },
      ),
      GoRoute(
        path: activeSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? const StaffEmergencyActiveScreen()
            : const EmergencyActiveScreen(),
      ),
      if (segment == 'home')
        GoRoute(
          path: declareSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffEmergencyDeclareScreen()
              : const EmergencyDeclareScreen(),
        ),
    ];
  }
}

class EmergencyActiveScreen extends StatelessWidget {
  const EmergencyActiveScreen({super.key});

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
          icon: AppIcons.doorOpen,
          label: LocaleKeys.emergencyActiveGates.tr(),
          value: LocaleKeys.emergencyActiveGatesReceived.tr(
              namedArgs: {'done': ltrIsolate('2'), 'total': ltrIsolate('3')}),
        ),
        AppInfoLineData(
          icon: AppIcons.ban,
          label: LocaleKeys.emergencyActivePasses.tr(),
          value: LocaleKeys.emergencyActivePassesStopped.tr(),
        ),
        AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.emergencyActiveStarted.tr(),
            value: formatClock('16:42')),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      body: EmergencyActiveBody(
        timeLabel: LocaleKeys.emergencyActiveStartedAgo
            .tr(namedArgs: {'count': ltrIsolate('6')}),
        title: LocaleKeys.emergencySampleFireTitle.tr(),
        facts: _facts,
        pendingGateName: LocaleKeys.emergencySampleServiceGate.tr(),
        pendingOfficerName: LocaleKeys.emergencySampleEmadName.tr(),
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.emergencyActiveHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.emergencyActiveEnd.tr(),
          icon: AppIcons.shieldCheck,
          onPressed: () => context.go(EmergencyRoutes.home),
        ),
      ),
    );
  }
}

class EmergencyCasesScreen extends StatelessWidget {
  const EmergencyCasesScreen({super.key});

  List<EmergencyCaseEntity> get _cases => [
        EmergencyCaseEntity(
          icon: AppIcons.heartPulse,
          title: LocaleKeys.emergencySosTitle
              .tr(namedArgs: {'unit': LocaleKeys.emergencySampleVilla27.tr()}),
          line: LocaleKeys.emergencyCasesOnSiteLine
              .tr(namedArgs: {'name': LocaleKeys.emergencySampleOmarName.tr()}),
          time: formatClock('16:41'),
        ),
        EmergencyCaseEntity(
          icon: AppIcons.flame,
          title: LocaleKeys.emergencySampleFireTitle.tr(),
          line: LocaleKeys.emergencyCasesDeclaredLine.tr(
              namedArgs: {'done': ltrIsolate('2'), 'total': ltrIsolate('3')}),
          time: formatClock('16:42'),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: EmergencyCasesBody(
        cases: _cases,
        onCasePressed: (index) => context.push(index == 0
            ? EmergencyRoutes.casesSos
            : EmergencyRoutes.casesActive),
      ),
    );
  }
}

class EmergencyDeclareScreen extends StatelessWidget {
  const EmergencyDeclareScreen({super.key});

  List<AppChoiceData> get _types => [
        AppChoiceData(
          icon: AppIcons.flame,
          title: LocaleKeys.emergencyDeclareFire.tr(),
          line: LocaleKeys.emergencyDeclareFireLine.tr(),
        ),
        AppChoiceData(
            icon: AppIcons.wind,
            title: LocaleKeys.emergencyDeclareGas.tr(),
            line: LocaleKeys.emergencyDeclareGasLine.tr()),
        AppChoiceData(
          icon: AppIcons.shieldAlert,
          title: LocaleKeys.emergencyDeclareThreat.tr(),
          line: LocaleKeys.emergencyDeclareThreatLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleEllipsis,
          title: LocaleKeys.emergencyDeclareOther.tr(),
          line: LocaleKeys.emergencyDeclareOtherLine.tr(),
        ),
      ];

  Future<void> _confirm(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.siren,
      title: LocaleKeys.emergencyDeclareConfirmTitle.tr(),
      message: LocaleKeys.emergencyDeclareConfirmLine.tr(),
      confirmLabel: LocaleKeys.emergencyDeclareConfirm.tr(),
      confirmIcon: AppIcons.siren,
    );
    if (isConfirmed && context.mounted) {
      context.pushReplacement(EmergencyRoutes.active);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.emergencyDeclareTitle.tr()),
      body: EmergencyDeclareBody(
        types: _types,
        initialPlace: LocaleKeys.emergencySampleBuilding5.tr(),
        initialMessage: LocaleKeys.emergencyDeclareMessageDefault.tr(),
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.emergencyDeclareHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.emergencyDeclareButton.tr(),
          icon: AppIcons.siren,
          onPressed: () => _confirm(context),
        ),
      ),
    );
  }
}

class EmergencyHomeScreen extends StatelessWidget {
  const EmergencyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: EmergencyHomeBody(
        staffName: LocaleKeys.rolesEmergencyStaff.tr(),
        roleName: LocaleKeys.rolesEmergencyTitle.tr(),
        postName: LocaleKeys.rolesEmergencyPost.tr(),
        openCasesCount: 1,
        yesterdayCasesCount: 1,
        caseTitle: LocaleKeys.emergencySampleMedicalTitle.tr(),
        caseLine: LocaleKeys.emergencySampleSosLine.tr(),
        caseSince: LocaleKeys.emergencySampleAMinuteAgo.tr(),
        onOpenCasesPressed: () => context.go(EmergencyRoutes.cases),
        onCasePressed: () => context.push(EmergencyRoutes.sos),
        onDeclarePressed: () => context.push(EmergencyRoutes.declare),
      ),
    );
  }
}

class EmergencyLogScreen extends StatelessWidget {
  const EmergencyLogScreen({super.key});

  List<EmergencyCaseEntity> get _cases => [
        EmergencyCaseEntity(
          icon: AppIcons.heartPulse,
          title: LocaleKeys.emergencySampleLog1Title.tr(),
          line: LocaleKeys.emergencySampleLog1Line.tr(),
          time: LocaleKeys.emergencySampleYesterday.tr(),
        ),
        EmergencyCaseEntity(
          icon: AppIcons.circleX,
          title: LocaleKeys.emergencySampleLog2Title.tr(),
          line: LocaleKeys.emergencySampleLog2Line.tr(),
          time: LocaleKeys.emergencySampleSunday.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(hasTabBar: true, body: EmergencyLogBody(cases: _cases));
  }
}

class EmergencySosScreen extends StatelessWidget {
  const EmergencySosScreen({super.key});

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
          icon: AppIcons.doorOpen,
          label: LocaleKeys.emergencySosNearestGate.tr(),
          value: LocaleKeys.emergencySampleMainGate.tr(),
        ),
        AppInfoLineData(
          icon: AppIcons.footprints,
          label: LocaleKeys.emergencySosDistance.tr(),
          value: LocaleKeys.emergencySosDistanceValue.tr(namedArgs: {
            'meters': ltrIsolate('180'),
            'minutes': ltrIsolate('3')
          }),
        ),
      ];

  List<EmergencyContactEntity> get _contacts => [
        EmergencyContactEntity(
          icon: AppIcons.phone,
          title: LocaleKeys.emergencySosResidentPhone.tr(),
          number: formatPhone('01012345627'),
        ),
        EmergencyContactEntity(
            icon: AppIcons.ambulance,
            title: LocaleKeys.emergencySosAmbulance.tr(),
            number: ltrIsolate('123')),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      body: EmergencySosBody(
        timeLabel: LocaleKeys.emergencySampleAMinuteAgo.tr(),
        title: LocaleKeys.emergencySosTitle
            .tr(namedArgs: {'unit': LocaleKeys.emergencySampleVilla27.tr()}),
        line: LocaleKeys.emergencySampleSosLine.tr(),
        facts: _facts,
        contacts: _contacts,
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.emergencySosOpenGate.tr(),
          icon: AppIcons.doorOpen,
          onPressed: () {},
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.emergencySosOnMyWay.tr(),
          icon: AppIcons.navigation,
          onPressed: () => context.go(EmergencyRoutes.home),
        ),
      ),
    );
  }
}

/// The running compound emergency with a backend: which gates confirmed
/// (`emergency_status`), and «إنهاء حالة الطوارئ» (`end_emergency`).
class StaffEmergencyActiveScreen extends StatelessWidget {
  const StaffEmergencyActiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<CompoundEmergencyEntity?>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetCompoundEmergency>()(compoundId)),
      surface: AppSurface.dark,
      refreshEvery: const Duration(seconds: 10),
      builder: (context, emergency, reload) {
        if (emergency == null) {
          return AppScaffold(
            surface: AppSurface.dark,
            body: AppStatusBody.message(
              icon: AppIcons.shieldCheck,
              title: LocaleKeys.emergencyBackendNoOpenCases.tr(),
              line: LocaleKeys.emergencyBackendNoOpenCasesLine.tr(),
            ),
          );
        }
        final declaredAt = emergency.declaredAt;
        final minutes = declaredAt == null
            ? 0
            : DateTime.now().difference(declaredAt).inMinutes;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            surface: AppSurface.dark,
            body: EmergencyActiveBody(
              timeLabel: LocaleKeys.emergencyActiveStartedAgo
                  .tr(namedArgs: {'count': ltrIsolate('$minutes')}),
              title: [
                EmergencyBackendTexts.kindTitle(emergency.kind),
                if (emergency.place case final place?) place,
              ].join('، '),
              facts: [
                AppInfoLineData(
                  icon: AppIcons.doorOpen,
                  label: LocaleKeys.emergencyActiveGates.tr(),
                  value: LocaleKeys.emergencyActiveGatesReceived.tr(namedArgs: {
                    'done': ltrIsolate('${emergency.acknowledgedGates}'),
                    'total': ltrIsolate('${emergency.totalGates}'),
                  }),
                ),
                if (declaredAt != null)
                  AppInfoLineData(
                    icon: AppIcons.clock,
                    label: LocaleKeys.emergencyActiveStarted.tr(),
                    value: formatClock(clockOf(declaredAt)),
                  ),
              ],
              pendingGateName: emergency.missingGateNames.isEmpty
                  ? ''
                  : emergency.missingGateNames.join('، '),
              pendingOfficerName: emergency.missingOfficerName ?? '',
              onPendingCallPressed: () =>
                  callContact(context, emergency.missingOfficerPhone),
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.emergencyActiveHint.tr(),
              primary: AppPrimaryButton(
                label: LocaleKeys.emergencyActiveEnd.tr(),
                icon: AppIcons.shieldCheck,
                isLoading: isBusy,
                onPressed: () {
                  final emergencyId = emergency.emergencyId;
                  if (emergencyId == null) return;
                  send(
                    () => serviceLocator<EndEmergency>()(emergencyId),
                    onSuccess: (_) {
                      context.showAppMessage(
                          LocaleKeys.emergencyBackendEmergencyEnded.tr());
                      context.go(EmergencyRoutes.home);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// «الحالات» with a backend: the open SOS cases and the compound
/// emergency (`emergency_cases(open)`, `active_emergency_info`).
class StaffEmergencyCasesScreen extends StatelessWidget {
  const StaffEmergencyCasesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<EmergencyBoard>(
      load: loadEmergencyBoard,
      hasTabBar: true,
      refreshEvery: const Duration(seconds: 10),
      builder: (context, board, reload) {
        final (cases, emergency, _) = board;
        final declaredAt = emergency?.declaredAt;
        final rows = [
          for (final sos in cases) EmergencyBackendTexts.openCaseRow(sos),
          if (emergency != null)
            EmergencyCaseEntity(
              icon: EmergencyBackendTexts.kindIcon(emergency.kind),
              title: EmergencyBackendTexts.kindTitle(emergency.kind),
              line: LocaleKeys.emergencyCasesDeclaredLine.tr(namedArgs: {
                'done': ltrIsolate('${emergency.acknowledgedGates}'),
                'total': ltrIsolate('${emergency.totalGates}'),
              }),
              time: declaredAt == null ? '' : formatClock(clockOf(declaredAt)),
            ),
        ];
        return AppScaffold(
          hasTabBar: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmergencyCasesBody(
                cases: rows,
                onCasePressed: (index) => index < cases.length
                    ? context.push(EmergencyRoutes.casesSos,
                        extra: cases[index])
                    : context.push(EmergencyRoutes.casesActive),
              ),
              if (rows.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.heartPulse,
                  title: LocaleKeys.emergencyBackendNoOpenCases.tr(),
                  line: LocaleKeys.emergencyBackendNoOpenCasesLine.tr(),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// «إعلان حالة طوارئ» with a backend: after the confirmation sheet,
/// `declare_emergency` locks every gate.
class StaffEmergencyDeclareScreen extends StatefulWidget {
  const StaffEmergencyDeclareScreen({super.key});

  @override
  State<StaffEmergencyDeclareScreen> createState() =>
      _StaffEmergencyDeclareScreenState();
}

class _StaffEmergencyDeclareScreenState
    extends State<StaffEmergencyDeclareScreen> {
  final TextEditingController _placeController = TextEditingController();
  late final TextEditingController _messageController = TextEditingController(
      text: LocaleKeys.emergencyDeclareMessageDefault.tr());
  int _kindIndex = 0;
  bool _pausePasses = true;

  @override
  void dispose() {
    _placeController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  List<AppChoiceData> get _types => [
        AppChoiceData(
          icon: AppIcons.flame,
          title: LocaleKeys.emergencyDeclareFire.tr(),
          line: LocaleKeys.emergencyDeclareFireLine.tr(),
        ),
        AppChoiceData(
            icon: AppIcons.wind,
            title: LocaleKeys.emergencyDeclareGas.tr(),
            line: LocaleKeys.emergencyDeclareGasLine.tr()),
        AppChoiceData(
          icon: AppIcons.shieldAlert,
          title: LocaleKeys.emergencyDeclareThreat.tr(),
          line: LocaleKeys.emergencyDeclareThreatLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.circleEllipsis,
          title: LocaleKeys.emergencyDeclareOther.tr(),
          line: LocaleKeys.emergencyDeclareOtherLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.emergencyDeclareTitle.tr()),
        body: EmergencyDeclareBody(
          types: _types,
          initialPlace: '',
          initialMessage: _messageController.text,
          onTypeChanged: (index) => _kindIndex = index,
          placeController: _placeController,
          onPlacePressed: () =>
              chooseLocationInto(context, _placeController),
          messageController: _messageController,
          onStopPassesChanged: (value) => _pausePasses = value,
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.emergencyDeclareHint.tr(),
          primary: AppPrimaryButton(
            label: LocaleKeys.emergencyDeclareButton.tr(),
            icon: AppIcons.siren,
            isLoading: isBusy,
            onPressed: () async {
              final place = _placeController.text.trim();
              final message = _messageController.text.trim();
              if (place.isEmpty || message.isEmpty) {
                context.showAppMessage(
                    LocaleKeys.emergencyBackendTypePlaceAndMessage.tr());
                return;
              }
              final isConfirmed = await showAppConfirmSheet(
                context,
                icon: AppIcons.siren,
                title: LocaleKeys.emergencyDeclareConfirmTitle.tr(),
                message: LocaleKeys.emergencyDeclareConfirmLine.tr(),
                confirmLabel: LocaleKeys.emergencyDeclareConfirm.tr(),
                confirmIcon: AppIcons.siren,
              );
              if (!isConfirmed || !context.mounted) return;
              await send(
                () => StaffCompound.run(
                  (compoundId) => serviceLocator<DeclareEmergency>()(
                    DeclareEmergencyParams(
                      compoundId: compoundId,
                      kind: EmergencyBackendTexts.kindCodes[_kindIndex],
                      place: place,
                      message: message,
                      pausePasses: _pausePasses,
                    ),
                  ),
                ),
                onSuccess: (String _) {
                  context
                      .showAppMessage(LocaleKeys.emergencyBackendDeclared.tr());
                  context.pushReplacement(EmergencyRoutes.active);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The emergency officer's home with a backend: the open SOS cases (the
/// first one as the «يحتاج قرارك» card) and the declare button.
class StaffEmergencyHomeScreen extends StatelessWidget {
  const StaffEmergencyHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<EmergencyBoard>(
      load: loadEmergencyBoard,
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(seconds: 10),
      builder: (context, board, reload) {
        final (cases, emergency, yesterdayCount) = board;
        final firstCase = cases.isEmpty ? null : cases.first;
        return AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: EmergencyHomeBody(
            staffName: StaffCompound.nameOr(
              LocaleKeys.rolesEmergencyTitle.tr(),
              languageCode: context.locale.languageCode,
            ),
            roleName: LocaleKeys.rolesEmergencyTitle.tr(),
            postName: LocaleKeys.rolesEmergencyPost.tr(),
            openCasesCount: cases.length + (emergency == null ? 0 : 1),
            yesterdayCasesCount: yesterdayCount,
            hasOpenCase: firstCase != null,
            caseTitle: firstCase == null
                ? ''
                : EmergencyBackendTexts.sosTitle(firstCase),
            caseLine: firstCase == null
                ? ''
                : EmergencyBackendTexts.raisedBy(firstCase),
            caseSince: GateBackendTexts.timeAgo(firstCase?.raisedAt),
            onOpenCasesPressed: () => context.go(EmergencyRoutes.cases),
            onCasePressed: firstCase == null
                ? null
                : () => context.push(EmergencyRoutes.sos, extra: firstCase),
            onDeclarePressed: () => context.push(emergency == null
                ? EmergencyRoutes.declare
                : EmergencyRoutes.active),
          ),
        );
      },
    );
  }
}

/// «السجل» with a backend: finished cases with outcome and duration.
class StaffEmergencyLogScreen extends StatelessWidget {
  const StaffEmergencyLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<SosCaseEntity>>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetEmergencyCases>()(
          GetEmergencyCasesParams(compoundId: compoundId, openOnly: false),
        ),
      ),
      hasTabBar: true,
      builder: (context, cases, reload) => AppScaffold(
        hasTabBar: true,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EmergencyLogBody(cases: [
              for (final sos in cases)
                EmergencyBackendTexts.finishedCaseRow(sos)
            ]),
            if (cases.isEmpty)
              AppStatusBody.message(
                icon: AppIcons.history,
                title: LocaleKeys.emergencyBackendEmptyLog.tr(),
                line: LocaleKeys.emergencyBackendEmptyLogLine.tr(),
              ),
          ],
        ),
      ),
    );
  }
}

/// A medical SOS with a backend. The main button follows the case:
/// «أنا في الطريق» (`sos_on_the_way`), «وصلت» (`sos_arrived`), then
/// «إنهاء الحالة» (`end_sos` with the outcome). The other button asks the
/// gate to open for the ambulance (`sos_request_gate_open`).
class StaffEmergencySosScreen extends StatelessWidget {
  const StaffEmergencySosScreen({super.key, required this.sos});

  final SosCaseEntity sos;

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) {
        void done(String message) {
          context.showAppMessage(message);
          context.go(EmergencyRoutes.home);
        }

        return AppScaffold(
          surface: AppSurface.dark,
          body: EmergencySosBody(
            timeLabel: GateBackendTexts.timeAgo(sos.raisedAt),
            title: EmergencyBackendTexts.sosTitle(sos),
            line: EmergencyBackendTexts.raisedBy(sos),
            facts: [
              if (sos.nearestGateName case final gate?)
                AppInfoLineData(
                  icon: AppIcons.doorOpen,
                  label: LocaleKeys.emergencySosNearestGate.tr(),
                  value: gate,
                ),
            ],
            contacts: [
              if (sos.raisedByPhone case final phone?)
                EmergencyContactEntity(
                  icon: AppIcons.phone,
                  title: LocaleKeys.emergencySosResidentPhone.tr(),
                  number: formatPhone(phone),
                ),
              EmergencyContactEntity(
                icon: AppIcons.ambulance,
                title: LocaleKeys.emergencySosAmbulance.tr(),
                number: ltrIsolate('123'),
              ),
            ],
            onContactPressed: (contact) =>
                callContact(context, contact.number),
          ),
          pinned: AppPinnedActions(
            secondary: AppSecondaryButton(
              label: LocaleKeys.emergencySosOpenGate.tr(),
              icon: AppIcons.doorOpen,
              onPressed: () => send(
                () => serviceLocator<RequestSosGateOpen>()(sos.id),
                onSuccess: (_) => context.showAppMessage(
                    LocaleKeys.emergencyBackendGateOpenRequested.tr()),
              ),
            ),
            primary: switch (sos.status) {
              SosCaseStatus.raised => AppPrimaryButton(
                  label: LocaleKeys.emergencySosOnMyWay.tr(),
                  icon: AppIcons.navigation,
                  isLoading: isBusy,
                  onPressed: () => send(
                    () => serviceLocator<SetSosOnTheWay>()(
                      SetSosOnTheWayParams(
                          caseId: sos.id, version: sos.version),
                    ),
                    onSuccess: (_) =>
                        done(LocaleKeys.emergencyBackendOnTheWayDone.tr()),
                  ),
                ),
              SosCaseStatus.onTheWay => AppPrimaryButton(
                  label: LocaleKeys.emergencyBackendArrived.tr(),
                  icon: AppIcons.mapPin,
                  isLoading: isBusy,
                  onPressed: () => send(
                    () => serviceLocator<SetSosArrived>()(
                      SetSosArrivedParams(caseId: sos.id, version: sos.version),
                    ),
                    onSuccess: (_) =>
                        done(LocaleKeys.emergencyBackendArrivedDone.tr()),
                  ),
                ),
              SosCaseStatus.arrived || SosCaseStatus.ended => AppPrimaryButton(
                  label: LocaleKeys.emergencyBackendEndCase.tr(),
                  icon: AppIcons.check,
                  isLoading: isBusy,
                  onPressed: sos.status == SosCaseStatus.ended
                      ? null
                      : () => showAppFloatingSheet<void>(
                            context,
                            builder: (sheetContext) =>
                                EmergencyEndSosSheetWidget(
                              onConfirmed: (outcome, note) {
                                Navigator.pop(sheetContext);
                                send(
                                  () => serviceLocator<EndSosCase>()(
                                    EndSosCaseParams(
                                      caseId: sos.id,
                                      outcome: outcome,
                                      note: note,
                                      version: sos.version,
                                    ),
                                  ),
                                  onSuccess: (_) => done(LocaleKeys
                                      .emergencyBackendCaseClosed
                                      .tr()),
                                );
                              },
                            ),
                          ),
                ),
            },
          ),
        );
      },
    );
  }
}

class EmergencyActiveBody extends StatelessWidget {
  const EmergencyActiveBody({
    super.key,
    required this.timeLabel,
    required this.title,
    required this.facts,
    required this.pendingGateName,
    required this.pendingOfficerName,
    this.onPendingCallPressed,
  });

  final String timeLabel;
  final String title;
  final List<AppInfoLineData> facts;
  final String pendingGateName;
  final String pendingOfficerName;
  final VoidCallback? onPendingCallPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
          AppSpace.s16, AppSizes.backRowTop, AppSpace.s16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmergencyTakeoverHeaderWidget(
            timeLabel: timeLabel,
            icon: AppIcons.flame,
            title: title,
            line: LocaleKeys.emergencyActiveLockdown.tr(),
          ),
          Gap.h24,
          AppCard(child: AppInfoList(lines: facts)),
          if (pendingGateName.isNotEmpty) ...[
            Gap.h12,
            EmergencyCallRowWidget(
              icon: AppIcons.doorClosed,
              title: LocaleKeys.emergencyActiveNotReceived
                  .tr(namedArgs: {'gate': pendingGateName}),
              line: pendingOfficerName,
              onCallPressed: onPendingCallPressed,
            ),
          ],
        ],
      ),
    );
  }
}

/// Closing an SOS case: the outcome and a short note (`end_sos`).
class EmergencyEndSosSheetWidget extends StatefulWidget {
  const EmergencyEndSosSheetWidget({super.key, required this.onConfirmed});

  /// The outcome code and the note.
  final void Function(String outcome, String note) onConfirmed;

  @override
  State<EmergencyEndSosSheetWidget> createState() =>
      _EmergencyEndSosSheetWidgetState();
}

class _EmergencyEndSosSheetWidgetState
    extends State<EmergencyEndSosSheetWidget> {
  static const List<String> _outcomes = [
    'handled_on_site',
    'transferred_to_hospital',
    'false_alarm',
  ];

  final TextEditingController _noteController = TextEditingController();
  int _outcomeIndex = 0;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppFloatingSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.emergencyBackendOutcomeTitle.tr(),
              style: AppTextStyles.title.tint(context.palette.text)),
          Gap.h16,
          AppChoiceList(
            choices: [
              AppChoiceData(
                icon: AppIcons.heartPulse,
                title: LocaleKeys.emergencyBackendOutcomeHandled.tr(),
                line: LocaleKeys.emergencyBackendOutcomeHandledLine.tr(),
              ),
              AppChoiceData(
                icon: AppIcons.ambulance,
                title: LocaleKeys.emergencyBackendOutcomeHospital.tr(),
                line: LocaleKeys.emergencyBackendOutcomeHospitalLine.tr(),
              ),
              AppChoiceData(
                icon: AppIcons.circleX,
                title: LocaleKeys.emergencyBackendOutcomeFalseAlarm.tr(),
                line: LocaleKeys.emergencyBackendOutcomeFalseAlarmLine.tr(),
              ),
            ],
            onChanged: (index) => _outcomeIndex = index,
          ),
          Gap.h12,
          AppNoteField(
            label: LocaleKeys.emergencyBackendClosingNote.tr(),
            hint: LocaleKeys.emergencyBackendClosingNoteHint.tr(),
            controller: _noteController,
          ),
          Gap.h16,
          AppPrimaryButton(
            label: LocaleKeys.emergencyBackendEndCase.tr(),
            icon: AppIcons.check,
            onPressed: () => widget.onConfirmed(
                _outcomes[_outcomeIndex], _noteController.text),
          ),
        ],
      ),
    );
  }
}

class EmergencyCasesBody extends StatelessWidget {
  const EmergencyCasesBody(
      {super.key, required this.cases, this.onCasePressed});

  final List<EmergencyCaseEntity> cases;
  final ValueChanged<int>? onCasePressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.emergencyCasesTitle.tr(),
            subtitle: LocaleKeys.emergencyCasesSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (var i = 0; i < cases.length; i++)
                AppListRowCard(
                  icon: cases[i].icon,
                  title: cases[i].title,
                  subtitle: cases[i].line,
                  trailing: AppRowTimeTrailing(time: cases[i].time),
                  onTap: onCasePressed == null ? null : () => onCasePressed!(i),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class EmergencyDeclareBody extends StatelessWidget {
  const EmergencyDeclareBody({
    super.key,
    required this.types,
    required this.initialPlace,
    required this.initialMessage,
    this.onTypeChanged,
    this.placeController,
    this.onPlacePressed,
    this.messageController,
    this.onStopPassesChanged,
  });

  final List<AppChoiceData> types;
  final String initialPlace;
  final String initialMessage;
  final ValueChanged<int>? onTypeChanged;
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;
  final TextEditingController? messageController;
  final ValueChanged<bool>? onStopPassesChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(LocaleKeys.emergencyDeclareType.tr(),
              style: AppTextStyles.section.tint(context.palette.text)),
          Gap.h12,
          AppChoiceList(choices: types, onChanged: onTypeChanged),
          Gap.h12,
          EmergencyDeclareDetailsCardWidget(
              initialPlace: initialPlace,
              initialMessage: initialMessage,
              placeController: placeController,
              onPlacePressed: onPlacePressed,
              messageController: messageController,
              onStopPassesChanged: onStopPassesChanged),
        ],
      ),
    );
  }
}

class EmergencyDeclareDetailsCardWidget extends StatelessWidget {
  const EmergencyDeclareDetailsCardWidget(
      {super.key,
      required this.initialPlace,
      required this.initialMessage,
      this.placeController,
      this.onPlacePressed,
      this.messageController,
      this.onStopPassesChanged});

  final String initialPlace;
  final String initialMessage;

  /// Given by the screen when it sends the declaration.
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;
  final TextEditingController? messageController;
  final ValueChanged<bool>? onStopPassesChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
              label: LocaleKeys.emergencyDeclarePlace.tr(),
              icon: AppIcons.mapPin,
              controller: placeController,
              initialValue: initialPlace,
              isReadOnly: onPlacePressed != null,
              onTap: onPlacePressed),
          Gap.h16,
          AppNoteField(
              label: LocaleKeys.emergencyDeclareMessage.tr(),
              controller: messageController,
              initialValue: initialMessage,
              isOnCard: true),
          Gap.h8,
          AppSelectableToggleRow(
            title: LocaleKeys.emergencyDeclareStopPasses.tr(),
            line: LocaleKeys.emergencyDeclareStopPassesLine.tr(),
            initialValue: true,
            onChanged: onStopPassesChanged,
          ),
        ],
      ),
    );
  }
}

class EmergencyHomeBody extends StatelessWidget {
  const EmergencyHomeBody({
    super.key,
    required this.staffName,
    required this.roleName,
    required this.postName,
    required this.openCasesCount,
    required this.yesterdayCasesCount,
    required this.caseTitle,
    required this.caseLine,
    required this.caseSince,
    this.onOpenCasesPressed,
    this.onCasePressed,
    this.onDeclarePressed,
    this.hasOpenCase = true,
  });

  final String staffName;
  final String roleName;
  final String postName;
  final int openCasesCount;
  final int yesterdayCasesCount;
  final String caseTitle;
  final String caseLine;
  final String caseSince;
  final VoidCallback? onOpenCasesPressed;
  final VoidCallback? onCasePressed;
  final VoidCallback? onDeclarePressed;

  /// False hides the «يحتاج قرارك» card (no open case).
  final bool hasOpenCase;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmergencyHomeTopSheetWidget(
          staffName: staffName,
          roleName: roleName,
          postName: postName,
          openCasesCount: openCasesCount,
          yesterdayCasesCount: yesterdayCasesCount,
          onOpenCasesPressed: onOpenCasesPressed,
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasOpenCase) ...[
                AppSectionHeader(
                    title: LocaleKeys.securityHomeNeedsDecision.tr()),
                AppActionCard(
                  chipIcon: AppIcons.clock,
                  chipLabel: caseSince,
                  title: caseTitle,
                  line: caseLine,
                  buttonLabel: LocaleKeys.emergencyHomeOpenCaseButton.tr(),
                  onPressed: onCasePressed,
                ),
                Gap.h12,
              ] else
                Gap.h24,
              AppListRowCard(
                icon: AppIcons.siren,
                title: LocaleKeys.emergencyHomeDeclare.tr(),
                subtitle: LocaleKeys.emergencyHomeDeclareLine.tr(),
                onTap: onDeclarePressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class EmergencyHomeTopSheetWidget extends StatelessWidget {
  const EmergencyHomeTopSheetWidget({
    super.key,
    required this.staffName,
    required this.roleName,
    required this.postName,
    required this.openCasesCount,
    required this.yesterdayCasesCount,
    this.onOpenCasesPressed,
  });

  final String staffName;
  final String roleName;
  final String postName;
  final int openCasesCount;
  final int yesterdayCasesCount;
  final VoidCallback? onOpenCasesPressed;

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
              number: '$openCasesCount',
              label: LocaleKeys.emergencyHomeOpenCase.tr(),
              onTap: onOpenCasesPressed,
            ),
            endTile: AppLimeTile(
                number: '$yesterdayCasesCount',
                label: LocaleKeys.emergencyHomeYesterdayCase.tr()),
          ),
        ],
      ),
    );
  }
}

class EmergencyLogBody extends StatelessWidget {
  const EmergencyLogBody({super.key, required this.cases});

  final List<EmergencyCaseEntity> cases;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.emergencyLogTitle.tr(),
            subtitle: LocaleKeys.emergencyLogSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final item in cases)
                AppListRowCard(
                  icon: item.icon,
                  title: item.title,
                  subtitle: item.line,
                  trailing: AppRowTimeTrailing(time: item.time),
                  onTap: () {},
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class EmergencyCallRowWidget extends StatelessWidget {
  const EmergencyCallRowWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.line,
    this.onCallPressed,
  });

  final IconData icon;
  final String title;
  final String line;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return AppListRowCard(
      icon: icon,
      title: title,
      subtitle: line,
      trailing: AppSmallPillButton(
        label: LocaleKeys.commonCall.tr(),
        icon: AppIcons.phone,
        onPressed: onCallPressed ?? () {},
      ),
    );
  }
}

class EmergencyTakeoverHeaderWidget extends StatelessWidget {
  const EmergencyTakeoverHeaderWidget({
    super.key,
    required this.timeLabel,
    required this.icon,
    required this.title,
    required this.line,
  });

  final String timeLabel;
  final IconData icon;
  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppStatusChip(icon: AppIcons.clock, label: timeLabel),
        Gap.h24,
        AppTakeoverHero(icon: icon, title: title, line: line),
      ],
    );
  }
}

class EmergencySosBody extends StatelessWidget {
  const EmergencySosBody({
    super.key,
    required this.timeLabel,
    required this.title,
    required this.line,
    required this.facts,
    required this.contacts,
    this.onContactPressed,
  });

  final String timeLabel;
  final String title;
  final String line;
  final List<AppInfoLineData> facts;
  final List<EmergencyContactEntity> contacts;
  final ValueChanged<EmergencyContactEntity>? onContactPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
          AppSpace.s16, AppSizes.backRowTop, AppSpace.s16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmergencyTakeoverHeaderWidget(
              timeLabel: timeLabel,
              icon: AppIcons.heartPulse,
              title: title,
              line: line),
          Gap.h24,
          AppCard(child: AppInfoList(lines: facts)),
          for (final contact in contacts) ...[
            Gap.h8,
            EmergencyCallRowWidget(
              icon: contact.icon,
              title: contact.title,
              line: contact.number,
              onCallPressed: onContactPressed == null
                  ? null
                  : () => onContactPressed!(contact),
            ),
          ],
        ],
      ),
    );
  }
}
