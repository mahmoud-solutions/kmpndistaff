import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/utils/pg_interval.dart';
import 'package:kmpndi_staff/core/widgets/app_action_card.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_backend_action.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_data.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_list.dart';
import 'package:kmpndi_staff/core/widgets/app_dark_info_card.dart';
import 'package:kmpndi_staff/core/widgets/app_empty_state.dart';
import 'package:kmpndi_staff/core/widgets/app_floating_sheet_frame.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_info_list.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_person_hero_card.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_row_time_trailing.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_chip_wrap.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_selection_card_list.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/gate/domain/entities/gate_resident_match_entity.dart';
import 'package:kmpndi_staff/features/gate/presentation/widgets/gate_backend/gate_resident_picker_sheet_widget.dart';

/// Everything the Desk feature needs, created on first use.
void registerDeskFeature() {
  serviceLocator
    ..registerLazySingleton<DeskRemoteDataSource>(
      () => DeskRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<DeskRepository>(
      () => DeskRepositoryImpl(serviceLocator<DeskRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => ReceiveParcel(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(() => GetDeskHome(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(() => GetParcels(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => LogParcelCallAttempt(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => GetStoredFoundItems(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => RegisterFoundItem(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => VerifyIdentityHint(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => HandOverFoundItem(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => DeliverParcel(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => GetDeskUnitHousehold(serviceLocator<DeskRepository>()));
}

/// `desk_home`: parcel counts and the parcel waiting past the alert time.
class DeskHomeSummaryEntity extends Equatable {
  const DeskHomeSummaryEntity({
    this.waitingCount = 0,
    this.onTheWayCount = 0,
    this.deliveredCount = 0,
    this.longestWaitingParcelId,
  });

  final int waitingCount;
  final int onTheWayCount;
  final int deliveredCount;

  /// Set when a parcel waits longer than `parcel_waiting_alert_hours`.
  final String? longestWaitingParcelId;

  @override
  List<Object?> get props =>
      [waitingCount, onTheWayCount, deliveredCount, longestWaitingParcelId];
}

/// The parcel states `parcels_list` filters on.
enum DeskParcelStatus {
  waiting('waiting'),
  onTheWay('on_the_way'),
  delivered('delivered');

  const DeskParcelStatus(this.code);

  final String code;
}

/// A row of `parcels_list` (the server sends the unit id, not its name).
class DeskParcelRowEntity extends Equatable {
  const DeskParcelRowEntity({
    required this.id,
    required this.unitId,
    required this.carrier,
    required this.deliveryWay,
    this.waitingFor,
    this.callAttempts = 0,
  });

  final String id;
  final int unitId;

  /// amazon, aramex, dhl, bosta, noon, other.
  final String carrier;

  /// staff, pickup, courier.
  final String deliveryWay;

  /// How long it has waited since it was received.
  final Duration? waitingFor;
  final int callAttempts;

  @override
  List<Object?> get props => [id, unitId, carrier, deliveryWay, callAttempts];
}

/// A stored found item (`lost_items`), with the lost report it may match.
class DeskFoundItemRowEntity extends Equatable {
  const DeskFoundItemRowEntity({
    required this.id,
    required this.what,
    this.description,
    this.storagePlace,
    this.lostReportId,
    this.reportDescription,
    this.reportUnitId,
  });

  final String id;
  final String what;
  final String? description;
  final String? storagePlace;
  final String? lostReportId;
  final String? reportDescription;
  final int? reportUnitId;

  bool get hasMatch => lostReportId != null;

  @override
  List<Object?> get props => [id, what, lostReportId];
}

class DeskHouseholdMemberEntity extends Equatable {
  const DeskHouseholdMemberEntity({
    required this.profileId,
    required this.name,
    this.role,
    this.status,
  });

  final int profileId;
  final String name;
  final String? role;
  final String? status;

  @override
  List<Object?> get props => [profileId, name, role, status];
}

class DeskLostItemEntity {
  const DeskLostItemEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.line,
    required this.foundWhen,
  });

  final String id;
  final IconData icon;
  final String title;
  final String line;
  final String foundWhen;
}

class DeskParcelEntity {
  const DeskParcelEntity({
    required this.id,
    required this.residentName,
    required this.carrier,
    required this.unit,
    required this.receivedAgo,
  });

  final String id;
  final String residentName;
  final String carrier;
  final String unit;
  final String receivedAgo;
}

abstract interface class DeskRepository {
  /// receive_parcel: staff, pickup or courier.
  ResultVoid receiveParcel(
      {required int unitId,
      int? residentProfileId,
      required String carrier,
      required String deliveryWay});

  /// desk_home: parcel counts.
  ResultFuture<DeskHomeSummaryEntity> getHome(int compoundId);

  /// parcels_list of one status, oldest first.
  ResultFuture<List<DeskParcelRowEntity>> getParcels(
      {required int compoundId, required DeskParcelStatus status});

  /// parcel_call_attempt: the resident was called.
  ResultVoid logCallAttempt(String parcelId);

  /// lost_items: found items still stored, with a matching report if any.
  ResultFuture<List<DeskFoundItemRowEntity>> getStoredItems(int compoundId);

  /// register_found_item.
  ResultVoid registerFoundItem(
      {required int compoundId,
      required String what,
      required String description,
      required String foundAtPlace,
      required String storagePlace});

  /// verify_identity_hint: check last 4 digits of national ID and birth year.
  ResultFuture<bool> verifyIdentityHint(
      {required int profileId, required String last4, required int birthYear});

  /// hand_over_found_item after verifying identity.
  ResultVoid handOverFoundItem(
      {required String foundItemId,
      required int toProfileId,
      required String last4,
      required int birthYear});

  /// deliver_parcel for pickup parcels to an active unit member.
  ResultVoid deliverParcel(
      {required String parcelId, required int toProfileId});

  /// household(p_unit_id) for picking the resident receiving a parcel or found item.
  ResultFuture<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId);
}

class DeliverParcelParams extends Equatable {
  const DeliverParcelParams({
    required this.parcelId,
    required this.toProfileId,
  });

  final String parcelId;
  final int toProfileId;

  @override
  List<Object?> get props => [parcelId, toProfileId];
}

/// deliver_parcel for pickup parcels to an active unit member.
class DeliverParcel extends UseCase<void, DeliverParcelParams> {
  const DeliverParcel(this._repository);

  final DeskRepository _repository;

  @override
  ResultVoid call(DeliverParcelParams params) => _repository.deliverParcel(
      parcelId: params.parcelId, toProfileId: params.toProfileId);
}

/// desk_home: parcel counts.
class GetDeskHome extends UseCase<DeskHomeSummaryEntity, int> {
  const GetDeskHome(this._repository);

  final DeskRepository _repository;

  @override
  ResultFuture<DeskHomeSummaryEntity> call(int params) =>
      _repository.getHome(params);
}

/// household(p_unit_id) for picking the resident receiving a parcel or found item.
class GetDeskUnitHousehold
    extends UseCase<List<DeskHouseholdMemberEntity>, int> {
  const GetDeskUnitHousehold(this._repository);

  final DeskRepository _repository;

  @override
  ResultFuture<List<DeskHouseholdMemberEntity>> call(int params) =>
      _repository.getUnitHousehold(params);
}

class GetParcelsParams extends Equatable {
  const GetParcelsParams({
    required this.compoundId,
    required this.status,
  });

  final int compoundId;
  final DeskParcelStatus status;

  @override
  List<Object?> get props => [compoundId, status];
}

/// parcels_list of one status, oldest first.
class GetParcels extends UseCase<List<DeskParcelRowEntity>, GetParcelsParams> {
  const GetParcels(this._repository);

  final DeskRepository _repository;

  @override
  ResultFuture<List<DeskParcelRowEntity>> call(GetParcelsParams params) =>
      _repository.getParcels(
          compoundId: params.compoundId, status: params.status);
}

/// lost_items: found items still stored, with a matching report if any.
class GetStoredFoundItems extends UseCase<List<DeskFoundItemRowEntity>, int> {
  const GetStoredFoundItems(this._repository);

  final DeskRepository _repository;

  @override
  ResultFuture<List<DeskFoundItemRowEntity>> call(int params) =>
      _repository.getStoredItems(params);
}

class HandOverFoundItemParams extends Equatable {
  const HandOverFoundItemParams({
    required this.foundItemId,
    required this.toProfileId,
    required this.last4,
    required this.birthYear,
  });

  final String foundItemId;
  final int toProfileId;
  final String last4;
  final int birthYear;

  @override
  List<Object?> get props => [foundItemId, toProfileId, last4, birthYear];
}

/// hand_over_found_item after verifying identity.
class HandOverFoundItem extends UseCase<void, HandOverFoundItemParams> {
  const HandOverFoundItem(this._repository);

  final DeskRepository _repository;

  @override
  ResultVoid call(HandOverFoundItemParams params) =>
      _repository.handOverFoundItem(
          foundItemId: params.foundItemId,
          toProfileId: params.toProfileId,
          last4: params.last4,
          birthYear: params.birthYear);
}

/// parcel_call_attempt: the resident was called.
class LogParcelCallAttempt extends UseCase<void, String> {
  const LogParcelCallAttempt(this._repository);

  final DeskRepository _repository;

  @override
  ResultVoid call(String params) => _repository.logCallAttempt(params);
}

class ReceiveParcelParams extends Equatable {
  const ReceiveParcelParams({
    required this.unitId,
    this.residentProfileId,
    required this.carrier,
    required this.deliveryWay,
  });

  final int unitId;
  final int? residentProfileId;
  final String carrier;
  final String deliveryWay;

  @override
  List<Object?> get props => [unitId, residentProfileId, carrier, deliveryWay];
}

/// receive_parcel: staff, pickup or courier.
class ReceiveParcel extends UseCase<void, ReceiveParcelParams> {
  const ReceiveParcel(this._repository);

  final DeskRepository _repository;

  @override
  ResultVoid call(ReceiveParcelParams params) => _repository.receiveParcel(
      unitId: params.unitId,
      residentProfileId: params.residentProfileId,
      carrier: params.carrier,
      deliveryWay: params.deliveryWay);
}

class RegisterFoundItemParams extends Equatable {
  const RegisterFoundItemParams({
    required this.compoundId,
    required this.what,
    required this.description,
    required this.foundAtPlace,
    required this.storagePlace,
  });

  final int compoundId;
  final String what;
  final String description;
  final String foundAtPlace;
  final String storagePlace;

  @override
  List<Object?> get props =>
      [compoundId, what, description, foundAtPlace, storagePlace];
}

/// register_found_item.
class RegisterFoundItem extends UseCase<void, RegisterFoundItemParams> {
  const RegisterFoundItem(this._repository);

  final DeskRepository _repository;

  @override
  ResultVoid call(RegisterFoundItemParams params) =>
      _repository.registerFoundItem(
          compoundId: params.compoundId,
          what: params.what,
          description: params.description,
          foundAtPlace: params.foundAtPlace,
          storagePlace: params.storagePlace);
}

class VerifyIdentityHintParams extends Equatable {
  const VerifyIdentityHintParams({
    required this.profileId,
    required this.last4,
    required this.birthYear,
  });

  final int profileId;
  final String last4;
  final int birthYear;

  @override
  List<Object?> get props => [profileId, last4, birthYear];
}

/// verify_identity_hint: check last 4 digits of national ID and birth year.
class VerifyIdentityHint extends UseCase<bool, VerifyIdentityHintParams> {
  const VerifyIdentityHint(this._repository);

  final DeskRepository _repository;

  @override
  ResultFuture<bool> call(VerifyIdentityHintParams params) =>
      _repository.verifyIdentityHint(
          profileId: params.profileId,
          last4: params.last4,
          birthYear: params.birthYear);
}

/// Calls of the Desk feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class DeskRemoteDataSource {
  Future<void> receiveParcel(
      {required int unitId,
      int? residentProfileId,
      required String carrier,
      required String deliveryWay});

  Future<DeskHomeSummaryEntity> getHome(int compoundId);

  Future<List<DeskParcelRowEntity>> getParcels(
      {required int compoundId, required DeskParcelStatus status});

  Future<void> logCallAttempt(String parcelId);

  Future<List<DeskFoundItemRowEntity>> getStoredItems(int compoundId);

  Future<void> registerFoundItem(
      {required int compoundId,
      required String what,
      required String description,
      required String foundAtPlace,
      required String storagePlace});

  Future<bool> verifyIdentityHint(
      {required int profileId, required String last4, required int birthYear});

  Future<void> handOverFoundItem(
      {required String foundItemId,
      required int toProfileId,
      required String last4,
      required int birthYear});

  Future<void> deliverParcel(
      {required String parcelId, required int toProfileId});

  Future<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId);
}

/// Section W4-05 of the API guide (the front desk).
class DeskRemoteDataSourceImpl implements DeskRemoteDataSource {
  DeskRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  static String _newId() => const Uuid().v7();

  @override
  Future<void> receiveParcel({
    required int unitId,
    int? residentProfileId,
    required String carrier,
    required String deliveryWay,
  }) =>
      _rpc.callRpcFunctionKeepingNulls('receive_parcel', {
        'p_id': _newId(),
        'p_unit_id': unitId,
        'p_resident_profile_id': residentProfileId,
        'p_carrier': carrier,
        'p_delivery_way': deliveryWay,
      });

  /// desk_home: {waiting, on_the_way, delivered, longest_waiting}.
  @override
  Future<DeskHomeSummaryEntity> getHome(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'desk_home',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    return DeskHomeSummaryEntity(
      waitingCount: json.readIntOrNull('waiting') ?? 0,
      onTheWayCount: json.readIntOrNull('on_the_way') ?? 0,
      deliveredCount: json.readIntOrNull('delivered') ?? 0,
      longestWaitingParcelId: json.readStringOrNull('longest_waiting'),
    );
  }

  /// parcels_list: (id, unit_id, carrier, delivery_way, status,
  /// waiting_time, call_attempts).
  @override
  Future<List<DeskParcelRowEntity>> getParcels({
    required int compoundId,
    required DeskParcelStatus status,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('parcels_list', {
      'p_compound_id': compoundId,
      'p_filter': status.code,
    });
    return [
      for (final row in rows)
        DeskParcelRowEntity(
          id: row.readStringOrDefault('id'),
          unitId: row.readIntOrNull('unit_id') ?? 0,
          carrier: row.readStringOrDefault('carrier', 'other'),
          deliveryWay: row.readStringOrDefault('delivery_way', 'pickup'),
          waitingFor: parsePgInterval(row['waiting_time']),
          callAttempts: row.readIntOrNull('call_attempts') ?? 0,
        ),
    ];
  }

  @override
  Future<void> logCallAttempt(String parcelId) =>
      _rpc.callRpcFunction('parcel_call_attempt', {'p_parcel_id': parcelId});

  /// lost_items: (found_item_id, what, description, storage_place,
  /// lost_report_id, report_description, unit_id).
  @override
  Future<List<DeskFoundItemRowEntity>> getStoredItems(int compoundId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'lost_items',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        DeskFoundItemRowEntity(
          id: row.readStringOrDefault('found_item_id'),
          what: row.readStringOrDefault('what'),
          description: row.readStringOrNull('description'),
          storagePlace: row.readStringOrNull('storage_place'),
          lostReportId: row.readStringOrNull('lost_report_id'),
          reportDescription: row.readStringOrNull('report_description'),
          reportUnitId: row.readIntOrNull('unit_id'),
        ),
    ];
  }

  @override
  Future<void> registerFoundItem({
    required int compoundId,
    required String what,
    required String description,
    required String foundAtPlace,
    required String storagePlace,
  }) =>
      _rpc.callRpcFunction('register_found_item', {
        'p_id': _newId(),
        'p_compound_id': compoundId,
        'p_what': what.trim(),
        'p_description': description.trim(),
        'p_found_at_place': foundAtPlace.trim(),
        'p_storage_place': storagePlace.trim(),
      });

  @override
  Future<bool> verifyIdentityHint({
    required int profileId,
    required String last4,
    required int birthYear,
  }) async {
    final result = await _rpc.callRpcFunction('verify_identity_hint', {
      'p_profile_id': profileId,
      'p_last4': last4.trim(),
      'p_birth_year': birthYear,
    });
    return result == true;
  }

  @override
  Future<void> handOverFoundItem({
    required String foundItemId,
    required int toProfileId,
    required String last4,
    required int birthYear,
  }) =>
      _rpc.callRpcFunction('hand_over_found_item', {
        'p_found_item_id': foundItemId,
        'p_to_profile_id': toProfileId,
        'p_last4': last4.trim(),
        'p_birth_year': birthYear,
      });

  @override
  Future<void> deliverParcel({
    required String parcelId,
    required int toProfileId,
  }) =>
      _rpc.callRpcFunction('deliver_parcel', {
        'p_parcel_id': parcelId,
        'p_to_profile_id': toProfileId,
      });

  @override
  Future<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'household',
      {'p_unit_id': unitId},
    );
    return [
      for (final row in rows)
        DeskHouseholdMemberEntity(
          profileId: row.readIntOrNull('profile_id') ?? 0,
          name: row.readStringOrDefault('name'),
          role: row.readStringOrNull('role'),
          status: row.readStringOrNull('status'),
        ),
    ];
  }
}

class DeskRepositoryImpl implements DeskRepository {
  DeskRepositoryImpl(this._remote);

  final DeskRemoteDataSource _remote;

  @override
  ResultVoid receiveParcel(
          {required int unitId,
          int? residentProfileId,
          required String carrier,
          required String deliveryWay}) =>
      runAndCatchFailure(() => _remote.receiveParcel(
          unitId: unitId,
          residentProfileId: residentProfileId,
          carrier: carrier,
          deliveryWay: deliveryWay));

  @override
  ResultFuture<DeskHomeSummaryEntity> getHome(int compoundId) =>
      runAndCatchFailure(() => _remote.getHome(compoundId));

  @override
  ResultFuture<List<DeskParcelRowEntity>> getParcels(
          {required int compoundId, required DeskParcelStatus status}) =>
      runAndCatchFailure(
          () => _remote.getParcels(compoundId: compoundId, status: status));

  @override
  ResultVoid logCallAttempt(String parcelId) =>
      runAndCatchFailure(() => _remote.logCallAttempt(parcelId));

  @override
  ResultFuture<List<DeskFoundItemRowEntity>> getStoredItems(int compoundId) =>
      runAndCatchFailure(() => _remote.getStoredItems(compoundId));

  @override
  ResultVoid registerFoundItem(
          {required int compoundId,
          required String what,
          required String description,
          required String foundAtPlace,
          required String storagePlace}) =>
      runAndCatchFailure(() => _remote.registerFoundItem(
          compoundId: compoundId,
          what: what,
          description: description,
          foundAtPlace: foundAtPlace,
          storagePlace: storagePlace));

  @override
  ResultFuture<bool> verifyIdentityHint(
          {required int profileId,
          required String last4,
          required int birthYear}) =>
      runAndCatchFailure(() => _remote.verifyIdentityHint(
          profileId: profileId, last4: last4, birthYear: birthYear));

  @override
  ResultVoid handOverFoundItem(
          {required String foundItemId,
          required int toProfileId,
          required String last4,
          required int birthYear}) =>
      runAndCatchFailure(() => _remote.handOverFoundItem(
          foundItemId: foundItemId,
          toProfileId: toProfileId,
          last4: last4,
          birthYear: birthYear));

  @override
  ResultVoid deliverParcel(
          {required String parcelId, required int toProfileId}) =>
      runAndCatchFailure(() =>
          _remote.deliverParcel(parcelId: parcelId, toProfileId: toProfileId));

  @override
  ResultFuture<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId) =>
      runAndCatchFailure(() => _remote.getUnitHousehold(unitId));
}

abstract final class DeskRoutes {
  static const String home = '/desk/home';
  static const String parcels = '/desk/parcels';
  static const String lost = '/desk/lost';
  static const String newParcelSegment = 'new-parcel';
  static const String newParcel = '$home/$newParcelSegment';
  static const String foundItemSegment = 'found-item';
  static const String foundItem = '$home/$foundItemSegment';
  static const String idParam = 'id';
  static const String parcelSegment = 'parcel/:$idParam';
  static const String matchSegment = 'match/:$idParam';
  static const String identitySegment = 'identity';

  static String homeParcel(String id) => '$home/parcel/$id';

  static String parcel(String id) => '$parcels/parcel/$id';

  static String match(String id) => '$lost/match/$id';

  static String identity(String id) => '${match(id)}/$identitySegment';

  static String get verifyIdentity => '$lost/$identitySegment';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffDeskHomeScreen()
            : const DeskHomeScreen();
      case 'parcels':
        return AppEnv.hasBackend
            ? const StaffDeskParcelsScreen()
            : const DeskParcelsScreen();
      case 'lost':
        return AppEnv.hasBackend
            ? const StaffDeskLostScreen()
            : const DeskLostScreen();
      case 'more':
        return const DeskMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'home' => [
          GoRoute(
            path: newParcelSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffDeskNewParcelScreen()
                : const DeskNewParcelScreen(),
          ),
          _parcelRoute(rootNavigatorKey),
          GoRoute(
            path: foundItemSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffDeskFoundItemScreen()
                : const DeskFoundItemScreen(),
          ),
        ],
      'parcels' => [_parcelRoute(rootNavigatorKey)],
      'lost' => [
          GoRoute(
            path: identitySegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const StaffDeskIdentityScreen(),
          ),
          GoRoute(
            path: matchSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) {
              final extra = state.extra;
              if (AppEnv.hasBackend && extra is DeskFoundItemRowEntity) {
                return StaffDeskMatchScreen(item: extra);
              }
              return DeskMatchScreen(
                  requestId: state.pathParameters[idParam] ?? '');
            },
            routes: [
              GoRoute(
                path: identitySegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) {
                  final extra = state.extra;
                  return AppEnv.hasBackend
                      ? StaffDeskIdentityScreen(
                          foundItem:
                              extra is DeskFoundItemRowEntity ? extra : null)
                      : DeskIdentityScreen(
                          requestId: state.pathParameters[idParam] ?? '');
                },
              ),
            ],
          ),
        ],
      _ => const [],
    };
  }

  static GoRoute _parcelRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: parcelSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => switch (state.extra) {
          final DeskParcelRowEntity parcel when AppEnv.hasBackend =>
            StaffDeskParcelScreen(parcel: parcel),
          _ => DeskParcelScreen(parcelId: state.pathParameters[idParam] ?? ''),
        },
      );
}

class DeskFoundItemBody extends StatelessWidget {
  const DeskFoundItemBody({
    super.key,
    required this.kinds,
    required this.initialKindIndex,
    required this.initialDescription,
    required this.initialPlace,
    required this.storagePlaces,
    required this.initialStorageIndex,
    this.onAddPhotoPressed,
    this.onKindChanged,
    this.onStorageChanged,
    this.descriptionController,
    this.placeController,
  });

  final List<String> kinds;
  final int initialKindIndex;
  final String initialDescription;
  final String initialPlace;
  final List<String> storagePlaces;
  final int initialStorageIndex;
  final VoidCallback? onAddPhotoPressed;
  final ValueChanged<int>? onKindChanged;
  final ValueChanged<int>? onStorageChanged;

  /// With a controller the field starts from it, not from the initial text.
  final TextEditingController? descriptionController;
  final TextEditingController? placeController;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(LocaleKeys.deskFoundItemWhatIsIt.tr(),
                    style: AppTextStyles.label.tint(palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: kinds,
                    initialIndex: initialKindIndex,
                    onSelected: onKindChanged,
                    isOnCard: true),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.deskFoundItemDescription.tr(),
                  icon: AppIcons.pencil,
                  controller: descriptionController,
                  initialValue:
                      descriptionController == null ? initialDescription : null,
                ),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.deskFoundItemWhereFound.tr(),
                  icon: AppIcons.mapPin,
                  controller: placeController,
                  initialValue: placeController == null ? initialPlace : null,
                ),
              ],
            ),
          ),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(LocaleKeys.deskFoundItemWhereKept.tr(),
                    style: AppTextStyles.label.tint(palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: storagePlaces,
                    initialIndex: initialStorageIndex,
                    onSelected: onStorageChanged,
                    isOnCard: true),
              ],
            ),
          ),
          Gap.h12,
          AppListRowCard(
            icon: AppIcons.camera,
            title: LocaleKeys.deskFoundItemAddPhoto.tr(),
            subtitle: LocaleKeys.deskFoundItemAddPhotoLine.tr(),
            onTap: onAddPhotoPressed,
          ),
        ],
      ),
    );
  }
}

class DeskHomeActionsWidget extends StatelessWidget {
  const DeskHomeActionsWidget(
      {super.key, this.onReceiveParcelPressed, this.onFoundSomethingPressed});

  final VoidCallback? onReceiveParcelPressed;
  final VoidCallback? onFoundSomethingPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppSecondaryButton(
            label: LocaleKeys.deskHomeReceiveParcel.tr(),
            icon: AppIcons.packagePlus,
            onPressed: onReceiveParcelPressed,
          ),
        ),
        Gap.w8,
        Expanded(
          child: AppSecondaryButton(
            label: LocaleKeys.deskHomeFoundSomething.tr(),
            icon: AppIcons.hand,
            onPressed: onFoundSomethingPressed,
          ),
        ),
      ],
    );
  }
}

class DeskHomeBody extends StatelessWidget {
  const DeskHomeBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.waitingParcelsCount,
    required this.storedItemsCount,
    this.stuckSince,
    this.stuckTitle,
    this.stuckLine,
    this.onWaitingParcelsPressed,
    this.onStoredItemsPressed,
    this.onViewParcelPressed,
    this.onReceiveParcelPressed,
    this.onFoundSomethingPressed,
  });

  final String staffName;
  final String roleLine;
  final int waitingParcelsCount;
  final int storedItemsCount;

  /// The parcel stuck at the desk; the card is hidden when [stuckTitle] is
  /// null.
  final String? stuckSince;
  final String? stuckTitle;
  final String? stuckLine;
  final VoidCallback? onWaitingParcelsPressed;
  final VoidCallback? onStoredItemsPressed;
  final VoidCallback? onViewParcelPressed;
  final VoidCallback? onReceiveParcelPressed;
  final VoidCallback? onFoundSomethingPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTopSheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppHomeHeader(
                letter: firstLetter(staffName),
                greeting: LocaleKeys.commonGoodMorning
                    .tr(namedArgs: {'name': staffName.split(' ').first}),
                line: roleLine,
                onNotificationsPressed: () {},
              ),
              Gap.h24,
              AppLimeTilePair(
                startTile: AppLimeTile(
                  number: '$waitingParcelsCount',
                  label: LocaleKeys.deskHomeWaitingParcels.tr(),
                  onTap: onWaitingParcelsPressed,
                ),
                endTile: AppLimeTile(
                  number: '$storedItemsCount',
                  label: LocaleKeys.deskHomeStoredItems.tr(),
                  onTap: onStoredItemsPressed,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (stuckTitle case final title?) ...[
                AppSectionHeader(title: LocaleKeys.deskHomeNeedsDecision.tr()),
                AppActionCard(
                  chipIcon: AppIcons.clockAlert,
                  chipLabel: stuckSince ?? '',
                  title: title,
                  line: stuckLine ?? '',
                  buttonLabel: LocaleKeys.deskHomeViewParcel.tr(),
                  onPressed: onViewParcelPressed,
                ),
                Gap.h12,
              ],
              DeskHomeActionsWidget(
                onReceiveParcelPressed: onReceiveParcelPressed,
                onFoundSomethingPressed: onFoundSomethingPressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DeskIdentityBody extends StatelessWidget {
  const DeskIdentityBody({
    super.key,
    required this.letter,
    required this.name,
    required this.line,
    required this.facts,
  });

  final String letter;
  final String name;
  final String line;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppPersonHeroCard(letter: letter, name: name, line: line),
          Gap.h12,
          DeskIdentityDetailsCardWidget(facts: facts),
        ],
      ),
    );
  }
}

class DeskIdentityDetailsCardWidget extends StatelessWidget {
  const DeskIdentityDetailsCardWidget({super.key, required this.facts});

  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(LocaleKeys.deskIdentityQuestion.tr(),
              style: AppTextStyles.navTitle.tint(context.palette.text)),
          Gap.h12,
          AppInfoList(lines: facts),
        ],
      ),
    );
  }
}

class DeskLostBody extends StatelessWidget {
  const DeskLostBody({
    super.key,
    required this.requestTitle,
    required this.requestLine,
    required this.filters,
    required this.items,
    this.onMatchPressed,
    this.onItemPressed,
  });

  final String requestTitle;
  final String requestLine;
  final List<String> filters;
  final List<DeskLostItemEntity> items;
  final VoidCallback? onMatchPressed;
  final ValueChanged<DeskLostItemEntity>? onItemPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.deskLostTitle.tr(),
            subtitle: LocaleKeys.deskLostSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppDarkInfoCard(
            icon: AppIcons.search,
            title: requestTitle,
            line: requestLine,
            buttonLabel: LocaleKeys.deskLostMatch.tr(),
            buttonIcon: forwardArrowIcon(context),
            onButtonPressed: onMatchPressed,
          ),
        ),
        Gap.h24,
        AppSelectableFilterChipRow(labels: filters),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final item in items)
                AppListRowCard(
                  icon: item.icon,
                  title: item.title,
                  subtitle: item.line,
                  trailing: AppRowTimeTrailing(time: item.foundWhen),
                  onTap:
                      onItemPressed == null ? null : () => onItemPressed!(item),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class DeskMatchBody extends StatelessWidget {
  const DeskMatchBody({
    super.key,
    required this.residentName,
    required this.description,
    required this.facts,
    required this.storedItem,
    this.onStoredItemPressed,
  });

  final String residentName;
  final String description;
  final List<AppInfoLineData> facts;
  final DeskLostItemEntity storedItem;
  final VoidCallback? onStoredItemPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DeskMatchRequestCardWidget(
            label: LocaleKeys.deskMatchDescribed
                .tr(namedArgs: {'name': residentName}),
            description: description,
            facts: facts,
          ),
          Gap.h24,
          Text(LocaleKeys.deskMatchStoredItem.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppListRowCard(
            icon: storedItem.icon,
            title: storedItem.title,
            subtitle: storedItem.line,
            onTap: onStoredItemPressed,
          ),
        ],
      ),
    );
  }
}

class DeskMatchRequestCardWidget extends StatelessWidget {
  const DeskMatchRequestCardWidget({
    super.key,
    required this.label,
    required this.description,
    required this.facts,
  });

  final String label;
  final String description;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.label.tint(palette.textSecondary)),
          Gap.h8,
          Text(description, style: AppTextStyles.body.tint(palette.text)),
          Gap.h16,
          AppInfoList(lines: facts),
        ],
      ),
    );
  }
}

class DeskMoreBody extends StatelessWidget {
  const DeskMoreBody({super.key, this.onSignOutPressed});

  final VoidCallback? onSignOutPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(title: LocaleKeys.commonMore.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSecondaryButton(
            label: LocaleKeys.commonSignOut.tr(),
            icon: AppIcons.logOut,
            onPressed: onSignOutPressed,
          ),
        ),
      ],
    );
  }
}

class DeskNewParcelBody extends StatelessWidget {
  const DeskNewParcelBody({
    super.key,
    required this.initialResident,
    required this.carriers,
    required this.initialCarrierIndex,
    required this.deliveryOptions,
    this.residentController,
    this.onResidentFieldTapped,
    this.onCarrierChanged,
    this.onDeliveryChanged,
  });

  final String initialResident;
  final List<String> carriers;
  final int initialCarrierIndex;
  final List<AppChoiceData> deliveryOptions;

  /// Given by the screen: the field then opens the resident search.
  final TextEditingController? residentController;
  final VoidCallback? onResidentFieldTapped;
  final ValueChanged<int>? onCarrierChanged;
  final ValueChanged<int>? onDeliveryChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  label: LocaleKeys.deskNewParcelResidentOrUnit.tr(),
                  icon: AppIcons.search,
                  controller: residentController,
                  initialValue: initialResident,
                  isReadOnly: onResidentFieldTapped != null,
                  onTap: onResidentFieldTapped,
                ),
                Gap.h16,
                Text(LocaleKeys.deskNewParcelCarrier.tr(),
                    style: AppTextStyles.label.tint(palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: carriers,
                    initialIndex: initialCarrierIndex,
                    isOnCard: true,
                    onSelected: onCarrierChanged),
              ],
            ),
          ),
          Gap.h24,
          Text(LocaleKeys.deskNewParcelHowDelivered.tr(),
              style: AppTextStyles.label.tint(palette.textSecondary)),
          Gap.h8,
          AppSelectableSelectionCardList(
              options: deliveryOptions, onSelected: onDeliveryChanged),
        ],
      ),
    );
  }
}

class DeskParcelBody extends StatelessWidget {
  const DeskParcelBody({
    super.key,
    required this.waitingSince,
    required this.title,
    required this.facts,
    required this.residentLetter,
    required this.residentName,
    required this.residentLine,
    this.onCallPressed,
  });

  final String waitingSince;
  final String title;
  final List<AppInfoLineData> facts;
  final String residentLetter;
  final String residentName;
  final String residentLine;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DeskParcelCardWidget(
              waitingSince: waitingSince, title: title, facts: facts),
          Gap.h12,
          AppListRowCard(
            letter: residentLetter,
            title: residentName,
            subtitle: residentLine,
            trailing: AppSmallPillButton(
              label: LocaleKeys.commonCall.tr(),
              icon: AppIcons.phone,
              onPressed: onCallPressed ?? () {},
            ),
          ),
        ],
      ),
    );
  }
}

class DeskParcelCardWidget extends StatelessWidget {
  const DeskParcelCardWidget(
      {super.key,
      required this.waitingSince,
      required this.title,
      required this.facts});

  final String waitingSince;
  final String title;
  final List<AppInfoLineData> facts;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(icon: AppIcons.clockAlert, label: waitingSince),
          Gap.h12,
          Text(title, style: AppTextStyles.title.tint(context.palette.text)),
          Gap.h16,
          AppInfoList(lines: facts),
        ],
      ),
    );
  }
}

class DeskParcelsBody extends StatelessWidget {
  const DeskParcelsBody(
      {super.key,
      required this.filters,
      required this.parcels,
      this.onParcelPressed,
      this.onFilterChanged,
      this.emptyLine});

  final List<String> filters;
  final List<DeskParcelEntity> parcels;
  final ValueChanged<DeskParcelEntity>? onParcelPressed;
  final ValueChanged<int>? onFilterChanged;

  /// Shown instead of the list when [parcels] is empty.
  final String? emptyLine;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.deskParcelsTitle.tr(),
            subtitle: LocaleKeys.deskParcelsSubtitle.tr()),
        AppSelectableFilterChipRow(
            labels: filters, onSelected: onFilterChanged),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              if (parcels.isEmpty && emptyLine != null)
                AppEmptyState(
                    icon: AppIcons.package,
                    title: LocaleKeys.deskParcelsTitle.tr(),
                    line: emptyLine!),
              for (final parcel in parcels)
                AppListRowCard(
                  icon: AppIcons.package,
                  title: parcel.residentName,
                  subtitle: LocaleKeys.deskParcelsLine.tr(namedArgs: {
                    'carrier': parcel.carrier,
                    'unit': parcel.unit
                  }),
                  trailing: AppRowTimeTrailing(time: parcel.receivedAgo),
                  onTap: onParcelPressed == null
                      ? null
                      : () => onParcelPressed!(parcel),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class StaffDeskHouseholdSheetWidget extends StatefulWidget {
  const StaffDeskHouseholdSheetWidget({
    super.key,
    required this.members,
    required this.onMemberPicked,
  });

  final List<DeskHouseholdMemberEntity> members;
  final ValueChanged<DeskHouseholdMemberEntity> onMemberPicked;

  @override
  State<StaffDeskHouseholdSheetWidget> createState() =>
      _StaffDeskHouseholdSheetWidgetState();
}

class _StaffDeskHouseholdSheetWidgetState
    extends State<StaffDeskHouseholdSheetWidget> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppFloatingSheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            LocaleKeys.deskBackendChooseHouseholdMember.tr(),
            style: AppTextStyles.section.tint(palette.text),
          ),
          Gap.h16,
          AppChoiceList(
            isOnCard: true,
            choices: [
              for (final member in widget.members)
                AppChoiceData(
                  icon: AppIcons.user,
                  title: member.name,
                  line: member.role ?? '',
                ),
            ],
            onChanged: (index) => _selectedIndex = index,
          ),
          Gap.h20,
          AppPrimaryButton(
            label: LocaleKeys.deskBackendDeliverToResident.tr(),
            icon: AppIcons.check,
            onPressed: () =>
                widget.onMemberPicked(widget.members[_selectedIndex]),
          ),
        ],
      ),
    );
  }
}

class StaffDeskIdentityBody extends StatelessWidget {
  const StaffDeskIdentityBody({
    super.key,
    required this.residentController,
    required this.last4Controller,
    required this.birthYearController,
    required this.onPickResidentPressed,
    this.isMatched,
  });

  final TextEditingController residentController;
  final TextEditingController last4Controller;
  final TextEditingController birthYearController;
  final VoidCallback onPickResidentPressed;
  final bool? isMatched;

  @override
  Widget build(BuildContext context) {
    final matched = isMatched;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: residentController,
                  label: LocaleKeys.deskNewParcelResidentOrUnit.tr(),
                  hint: LocaleKeys.deskBackendChooseResident.tr(),
                  icon: AppIcons.user,
                  isReadOnly: true,
                  onTap: onPickResidentPressed,
                ),
                Gap.h16,
                AppTextField(
                  controller: last4Controller,
                  label: LocaleKeys.deskBackendIdentityLast4Label.tr(),
                  hint: LocaleKeys.deskBackendIdentityLast4Hint.tr(),
                  icon: AppIcons.idCard,
                  keyboardType: TextInputType.number,
                  isLeftToRight: true,
                ),
                Gap.h16,
                AppTextField(
                  controller: birthYearController,
                  label: LocaleKeys.deskBackendIdentityBirthYearLabel.tr(),
                  hint: LocaleKeys.deskBackendIdentityBirthYearHint.tr(),
                  icon: AppIcons.calendar,
                  keyboardType: TextInputType.number,
                  isLeftToRight: true,
                ),
              ],
            ),
          ),
          if (matched != null) ...[
            Gap.h12,
            AppDarkInfoCard(
              icon: matched ? AppIcons.circleCheck : AppIcons.x,
              title: matched
                  ? LocaleKeys.deskBackendIdentityMatched.tr()
                  : LocaleKeys.deskBackendIdentityNotMatched.tr(),
              line: matched
                  ? LocaleKeys.deskBackendIdentityMatchedLine.tr()
                  : LocaleKeys.deskBackendIdentityNotMatchedLine.tr(),
            ),
          ],
        ],
      ),
    );
  }
}

class DeskFoundItemScreen extends StatelessWidget {
  const DeskFoundItemScreen({super.key});

  List<String> get _kinds => [
        LocaleKeys.deskFoundItemBag.tr(),
        LocaleKeys.deskFoundItemKeys.tr(),
        LocaleKeys.deskFoundItemPhone.tr(),
        LocaleKeys.deskFoundItemWallet.tr(),
        LocaleKeys.deskSampleOther.tr(),
      ];

  List<String> get _storagePlaces => [
        LocaleKeys.deskFoundItemDrawer1.tr(),
        LocaleKeys.deskFoundItemDrawer2.tr(),
        LocaleKeys.deskFoundItemSafe.tr(),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.deskHomeFoundSomething.tr()),
      body: DeskFoundItemBody(
        kinds: _kinds,
        initialKindIndex: 3,
        initialDescription: LocaleKeys.deskSampleWalletDescription.tr(),
        initialPlace: LocaleKeys.deskSampleStadiumStands.tr(),
        storagePlaces: _storagePlaces,
        initialStorageIndex: 1,
        onAddPhotoPressed: () {},
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.deskFoundItemHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskFoundItemSave.tr(),
          icon: AppIcons.archive,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class DeskHomeScreen extends StatelessWidget {
  const DeskHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: DeskHomeBody(
        staffName: StaffCompound.nameOr(
          LocaleKeys.rolesDeskStaff.tr(),
          languageCode: context.locale.languageCode,
        ),
        roleLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.deskHomeRoleTitle.tr(),
            'post': LocaleKeys.rolesDeskPost.tr()
          },
        ),
        waitingParcelsCount: 5,
        storedItemsCount: 3,
        stuckSince: LocaleKeys.deskSampleTwoDaysAgo.tr(),
        stuckTitle: LocaleKeys.deskSampleStuckTitle.tr(),
        stuckLine: LocaleKeys.deskSampleStuckLine.tr(),
        onWaitingParcelsPressed: () => context.go(DeskRoutes.parcels),
        onStoredItemsPressed: () => context.go(DeskRoutes.lost),
        onViewParcelPressed: () =>
            context.push(DeskRoutes.homeParcel('bosta-sara')),
        onReceiveParcelPressed: () => context.push(DeskRoutes.newParcel),
        onFoundSomethingPressed: () => context.push(DeskRoutes.foundItem),
      ),
    );
  }
}

class DeskIdentityScreen extends StatelessWidget {
  const DeskIdentityScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.deskMatchCheckId.tr()),
      body: DeskIdentityBody(
        letter: LocaleKeys.deskSampleHalaLetter.tr(),
        name: LocaleKeys.deskSampleHalaName.tr(),
        line: LocaleKeys.deskSampleHalaLine.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.idCard,
            label: LocaleKeys.deskIdentityNationalId.tr(),
            value: LocaleKeys.deskIdentityEndsWith
                .tr(namedArgs: {'digits': ltrIsolate('4417')}),
          ),
          AppInfoLineData(
            icon: AppIcons.calendar,
            label: LocaleKeys.deskIdentityBirthYear.tr(),
            value: ltrIsolate('1988'),
          ),
        ],
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.deskIdentityHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.deskIdentityNoMatch.tr(),
          icon: AppIcons.x,
          onPressed: () => context.pop(),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskIdentityHandOver.tr(),
          icon: AppIcons.check,
          onPressed: () => context.go(DeskRoutes.lost),
        ),
      ),
    );
  }
}

class DeskLostScreen extends StatelessWidget {
  const DeskLostScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.deskLostFilterStored.tr(),
        LocaleKeys.deskLostFilterHandedOver.tr(),
      ];

  List<DeskLostItemEntity> get _items => [
        DeskLostItemEntity(
          id: 'blue-bag',
          icon: AppIcons.backpack,
          title: LocaleKeys.deskSampleBlueBag.tr(),
          line: LocaleKeys.deskSampleBlueBagLine.tr(),
          foundWhen: LocaleKeys.deskSampleYesterday.tr(),
        ),
        DeskLostItemEntity(
          id: 'car-keys',
          icon: AppIcons.keyRound,
          title: LocaleKeys.deskSampleCarKeys.tr(),
          line: LocaleKeys.deskSampleCarKeysLine.tr(),
          foundWhen: LocaleKeys.deskSampleSunday.tr(),
        ),
        DeskLostItemEntity(
          id: 'black-phone',
          icon: AppIcons.smartphone,
          title: LocaleKeys.deskSampleBlackPhone.tr(),
          line: LocaleKeys.deskSampleBlackPhoneLine.tr(),
          foundWhen: LocaleKeys.commonToday.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: DeskLostBody(
        requestTitle: LocaleKeys.deskSampleRequestTitle.tr(),
        requestLine: LocaleKeys.deskSampleRequestLine.tr(),
        filters: _filters,
        items: _items,
        onMatchPressed: () => context.push(DeskRoutes.match('hala-blue-bag')),
      ),
    );
  }
}

class DeskMatchScreen extends StatelessWidget {
  const DeskMatchScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.deskLostMatch.tr()),
      body: DeskMatchBody(
        residentName: LocaleKeys.deskSampleHalaName.tr(),
        description: LocaleKeys.deskSampleHalaDescription.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.house,
            label: LocaleKeys.deskParcelUnit.tr(),
            value: LocaleKeys.deskSampleVilla33.tr(),
          ),
        ],
        storedItem: DeskLostItemEntity(
          id: 'blue-bag',
          icon: AppIcons.backpack,
          title: LocaleKeys.deskSampleBlueBag.tr(),
          line: LocaleKeys.deskSampleBlueBagFoundLine.tr(),
          foundWhen: LocaleKeys.deskSampleYesterday.tr(),
        ),
        onStoredItemPressed: () {},
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.deskMatchHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.deskMatchNotIt.tr(),
          icon: AppIcons.x,
          onPressed: () => context.pop(),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskMatchCheckId.tr(),
          icon: AppIcons.idCard,
          onPressed: () => context.push(DeskRoutes.identity(requestId)),
        ),
      ),
    );
  }
}

class DeskMoreScreen extends StatelessWidget {
  const DeskMoreScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.logOut,
      title: LocaleKeys.commonSignOutTitle.tr(),
      message: LocaleKeys.commonSignOutLine.tr(),
      confirmLabel: LocaleKeys.commonSignOut.tr(),
      confirmIcon: AppIcons.logOut,
    );
    if (isConfirmed && context.mounted) {
      await StaffEntryNavigation.signOutAndLeave(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      body: DeskMoreBody(onSignOutPressed: () => _signOut(context)),
    );
  }
}

class DeskNewParcelScreen extends StatelessWidget {
  const DeskNewParcelScreen({super.key});

  List<String> get _carriers => [
        LocaleKeys.deskSampleAramex.tr(),
        LocaleKeys.deskSampleBosta.tr(),
        LocaleKeys.deskSampleAmazon.tr(),
        LocaleKeys.deskSampleOther.tr(),
      ];

  List<AppChoiceData> get _deliveryOptions => [
        AppChoiceData(
          icon: AppIcons.truck,
          title: LocaleKeys.deskNewParcelByCourier.tr(),
          line: LocaleKeys.deskNewParcelByCourierLine
              .tr(namedArgs: {'name': LocaleKeys.deskSampleCourierName.tr()}),
        ),
        AppChoiceData(
          icon: AppIcons.store,
          title: LocaleKeys.deskNewParcelPickup.tr(),
          line: LocaleKeys.deskNewParcelPickupLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.bike,
          title: LocaleKeys.deskNewParcelByDriver.tr(),
          line: LocaleKeys.deskNewParcelByDriverLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.deskHomeReceiveParcel.tr()),
      body: DeskNewParcelBody(
        initialResident: LocaleKeys.deskSampleSaraUnit.tr(),
        carriers: _carriers,
        initialCarrierIndex: 1,
        deliveryOptions: _deliveryOptions,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.deskNewParcelHint
            .tr(namedArgs: {'name': LocaleKeys.deskSampleSaraName.tr()}),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskNewParcelSubmit.tr(),
          icon: AppIcons.packageCheck,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class DeskParcelScreen extends StatelessWidget {
  const DeskParcelScreen({super.key, required this.parcelId});

  final String parcelId;

  @override
  Widget build(BuildContext context) {
    final residentName = LocaleKeys.deskSampleSaraName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.deskParcelTitle.tr()),
      body: DeskParcelBody(
        waitingSince: LocaleKeys.deskParcelWaitingSince
            .tr(namedArgs: {'time': LocaleKeys.deskSampleTwoDaysAgo.tr()}),
        title: LocaleKeys.deskSampleParcelTitle.tr(),
        facts: [
          AppInfoLineData(
            icon: AppIcons.house,
            label: LocaleKeys.deskParcelUnit.tr(),
            value: LocaleKeys.deskSampleFlat4a.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.truck,
            label: LocaleKeys.deskParcelDelivery.tr(),
            value: LocaleKeys.deskParcelDeliveryStaff.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.phoneMissed,
            label: LocaleKeys.deskParcelCall.tr(),
            value: LocaleKeys.deskParcelNoAnswerTwice.tr(),
          ),
        ],
        residentLetter: LocaleKeys.deskSampleSaraLetter.tr(),
        residentName: residentName,
        residentLine: LocaleKeys.deskSampleSaraLine.tr(),
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.deskParcelHint.tr(namedArgs: {'name': residentName}),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskParcelDeliver.tr(),
          icon: AppIcons.packageCheck,
          onPressed: () => context.pop(),
        ),
      ),
    );
  }
}

class DeskParcelsScreen extends StatelessWidget {
  const DeskParcelsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.deskParcelsFilterWaiting.tr(),
        LocaleKeys.deskParcelsFilterOnTheWay.tr(),
        LocaleKeys.deskParcelsFilterDelivered.tr(),
      ];

  List<DeskParcelEntity> get _parcels => [
        DeskParcelEntity(
          id: 'bosta-sara',
          residentName: LocaleKeys.deskSampleSaraName.tr(),
          carrier: LocaleKeys.deskSampleBosta.tr(),
          unit: LocaleKeys.deskSampleFlat4a.tr(),
          receivedAgo: LocaleKeys.deskSampleTwoDaysAgo.tr(),
        ),
        DeskParcelEntity(
          id: 'amazon-omar',
          residentName: LocaleKeys.deskSampleOmarName.tr(),
          carrier: LocaleKeys.deskSampleAmazon.tr(),
          unit: LocaleKeys.deskSampleVilla27.tr(),
          receivedAgo: LocaleKeys.deskSampleAnHourAgo.tr(),
        ),
        DeskParcelEntity(
          id: 'aramex-mona',
          residentName: LocaleKeys.deskSampleMonaName.tr(),
          carrier: LocaleKeys.deskSampleAramex.tr(),
          unit: LocaleKeys.deskSampleFlat8a.tr(),
          receivedAgo: LocaleKeys.deskSampleThreeHoursAgo.tr(),
        ),
        DeskParcelEntity(
          id: 'noon-karim',
          residentName: LocaleKeys.deskSampleKarimName.tr(),
          carrier: LocaleKeys.deskSampleNoon.tr(),
          unit: LocaleKeys.deskSampleFlat5b.tr(),
          receivedAgo: LocaleKeys.deskSampleTwentyMinutesAgo.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: DeskParcelsBody(
        filters: _filters,
        parcels: _parcels,
        onParcelPressed: (parcel) => context.push(DeskRoutes.parcel(parcel.id)),
      ),
    );
  }
}

class StaffDeskIdentityScreen extends StatefulWidget {
  const StaffDeskIdentityScreen({super.key, this.foundItem});

  final DeskFoundItemRowEntity? foundItem;

  @override
  State<StaffDeskIdentityScreen> createState() =>
      _StaffDeskIdentityScreenState();
}

class _StaffDeskIdentityScreenState extends State<StaffDeskIdentityScreen> {
  final TextEditingController _residentController = TextEditingController();
  final TextEditingController _last4Controller = TextEditingController();
  final TextEditingController _birthYearController = TextEditingController();
  int? _profileId;
  bool? _isMatched;

  @override
  void dispose() {
    _residentController.dispose();
    _last4Controller.dispose();
    _birthYearController.dispose();
    super.dispose();
  }

  Future<void> _pickResident() async {
    final unitId = widget.foundItem?.reportUnitId;
    if (unitId != null) {
      final result = await serviceLocator<GetDeskUnitHousehold>()(unitId);
      if (!mounted) return;
      final members = result.getOrElse((_) => const []);
      if (members.isNotEmpty) {
        showAppFloatingSheet<void>(
          context,
          builder: (sheetContext) => StaffDeskHouseholdSheetWidget(
            members: members,
            onMemberPicked: (member) {
              Navigator.pop(sheetContext);
              setState(() {
                _profileId = member.profileId;
                _isMatched = null;
                _residentController.text = member.name;
              });
            },
          ),
        );
        return;
      }
      result.match(context.showFailureMessage, (_) {});
    }
    if (!mounted) return;
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GateResidentPickerSheetWidget(
        onPicked: (match) {
          Navigator.pop(sheetContext);
          setState(() {
            _profileId = match.profileId;
            _isMatched = null;
            _residentController.text =
                [match.name, match.unitName].whereType<String>().join('، ');
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final foundItem = widget.foundItem;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.deskBackendIdentityCheck.tr()),
        body: StaffDeskIdentityBody(
          residentController: _residentController,
          last4Controller: _last4Controller,
          birthYearController: _birthYearController,
          onPickResidentPressed: _pickResident,
          isMatched: _isMatched,
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.deskIdentityHint.tr(),
          secondary: foundItem != null && _isMatched == true
              ? AppSecondaryButton(
                  label: LocaleKeys.deskIdentityNoMatch.tr(),
                  icon: AppIcons.x,
                  onPressed: () => context.pop(),
                )
              : null,
          primary: foundItem != null && _isMatched == true
              ? AppPrimaryButton(
                  label: LocaleKeys.deskIdentityHandOver.tr(),
                  icon: AppIcons.check,
                  isLoading: isBusy,
                  onPressed: () {
                    final profileId = _profileId;
                    final last4 = _last4Controller.text.trim();
                    final birthYear =
                        int.tryParse(_birthYearController.text.trim());
                    if (profileId == null || birthYear == null) return;
                    send(
                      () => serviceLocator<HandOverFoundItem>()(
                        HandOverFoundItemParams(
                          foundItemId: foundItem.id,
                          toProfileId: profileId,
                          last4: last4,
                          birthYear: birthYear,
                        ),
                      ),
                      onSuccess: (_) {
                        context.showAppMessage(
                            LocaleKeys.deskBackendHandOverDone.tr());
                        context.go(DeskRoutes.lost);
                      },
                    );
                  },
                )
              : AppPrimaryButton(
                  label: LocaleKeys.deskBackendIdentityVerifyButton.tr(),
                  icon: AppIcons.shieldCheck,
                  isLoading: isBusy,
                  onPressed: () {
                    final profileId = _profileId;
                    final last4 = _last4Controller.text.trim();
                    final birthYear =
                        int.tryParse(_birthYearController.text.trim());
                    if (profileId == null ||
                        profileId == 0 ||
                        last4.length != 4 ||
                        birthYear == null) {
                      context.showAppMessage(
                          LocaleKeys.deskBackendIdentityFillRequired.tr());
                      return;
                    }
                    send<bool>(
                      () => serviceLocator<VerifyIdentityHint>()(
                        VerifyIdentityHintParams(
                          profileId: profileId,
                          last4: last4,
                          birthYear: birthYear,
                        ),
                      ),
                      onSuccess: (matched) {
                        setState(() => _isMatched = matched);
                        context.showAppMessage(matched
                            ? LocaleKeys.deskBackendIdentityMatched.tr()
                            : LocaleKeys.deskBackendIdentityNotMatched.tr());
                      },
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class StaffDeskMatchScreen extends StatelessWidget {
  const StaffDeskMatchScreen({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  @override
  Widget build(BuildContext context) {
    final unitText = item.reportUnitId == null
        ? ''
        : LocaleKeys.deskBackendUnit
            .tr(namedArgs: {'id': '${item.reportUnitId}'});
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.deskLostMatch.tr()),
      body: DeskMatchBody(
        residentName:
            unitText.isNotEmpty ? unitText : LocaleKeys.deskLostMatch.tr(),
        description: item.reportDescription ?? item.description ?? item.what,
        facts: [
          if (unitText.isNotEmpty)
            AppInfoLineData(
              icon: AppIcons.house,
              label: LocaleKeys.deskParcelUnit.tr(),
              value: unitText,
            ),
          if (item.storagePlace case final place? when place.isNotEmpty)
            AppInfoLineData(
              icon: AppIcons.archive,
              label: LocaleKeys.deskFoundItemWhereKept.tr(),
              value: place,
            ),
        ],
        storedItem: DeskLostItemEntity(
          id: item.id,
          icon: AppIcons.archive,
          title: item.what,
          line: [item.description, item.storagePlace]
              .whereType<String>()
              .where((part) => part.isNotEmpty)
              .join(' · '),
          foundWhen: LocaleKeys.deskBackendHasMatch.tr(),
        ),
        onStoredItemPressed: () {},
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.deskMatchHint.tr(),
        secondary: AppSecondaryButton(
          label: LocaleKeys.deskMatchNotIt.tr(),
          icon: AppIcons.x,
          onPressed: () => context.pop(),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskMatchCheckId.tr(),
          icon: AppIcons.idCard,
          onPressed: () => context.push(
            DeskRoutes.identity(item.lostReportId ?? item.id),
            extra: item,
          ),
        ),
      ),
    );
  }
}

/// «استلام طرد» with a backend: pick the resident (`search_residents`),
/// the carrier and how it is delivered, then `receive_parcel`.
class StaffDeskNewParcelScreen extends StatefulWidget {
  const StaffDeskNewParcelScreen({super.key});

  @override
  State<StaffDeskNewParcelScreen> createState() =>
      _StaffDeskNewParcelScreenState();
}

class _StaffDeskNewParcelScreenState extends State<StaffDeskNewParcelScreen> {
  static const List<String> _carrierCodes = [
    'aramex',
    'bosta',
    'amazon',
    'other'
  ];
  static const List<String> _deliveryWays = ['staff', 'pickup', 'courier'];

  final TextEditingController _residentController = TextEditingController();
  GateResidentMatchEntity? _resident;
  int _carrierIndex = 1;
  int _deliveryIndex = 0;

  @override
  void dispose() {
    _residentController.dispose();
    super.dispose();
  }

  void _pickResident() {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => GateResidentPickerSheetWidget(
        onPicked: (match) {
          Navigator.pop(sheetContext);
          setState(() {
            _resident = match;
            _residentController.text =
                [match.name, match.unitName].whereType<String>().join('، ');
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.deskHomeReceiveParcel.tr()),
        body: DeskNewParcelBody(
          initialResident: '',
          residentController: _residentController,
          onResidentFieldTapped: _pickResident,
          carriers: [
            LocaleKeys.deskSampleAramex.tr(),
            LocaleKeys.deskSampleBosta.tr(),
            LocaleKeys.deskSampleAmazon.tr(),
            LocaleKeys.deskSampleOther.tr(),
          ],
          initialCarrierIndex: _carrierIndex,
          onCarrierChanged: (index) => _carrierIndex = index,
          deliveryOptions: [
            AppChoiceData(
              icon: AppIcons.truck,
              title: LocaleKeys.deskNewParcelByCourier.tr(),
              line: LocaleKeys.deskNewParcelByCourierLine.tr(
                  namedArgs: {'name': LocaleKeys.deskBackendDeliveryTech.tr()}),
            ),
            AppChoiceData(
              icon: AppIcons.store,
              title: LocaleKeys.deskNewParcelPickup.tr(),
              line: LocaleKeys.deskNewParcelPickupLine.tr(),
            ),
            AppChoiceData(
              icon: AppIcons.bike,
              title: LocaleKeys.deskNewParcelByDriver.tr(),
              line: LocaleKeys.deskNewParcelByDriverLine.tr(),
            ),
          ],
          onDeliveryChanged: (index) => _deliveryIndex = index,
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.deskNewParcelHint
              .tr(namedArgs: {'name': _resident?.name ?? ''}),
          primary: AppPrimaryButton(
            label: LocaleKeys.deskNewParcelSubmit.tr(),
            icon: AppIcons.packageCheck,
            isLoading: isBusy,
            onPressed: () {
              final resident = _resident;
              if (resident == null) {
                context
                    .showAppMessage(LocaleKeys.deskBackendChooseResident.tr());
                return;
              }
              send(
                () => serviceLocator<ReceiveParcel>()(ReceiveParcelParams(
                  unitId: resident.unitId,
                  residentProfileId:
                      resident.profileId == 0 ? null : resident.profileId,
                  carrier: _carrierCodes[_carrierIndex],
                  deliveryWay: _deliveryWays[_deliveryIndex],
                )),
                onSuccess: (_) {
                  context.showAppMessage(LocaleKeys.deskBackendReceived.tr());
                  context.pop();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Texts shared by the desk screens with a backend.
abstract final class _DeskTexts {
  /// The server sends the unit id only (see the backend requests doc).
  static String unit(int unitId) =>
      LocaleKeys.deskBackendUnit.tr(namedArgs: {'id': '$unitId'});

  static String carrier(String code) => switch (code) {
        'amazon' => LocaleKeys.deskSampleAmazon.tr(),
        'aramex' => LocaleKeys.deskSampleAramex.tr(),
        'bosta' => LocaleKeys.deskSampleBosta.tr(),
        'noon' => LocaleKeys.deskSampleNoon.tr(),
        'dhl' => 'DHL',
        _ => LocaleKeys.deskSampleOther.tr(),
      };

  static String deliveryWay(String code) => switch (code) {
        'staff' => LocaleKeys.deskParcelDeliveryStaff.tr(),
        'courier' => LocaleKeys.deskBackendDeliveryCourier.tr(),
        _ => LocaleKeys.deskBackendDeliveryPickup.tr(),
      };

  /// «منذ ساعتين», «منذ 3 أيام»…
  static String waited(Duration? waitingFor) {
    if (waitingFor == null) return '';
    if (waitingFor.inDays > 0) {
      return LocaleKeys.deskBackendWaitedDays
          .tr(namedArgs: {'count': '${waitingFor.inDays}'});
    }
    if (waitingFor.inHours > 0) {
      return LocaleKeys.deskBackendWaitedHours
          .tr(namedArgs: {'count': '${waitingFor.inHours}'});
    }
    return LocaleKeys.deskBackendWaitedMinutes
        .tr(namedArgs: {'count': '${waitingFor.inMinutes}'});
  }
}

/// The desk home with a backend: `desk_home` and `lost_items`.
class StaffDeskHomeScreen extends StatelessWidget {
  const StaffDeskHomeScreen({super.key});

  static ResultFuture<(DeskHomeSummaryEntity, int)> _load() =>
      StaffCompound.run((compoundId) async {
        final home = await serviceLocator<GetDeskHome>()(compoundId);
        final items = await serviceLocator<GetStoredFoundItems>()(compoundId);
        return home.flatMap(
          (summary) => items.map((stored) => (summary, stored.length)),
        );
      });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<(DeskHomeSummaryEntity, int)>(
      load: _load,
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, data, reload) {
        final (summary, storedCount) = data;
        final stuckId = summary.longestWaitingParcelId;
        return AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: DeskHomeBody(
            staffName: StaffCompound.nameOr(
              LocaleKeys.deskHomeRoleTitle.tr(),
              languageCode: context.locale.languageCode,
            ),
            roleLine: LocaleKeys.commonRoleLine.tr(namedArgs: {
              'role': LocaleKeys.deskHomeRoleTitle.tr(),
              'post': LocaleKeys.rolesDeskPost.tr(),
            }),
            waitingParcelsCount: summary.waitingCount,
            storedItemsCount: storedCount,
            stuckTitle:
                stuckId == null ? null : LocaleKeys.deskBackendStuckTitle.tr(),
            stuckLine:
                stuckId == null ? null : LocaleKeys.deskBackendStuckLine.tr(),
            stuckSince: '',
            onWaitingParcelsPressed: () => context.go(DeskRoutes.parcels),
            onStoredItemsPressed: () => context.go(DeskRoutes.lost),
            onViewParcelPressed: () => context.go(DeskRoutes.parcels),
            onReceiveParcelPressed: () => context.push(DeskRoutes.newParcel),
            onFoundSomethingPressed: () => context.push(DeskRoutes.foundItem),
          ),
        );
      },
    );
  }
}

/// «الطرود» with a backend: `parcels_list` per state.
class StaffDeskParcelsScreen extends StatefulWidget {
  const StaffDeskParcelsScreen({super.key});

  @override
  State<StaffDeskParcelsScreen> createState() => _StaffDeskParcelsScreenState();
}

class _StaffDeskParcelsScreenState extends State<StaffDeskParcelsScreen> {
  DeskParcelStatus _status = DeskParcelStatus.waiting;

  @override
  Widget build(BuildContext context) {
    final status = _status;
    return AppLoadView<List<DeskParcelRowEntity>>(
      key: ValueKey(status),
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetParcels>()(
            GetParcelsParams(compoundId: compoundId, status: status)),
      ),
      hasTabBar: true,
      builder: (context, rows, reload) => AppScaffold(
        hasTabBar: true,
        body: DeskParcelsBody(
          filters: [
            LocaleKeys.deskParcelsFilterWaiting.tr(),
            LocaleKeys.deskParcelsFilterOnTheWay.tr(),
            LocaleKeys.deskParcelsFilterDelivered.tr(),
          ],
          emptyLine: LocaleKeys.deskBackendNoParcels.tr(),
          onFilterChanged: (index) =>
              setState(() => _status = DeskParcelStatus.values[index]),
          parcels: [
            for (final row in rows)
              DeskParcelEntity(
                id: row.id,
                residentName: _DeskTexts.unit(row.unitId),
                carrier: _DeskTexts.carrier(row.carrier),
                unit: _DeskTexts.deliveryWay(row.deliveryWay),
                receivedAgo: _DeskTexts.waited(row.waitingFor),
              ),
          ],
          onParcelPressed: (parcel) => context.push(
            DeskRoutes.parcel(parcel.id),
            extra: rows.firstWhere((row) => row.id == parcel.id),
          ),
        ),
      ),
    );
  }
}

/// One parcel with a backend: its facts and «اتصلت بالساكن»
/// (`parcel_call_attempt`). Handing it over needs the resident's profile,
/// which `parcels_list` does not return yet.
class StaffDeskParcelScreen extends StatelessWidget {
  const StaffDeskParcelScreen({super.key, required this.parcel});

  final DeskParcelRowEntity parcel;

  @override
  Widget build(BuildContext context) {
    final unit = _DeskTexts.unit(parcel.unitId);
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.deskParcelTitle.tr()),
        body: DeskParcelBody(
          waitingSince: LocaleKeys.deskParcelWaitingSince
              .tr(namedArgs: {'time': _DeskTexts.waited(parcel.waitingFor)}),
          title: _DeskTexts.carrier(parcel.carrier),
          facts: [
            AppInfoLineData(
              icon: AppIcons.house,
              label: LocaleKeys.deskParcelUnit.tr(),
              value: unit,
            ),
            AppInfoLineData(
              icon: AppIcons.truck,
              label: LocaleKeys.deskParcelDelivery.tr(),
              value: _DeskTexts.deliveryWay(parcel.deliveryWay),
            ),
            AppInfoLineData(
              icon: AppIcons.phoneMissed,
              label: LocaleKeys.deskParcelCall.tr(),
              value: LocaleKeys.deskBackendCallAttempts
                  .tr(namedArgs: {'count': '${parcel.callAttempts}'}),
            ),
          ],
          residentLetter: '#',
          residentName: unit,
          residentLine: '',
        ),
        pinned: AppPinnedActions(
          secondary: parcel.deliveryWay == 'pickup'
              ? AppSecondaryButton(
                  label: LocaleKeys.deskBackendLogCall.tr(),
                  icon: AppIcons.phone,
                  onPressed: isBusy
                      ? null
                      : () => send(
                            () => serviceLocator<LogParcelCallAttempt>()(
                                parcel.id),
                            onSuccess: (_) {
                              context.showAppMessage(
                                  LocaleKeys.deskBackendCallLogged.tr());
                              context.pop();
                            },
                          ),
                )
              : null,
          primary: parcel.deliveryWay == 'pickup'
              ? AppPrimaryButton(
                  label: LocaleKeys.deskBackendDeliverToResident.tr(),
                  icon: AppIcons.packageCheck,
                  isLoading: isBusy,
                  onPressed: () async {
                    final result = await serviceLocator<GetDeskUnitHousehold>()(
                        parcel.unitId);
                    if (!context.mounted) return;
                    result.match(
                      context.showFailureMessage,
                      (members) {
                        if (members.isEmpty) {
                          context.showAppMessage(
                              LocaleKeys.deskBackendNoHouseholdMembers.tr());
                          return;
                        }
                        showAppFloatingSheet<void>(
                          context,
                          builder: (sheetContext) =>
                              StaffDeskHouseholdSheetWidget(
                            members: members,
                            onMemberPicked: (member) {
                              Navigator.pop(sheetContext);
                              send(
                                () => serviceLocator<DeliverParcel>()(
                                  DeliverParcelParams(
                                    parcelId: parcel.id,
                                    toProfileId: member.profileId,
                                  ),
                                ),
                                onSuccess: (_) {
                                  context.showAppMessage(LocaleKeys
                                      .deskBackendParcelDelivered
                                      .tr());
                                  context.go(DeskRoutes.parcels);
                                },
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                )
              : AppPrimaryButton(
                  label: LocaleKeys.deskBackendLogCall.tr(),
                  icon: AppIcons.phone,
                  isLoading: isBusy,
                  onPressed: () => send(
                    () => serviceLocator<LogParcelCallAttempt>()(parcel.id),
                    onSuccess: (_) {
                      context.showAppMessage(
                          LocaleKeys.deskBackendCallLogged.tr());
                      context.pop();
                    },
                  ),
                ),
        ),
      ),
    );
  }
}

/// «المفقودات» with a backend: the stored found items (`lost_items`).
class StaffDeskLostScreen extends StatelessWidget {
  const StaffDeskLostScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<DeskFoundItemRowEntity>>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetStoredFoundItems>()(compoundId)),
      hasTabBar: true,
      builder: (context, items, reload) {
        final matchedItems = items.where((item) => item.hasMatch).toList();
        return AppScaffold(
          hasTabBar: true,
          body: DeskLostBody(
            requestTitle: LocaleKeys.deskBackendMatchesTitle
                .tr(namedArgs: {'count': '${matchedItems.length}'}),
            requestLine: LocaleKeys.deskBackendMatchesLine.tr(),
            onMatchPressed: () {
              final firstMatched = matchedItems.firstOrNull;
              if (firstMatched != null) {
                context.push(
                  DeskRoutes.match(
                      firstMatched.lostReportId ?? firstMatched.id),
                  extra: firstMatched,
                );
              } else {
                context.push(DeskRoutes.verifyIdentity);
              }
            },
            onItemPressed: (entity) {
              final item = items.firstWhere((row) => row.id == entity.id);
              if (item.hasMatch) {
                context.push(
                  DeskRoutes.match(item.lostReportId ?? item.id),
                  extra: item,
                );
              }
            },
            filters: [LocaleKeys.deskLostFilterStored.tr()],
            items: [
              for (final item in items)
                DeskLostItemEntity(
                  id: item.id,
                  icon: AppIcons.archive,
                  title: item.what,
                  line: [item.description, item.storagePlace]
                      .whereType<String>()
                      .where((part) => part.isNotEmpty)
                      .join(' · '),
                  foundWhen:
                      item.hasMatch ? LocaleKeys.deskBackendHasMatch.tr() : '',
                ),
            ],
          ),
        );
      },
    );
  }
}

/// «لقيت حاجة» with a backend: `register_found_item`.
class StaffDeskFoundItemScreen extends StatefulWidget {
  const StaffDeskFoundItemScreen({super.key});

  @override
  State<StaffDeskFoundItemScreen> createState() =>
      _StaffDeskFoundItemScreenState();
}

class _StaffDeskFoundItemScreenState extends State<StaffDeskFoundItemScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _placeController = TextEditingController();
  int _kindIndex = 0;
  int _storageIndex = 0;

  List<String> get _kinds => [
        LocaleKeys.deskFoundItemBag.tr(),
        LocaleKeys.deskFoundItemKeys.tr(),
        LocaleKeys.deskFoundItemPhone.tr(),
        LocaleKeys.deskFoundItemWallet.tr(),
        LocaleKeys.deskSampleOther.tr(),
      ];

  List<String> get _storagePlaces => [
        LocaleKeys.deskFoundItemDrawer1.tr(),
        LocaleKeys.deskFoundItemDrawer2.tr(),
        LocaleKeys.deskFoundItemSafe.tr(),
      ];

  @override
  void dispose() {
    _descriptionController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kinds = _kinds;
    final storagePlaces = _storagePlaces;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.deskHomeFoundSomething.tr()),
        body: DeskFoundItemBody(
          kinds: kinds,
          initialKindIndex: _kindIndex,
          initialDescription: '',
          initialPlace: '',
          storagePlaces: storagePlaces,
          initialStorageIndex: _storageIndex,
          onKindChanged: (index) => _kindIndex = index,
          onStorageChanged: (index) => _storageIndex = index,
          descriptionController: _descriptionController,
          placeController: _placeController,
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.deskFoundItemHint.tr(),
          primary: AppPrimaryButton(
            label: LocaleKeys.deskFoundItemSave.tr(),
            icon: AppIcons.archive,
            isLoading: isBusy,
            onPressed: () {
              if (_placeController.text.trim().isEmpty) {
                context
                    .showAppMessage(LocaleKeys.deskBackendPlaceRequired.tr());
                return;
              }
              send(
                () => StaffCompound.run(
                  (compoundId) => serviceLocator<RegisterFoundItem>()(
                    RegisterFoundItemParams(
                      compoundId: compoundId,
                      what: kinds[_kindIndex],
                      description: _descriptionController.text,
                      foundAtPlace: _placeController.text,
                      storagePlace: storagePlaces[_storageIndex],
                    ),
                  ),
                ),
                onSuccess: (_) {
                  context.showAppMessage(LocaleKeys.deskBackendItemSaved.tr());
                  context.pop();
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
