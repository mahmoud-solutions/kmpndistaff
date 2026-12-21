import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/errors/failure_message.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/call_contact.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/helpers/pick_photo.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/location/location_choice.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/network/storage_files.dart';
import 'package:kmpndi_staff/core/presentation/selection_cubit.dart';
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
import 'package:kmpndi_staff/core/widgets/app_confirm_sheet_content.dart';
import 'package:kmpndi_staff/core/widgets/app_dark_info_card.dart';
import 'package:kmpndi_staff/core/widgets/app_empty_state.dart';
import 'package:kmpndi_staff/core/widgets/app_filter_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_floating_sheet_frame.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_info_list.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_memory_photo_viewer_screen.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_photo_viewer_screen.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_pressable.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_round_icon_button.dart';
import 'package:kmpndi_staff/core/widgets/app_row_time_trailing.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_chip_wrap.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_selection_card_list.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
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
      () => DeskRemoteDataSourceImpl(
          serviceLocator<RpcClient>(), serviceLocator<StorageFiles>()),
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
        () => PostFoundItemUseCase(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => GetLostReportsForItemUseCase(serviceLocator<DeskRepository>()))
    ..registerLazySingleton(
        () => PutFoundItemHandedOverUseCase(serviceLocator<DeskRepository>()))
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

/// A row of `parcels_list`.
class DeskParcelRowEntity extends Equatable {
  const DeskParcelRowEntity({
    required this.id,
    required this.unitId,
    required this.carrier,
    required this.deliveryWay,
    this.waitingFor,
    this.callAttempts = 0,
    this.unitName,
    this.residentName,
    this.residentPhone,
    this.deliveredToName,
    this.status = 'waiting',
  });

  final String id;
  final int unitId;
  final String status;

  bool get isDelivered => status == 'delivered';
  final String? unitName;
  final String? residentName;
  final String? residentPhone;
  final String? deliveredToName;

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
    this.foundAtPlace,
    this.foundAt,
    this.reportUnitName,
    this.reporterName,
    this.reporterPhone,
    this.photoPath,
  });

  final String? foundAtPlace;
  final DateTime? foundAt;
  final String? reportUnitName;
  final String? reporterName;
  final String? reporterPhone;
  final String? photoPath;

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

class DeskLostReportEntity {
  const DeskLostReportEntity({
    required this.id,
    required this.what,
    required this.isLikelyMatch,
    this.description,
    this.lostOn,
    this.lostAround,
    this.reporterProfileId,
    this.reporterName,
    this.reporterPhone,
    this.unitName,
  });

  final String id;
  final String what;
  final bool isLikelyMatch;
  final String? description;
  final DateTime? lostOn;
  final String? lostAround;
  final int? reporterProfileId;
  final String? reporterName;
  final String? reporterPhone;
  final String? unitName;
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
  ResultVoid postFoundItem(
      {required int compoundId,
      required String what,
      required String description,
      required String foundAtPlace,
      required String storagePlace,
      Uint8List? photoBytes});

  ResultFuture<List<DeskLostReportEntity>> getLostReportsForItem(
      String foundItemId);

  ResultVoid putFoundItemHandedOver(
      {required String foundItemId, required String lostReportId});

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

class GetLostReportsForItemUseCase
    extends UseCase<List<DeskLostReportEntity>, String> {
  const GetLostReportsForItemUseCase(this.deskRepository);

  final DeskRepository deskRepository;

  @override
  ResultFuture<List<DeskLostReportEntity>> call(String foundItemId) =>
      deskRepository.getLostReportsForItem(foundItemId);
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

/// parcel_call_attempt: the resident was called.
class LogParcelCallAttempt extends UseCase<void, String> {
  const LogParcelCallAttempt(this._repository);

  final DeskRepository _repository;

  @override
  ResultVoid call(String params) => _repository.logCallAttempt(params);
}

class PostFoundItemParams {
  const PostFoundItemParams({
    required this.compoundId,
    required this.what,
    required this.description,
    required this.foundAtPlace,
    required this.storagePlace,
    this.photoBytes,
  });

  final int compoundId;
  final String what;
  final String description;
  final String foundAtPlace;
  final String storagePlace;
  final Uint8List? photoBytes;
}

class PostFoundItemUseCase extends UseCase<void, PostFoundItemParams> {
  const PostFoundItemUseCase(this.deskRepository);

  final DeskRepository deskRepository;

  @override
  ResultVoid call(PostFoundItemParams params) => deskRepository.postFoundItem(
        compoundId: params.compoundId,
        what: params.what,
        description: params.description,
        foundAtPlace: params.foundAtPlace,
        storagePlace: params.storagePlace,
        photoBytes: params.photoBytes,
      );
}

class PutFoundItemHandedOverParams {
  const PutFoundItemHandedOverParams({
    required this.foundItemId,
    required this.lostReportId,
  });

  final String foundItemId;
  final String lostReportId;
}

class PutFoundItemHandedOverUseCase
    extends UseCase<void, PutFoundItemHandedOverParams> {
  const PutFoundItemHandedOverUseCase(this.deskRepository);

  final DeskRepository deskRepository;

  @override
  ResultVoid call(PutFoundItemHandedOverParams params) =>
      deskRepository.putFoundItemHandedOver(
        foundItemId: params.foundItemId,
        lostReportId: params.lostReportId,
      );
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

  Future<void> postFoundItem(
      {required int compoundId,
      required String what,
      required String description,
      required String foundAtPlace,
      required String storagePlace,
      Uint8List? photoBytes});

  Future<List<DeskLostReportEntity>> getLostReportsForItem(
      String foundItemId);

  Future<void> putFoundItemHandedOver(
      {required String foundItemId, required String lostReportId});

  Future<void> deliverParcel(
      {required String parcelId, required int toProfileId});

  Future<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId);
}

/// Section W4-05 of the API guide (the front desk).
class DeskRemoteDataSourceImpl implements DeskRemoteDataSource {
  DeskRemoteDataSourceImpl(this._rpc, this._storage);

  final RpcClient _rpc;
  final StorageFiles _storage;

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
          unitName: row.readStringOrNull('unit_name'),
          residentName: row.readStringOrNull('resident_name'),
          residentPhone: row.readStringOrNull('resident_phone'),
          deliveredToName: row.readStringOrNull('delivered_to_name'),
          status: row.readStringOrDefault('status', 'waiting'),
        ),
    ];
  }

  @override
  Future<void> logCallAttempt(String parcelId) =>
      _rpc.callRpcFunction('parcel_call_attempt', {'p_parcel_id': parcelId});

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
          foundAtPlace: row.readStringOrNull('found_at_place'),
          foundAt: row.readLocalDateTimeOrNull('found_at'),
          reportUnitName: row.readStringOrNull('unit_name'),
          reporterName: row.readStringOrNull('reporter_name'),
          reporterPhone: row.readStringOrNull('reporter_phone'),
          photoPath: row.readStringOrNull('photo_path'),
        ),
    ];
  }

  @override
  Future<void> postFoundItem({
    required int compoundId,
    required String what,
    required String description,
    required String foundAtPlace,
    required String storagePlace,
    Uint8List? photoBytes,
  }) async {
    final foundItemId = _newId();
    final photoPath = photoBytes == null
        ? null
        : await _storage.upload(
            bucket: StorageFiles.foundItems,
            path: getFoundItemPhotoPath(
                compoundId: compoundId,
                foundItemId: foundItemId,
                fileId: const Uuid().v4()),
            bytes: photoBytes,
            contentType: 'image/jpeg',
          );
    await _rpc.callRpcFunctionKeepingNulls('register_found_item', {
      'p_id': foundItemId,
      'p_compound_id': compoundId,
      'p_what': what.trim(),
      'p_description': description.trim(),
      'p_found_at_place': foundAtPlace.trim(),
      'p_storage_place': storagePlace.trim(),
      'p_photo_path': photoPath,
    });
  }

  @override
  Future<List<DeskLostReportEntity>> getLostReportsForItem(
      String foundItemId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'lost_reports_for_item',
      {'p_found_item_id': foundItemId},
    );
    return [
      for (final row in rows)
        DeskLostReportEntity(
          id: row.readStringOrDefault('lost_report_id'),
          what: row.readStringOrDefault('what'),
          isLikelyMatch: row['is_likely_match'] == true,
          description: row.readStringOrNull('description'),
          lostOn: row.readLocalDateTimeOrNull('lost_on'),
          lostAround: row.readStringOrNull('lost_around'),
          reporterProfileId: row.readIntOrNull('reporter_profile_id'),
          reporterName: row.readStringOrNull('reporter_name'),
          reporterPhone: row.readStringOrNull('reporter_phone'),
          unitName: row.readStringOrNull('unit_name'),
        ),
    ];
  }

  @override
  Future<void> putFoundItemHandedOver(
          {required String foundItemId, required String lostReportId}) =>
      _rpc.callRpcFunction('hand_over_found_item', {
        'p_found_item_id': foundItemId,
        'p_lost_report_id': lostReportId,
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
  ResultVoid postFoundItem(
          {required int compoundId,
          required String what,
          required String description,
          required String foundAtPlace,
          required String storagePlace,
          Uint8List? photoBytes}) =>
      runAndCatchFailure(() => _remote.postFoundItem(
          compoundId: compoundId,
          what: what,
          description: description,
          foundAtPlace: foundAtPlace,
          storagePlace: storagePlace,
          photoBytes: photoBytes));

  @override
  ResultFuture<List<DeskLostReportEntity>> getLostReportsForItem(
          String foundItemId) =>
      runAndCatchFailure(() => _remote.getLostReportsForItem(foundItemId));

  @override
  ResultVoid putFoundItemHandedOver(
          {required String foundItemId, required String lostReportId}) =>
      runAndCatchFailure(() => _remote.putFoundItemHandedOver(
          foundItemId: foundItemId, lostReportId: lostReportId));

  @override
  ResultVoid deliverParcel(
          {required String parcelId, required int toProfileId}) =>
      runAndCatchFailure(() =>
          _remote.deliverParcel(parcelId: parcelId, toProfileId: toProfileId));

  @override
  ResultFuture<List<DeskHouseholdMemberEntity>> getUnitHousehold(int unitId) =>
      runAndCatchFailure(() => _remote.getUnitHousehold(unitId));
}

const List<String> foundItemMainKindCodes = ['bag', 'keys', 'phone', 'wallet'];

const List<String> foundItemAllKindCodes = [
  'bag',
  'keys',
  'phone',
  'wallet',
  'card',
  'jewellery',
  'child_item',
  'other',
];

List<String> getFoundItemMoreKindCodes() => [
      for (final code in foundItemAllKindCodes)
        if (!foundItemMainKindCodes.contains(code)) code,
    ];

bool getIsFoundItemMoreKind(String kindCode) =>
    !foundItemMainKindCodes.contains(kindCode);

String? getFoundItemMissingFieldMessage({
  required String kindCode,
  required String description,
  required String foundAtPlace,
  required String storagePlace,
}) {
  if (foundAtPlace.trim().isEmpty) {
    return LocaleKeys.deskBackendPlaceRequired.tr();
  }
  if (storagePlace.trim().isEmpty) {
    return LocaleKeys.deskFoundItemStorageRequired.tr();
  }
  if (kindCode == 'other' && description.trim().isEmpty) {
    return LocaleKeys.deskFoundItemOtherNeedsDescription.tr();
  }
  return null;
}

String getFoundItemPhotoPath({
  required int compoundId,
  required String foundItemId,
  required String fileId,
}) =>
    '$compoundId/found-items/$foundItemId/$fileId.jpg';

List<DeskFoundItemRowEntity> getUniqueFoundItems(
    List<DeskFoundItemRowEntity> items) {
  final seenIds = <String>{};
  return [
    for (final item in items)
      if (seenIds.add(item.id)) item,
  ];
}

String getJoinedText(List<String?> parts) => parts
    .whereType<String>()
    .where((part) => part.trim().isNotEmpty)
    .join(' · ');

String getFoundItemLine(DeskFoundItemRowEntity item) =>
    getJoinedText([item.description, item.foundAtPlace, item.storagePlace]);

String getLostReportOwnerText(DeskLostReportEntity report) =>
    getJoinedText([report.reporterName, report.unitName]);

String getLostReportDateText(DateTime? lostOn) =>
    lostOn == null ? '' : '${lostOn.day}/${lostOn.month}';

String getLostReportLine(DeskLostReportEntity report) => getJoinedText([
      report.description,
      report.lostAround,
      getLostReportDateText(report.lostOn),
    ]);

List<DeskLostReportEntity> getLikelyLostReports(
        List<DeskLostReportEntity> reports) =>
    reports.where((report) => report.isLikelyMatch).toList();

List<DeskLostReportEntity> getShownLostReports({
  required List<DeskLostReportEntity> reports,
  required bool isLikelyOnly,
}) =>
    isLikelyOnly ? getLikelyLostReports(reports) : reports;

bool getDefaultIsLikelyOnly(List<DeskLostReportEntity> reports) =>
    reports.any((report) => report.isLikelyMatch);

abstract final class DeskFoundItemTexts {
  static String kind(String code) => switch (code) {
        'bag' => LocaleKeys.deskFoundItemBag.tr(),
        'keys' => LocaleKeys.deskFoundItemKeys.tr(),
        'phone' => LocaleKeys.deskFoundItemPhone.tr(),
        'wallet' => LocaleKeys.deskFoundItemWallet.tr(),
        'card' => LocaleKeys.deskFoundItemCard.tr(),
        'jewellery' => LocaleKeys.deskFoundItemJewellery.tr(),
        'child_item' => LocaleKeys.deskFoundItemChildItem.tr(),
        _ => LocaleKeys.deskSampleOther.tr(),
      };
}

class DeskFoundItemCubit extends Cubit<DeskFoundItemState> {
  DeskFoundItemCubit(this.postFoundItemUseCase)
      : super(const DeskFoundItemInitialState());

  final PostFoundItemUseCase postFoundItemUseCase;

  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController placeController = TextEditingController();
  final TextEditingController storagePlaceController = TextEditingController();

  void selectKind(String kindCode) => emit(DeskFoundItemInitialState(
      kindCode: kindCode, photoBytes: state.photoBytes));

  void putPhoto(Uint8List photoBytes) => emit(DeskFoundItemInitialState(
      kindCode: state.kindCode, photoBytes: photoBytes));

  void deletePhoto() =>
      emit(DeskFoundItemInitialState(kindCode: state.kindCode));

  Future<void> postFoundItem() async {
    final missingFieldMessage = getFoundItemMissingFieldMessage(
      kindCode: state.kindCode,
      description: descriptionController.text,
      foundAtPlace: placeController.text,
      storagePlace: storagePlaceController.text,
    );
    if (missingFieldMessage != null) {
      emit(DeskFoundItemFailureState(
          message: missingFieldMessage,
          kindCode: state.kindCode,
          photoBytes: state.photoBytes));
      return;
    }
    emit(DeskFoundItemLoadingState(
        kindCode: state.kindCode, photoBytes: state.photoBytes));
    final result = await StaffCompound.run(
      (compoundId) => postFoundItemUseCase(PostFoundItemParams(
        compoundId: compoundId,
        what: state.kindCode,
        description: descriptionController.text,
        foundAtPlace: placeController.text,
        storagePlace: storagePlaceController.text,
        photoBytes: state.photoBytes,
      )),
    );
    result.fold(
      (failure) => emit(DeskFoundItemFailureState(
          message: failure.toLocalizedMessage(),
          kindCode: state.kindCode,
          photoBytes: state.photoBytes)),
      (_) => emit(DeskFoundItemSuccessState(
          kindCode: state.kindCode, photoBytes: state.photoBytes)),
    );
  }

  @override
  Future<void> close() {
    descriptionController.dispose();
    placeController.dispose();
    storagePlaceController.dispose();
    return super.close();
  }
}

sealed class DeskFoundItemState {
  const DeskFoundItemState({required this.kindCode, this.photoBytes});

  final String kindCode;
  final Uint8List? photoBytes;
}

final class DeskFoundItemInitialState extends DeskFoundItemState {
  const DeskFoundItemInitialState({super.kindCode = 'bag', super.photoBytes});
}

final class DeskFoundItemLoadingState extends DeskFoundItemState {
  const DeskFoundItemLoadingState({required super.kindCode, super.photoBytes});
}

final class DeskFoundItemSuccessState extends DeskFoundItemState {
  const DeskFoundItemSuccessState({required super.kindCode, super.photoBytes});
}

final class DeskFoundItemFailureState extends DeskFoundItemState {
  const DeskFoundItemFailureState({
    required this.message,
    required super.kindCode,
    super.photoBytes,
  });

  final String message;
}

class DeskLostItemHandoverCubit extends Cubit<DeskLostItemHandoverState> {
  DeskLostItemHandoverCubit(
    this.getLostReportsForItemUseCase,
    this.putFoundItemHandedOverUseCase, {
    required this.foundItemId,
  }) : super(const DeskLostItemHandoverInitialState());

  final GetLostReportsForItemUseCase getLostReportsForItemUseCase;
  final PutFoundItemHandedOverUseCase putFoundItemHandedOverUseCase;
  final String foundItemId;

  Future<void> getLostReports() async {
    emit(const DeskLostItemHandoverLoadingState());
    final result = await getLostReportsForItemUseCase(foundItemId);
    result.fold(
      (failure) => emit(
          DeskLostItemHandoverFailureState(message: failure.toLocalizedMessage())),
      (reports) => emit(reports.isEmpty
          ? const DeskLostItemHandoverEmptyState()
          : DeskLostItemHandoverSuccessState(
              reports: reports,
              isLikelyOnly: getDefaultIsLikelyOnly(reports))),
    );
  }

  void selectFilter(bool isLikelyOnly) => emit(DeskLostItemHandoverSuccessState(
      reports: state.reports, isLikelyOnly: isLikelyOnly));

  Future<void> putFoundItemHandedOver(DeskLostReportEntity report) async {
    final reports = state.reports;
    final isLikelyOnly = state.isLikelyOnly;
    emit(DeskLostItemHandoverHandOverLoadingState(
        reports: reports, isLikelyOnly: isLikelyOnly));
    final result = await putFoundItemHandedOverUseCase(
      PutFoundItemHandedOverParams(
          foundItemId: foundItemId, lostReportId: report.id),
    );
    result.fold(
      (failure) => emit(DeskLostItemHandoverHandOverFailureState(
          message: failure.toLocalizedMessage(),
          reports: reports,
          isLikelyOnly: isLikelyOnly)),
      (_) => emit(DeskLostItemHandoverHandOverSuccessState(report: report)),
    );
  }
}

sealed class DeskLostItemHandoverState {
  const DeskLostItemHandoverState({
    this.reports = const [],
    this.isLikelyOnly = false,
  });

  final List<DeskLostReportEntity> reports;
  final bool isLikelyOnly;
}

final class DeskLostItemHandoverInitialState extends DeskLostItemHandoverState {
  const DeskLostItemHandoverInitialState();
}

final class DeskLostItemHandoverLoadingState extends DeskLostItemHandoverState {
  const DeskLostItemHandoverLoadingState();
}

final class DeskLostItemHandoverSuccessState extends DeskLostItemHandoverState {
  const DeskLostItemHandoverSuccessState({
    required super.reports,
    required super.isLikelyOnly,
  });
}

final class DeskLostItemHandoverEmptyState extends DeskLostItemHandoverState {
  const DeskLostItemHandoverEmptyState();
}

final class DeskLostItemHandoverFailureState extends DeskLostItemHandoverState {
  const DeskLostItemHandoverFailureState({required this.message});

  final String message;
}

final class DeskLostItemHandoverHandOverLoadingState
    extends DeskLostItemHandoverState {
  const DeskLostItemHandoverHandOverLoadingState({
    required super.reports,
    required super.isLikelyOnly,
  });
}

final class DeskLostItemHandoverHandOverSuccessState
    extends DeskLostItemHandoverState {
  const DeskLostItemHandoverHandOverSuccessState({required this.report});

  final DeskLostReportEntity report;
}

final class DeskLostItemHandoverHandOverFailureState
    extends DeskLostItemHandoverState {
  const DeskLostItemHandoverHandOverFailureState({
    required this.message,
    required super.reports,
    required super.isLikelyOnly,
  });

  final String message;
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
  static const String lostItemSegment = 'item/:$idParam';
  static const String handoverSegment = 'handover';

  static String homeParcel(String id) => '$home/parcel/$id';

  static String parcel(String id) => '$parcels/parcel/$id';

  static String lostItem(String id) => '$lost/item/$id';

  static String lostItemHandover(String id) =>
      '${lostItem(id)}/$handoverSegment';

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
            path: lostItemSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => DeskLostItemDetailPage(
                item: state.extra! as DeskFoundItemRowEntity),
            routes: [
              GoRoute(
                path: handoverSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => DeskLostItemHandoverPage(
                    item: state.extra! as DeskFoundItemRowEntity),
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

class DeskFoundItemScreen extends StatelessWidget {
  const DeskFoundItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          DeskFoundItemCubit(serviceLocator<PostFoundItemUseCase>()),
      child: Builder(
        builder: (context) => AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.deskHomeFoundSomething.tr()),
          body: DeskFoundItemBody(
            onAddPhotoPressed: () async {
              final photoBytes = await attachPhoto(context);
              if (photoBytes != null && context.mounted) {
                context.read<DeskFoundItemCubit>().putPhoto(photoBytes);
              }
            },
          ),
          pinned: AppPinnedActions(
            explanation: LocaleKeys.deskFoundItemHint.tr(),
            primary: AppPrimaryButton(
              label: LocaleKeys.deskFoundItemSave.tr(),
              icon: AppIcons.archive,
              onPressed: () => context.pop(),
            ),
          ),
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

class DeskLostItemDetailPage extends StatelessWidget {
  const DeskLostItemDetailPage({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  @override
  Widget build(BuildContext context) => DeskLostItemDetailScreen(item: item);
}

class DeskLostItemDetailScreen extends StatelessWidget {
  const DeskLostItemDetailScreen({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  Future<void> _openHandover(BuildContext context) async {
    final isHandedOver =
        await context.push<bool>(DeskRoutes.lostItemHandover(item.id), extra: item);
    if (isHandedOver == true && context.mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: DeskFoundItemTexts.kind(item.what)),
      body: DeskLostItemDetailViewBody(item: item),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.deskLostItemHandoverHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.deskLostItemHandToResident.tr(),
          icon: AppIcons.handshake,
          onPressed: () => _openHandover(context),
        ),
      ),
    );
  }
}

class DeskLostItemDetailViewBody extends StatelessWidget {
  const DeskLostItemDetailViewBody({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  @override
  Widget build(BuildContext context) {
    final photoPath = item.photoPath;
    final lines = [
      if (item.description case final description? when description.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.pencil,
          label: LocaleKeys.deskFoundItemDescription.tr(),
          value: description,
        ),
      if (item.foundAtPlace case final place? when place.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.mapPin,
          label: LocaleKeys.deskFoundItemWhereFound.tr(),
          value: place,
        ),
      if (item.storagePlace case final place? when place.isNotEmpty)
        AppInfoLineData(
          icon: AppIcons.archive,
          label: LocaleKeys.deskFoundItemWhereKept.tr(),
          value: place,
        ),
    ];
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < lines.length; index++) ...[
                  if (index > 0) Gap.h12,
                  AppInfoLine(data: lines[index]),
                ],
              ],
            ),
          ),
          if (photoPath != null) ...[
            Gap.h12,
            AppListRowCard(
              icon: AppIcons.camera,
              title: LocaleKeys.deskLostItemViewPhoto.tr(),
              onTap: () => openPhotoViewer(context,
                  bucket: StorageFiles.foundItems, paths: [photoPath]),
            ),
          ],
          if (item.hasMatch) ...[
            Gap.h12,
            AppListRowCard(
              icon: AppIcons.search,
              title: LocaleKeys.deskLostItemMaybeMatches.tr(),
              subtitle: getJoinedText([item.reporterName, item.reportUnitName]),
              showsChevron: false,
            ),
          ],
        ],
      ),
    );
  }
}

class DeskLostItemHandoverPage extends StatelessWidget {
  const DeskLostItemHandoverPage({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DeskLostItemHandoverCubit(
        serviceLocator<GetLostReportsForItemUseCase>(),
        serviceLocator<PutFoundItemHandedOverUseCase>(),
        foundItemId: item.id,
      )..getLostReports(),
      child: DeskLostItemHandoverScreen(item: item),
    );
  }
}

class DeskLostItemHandoverScreen extends StatelessWidget {
  const DeskLostItemHandoverScreen({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  @override
  Widget build(BuildContext context) {
    return BlocListener<DeskLostItemHandoverCubit, DeskLostItemHandoverState>(
      listener: (context, state) {
        if (state is DeskLostItemHandoverHandOverFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is DeskLostItemHandoverHandOverSuccessState) {
          context.showAppMessage(LocaleKeys.deskLostItemHandedOver.tr(
              namedArgs: {'name': state.report.reporterName ?? ''}));
          context.pop(true);
        }
      },
      child: AppScaffold(
        backRow: AppBackRow(
          title: LocaleKeys.deskLostItemHandoverTitle
              .tr(namedArgs: {'item': DeskFoundItemTexts.kind(item.what)}),
        ),
        body: DeskLostItemHandoverViewBody(item: item),
      ),
    );
  }
}

class DeskLostItemHandoverConfirmSheetWidget extends StatelessWidget {
  const DeskLostItemHandoverConfirmSheetWidget({
    super.key,
    required this.itemName,
    required this.report,
    required this.onConfirm,
    required this.onCancel,
  });

  final String itemName;
  final DeskLostReportEntity report;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return AppConfirmSheetContent(
      icon: AppIcons.handshake,
      title: LocaleKeys.deskLostItemConfirmTitle.tr(namedArgs: {
        'item': itemName,
        'name': getLostReportOwnerText(report),
      }),
      message: LocaleKeys.deskLostItemConfirmLine.tr(),
      confirmLabel: LocaleKeys.deskLostItemConfirmDone.tr(),
      confirmIcon: AppIcons.packageCheck,
      cancelLabel: LocaleKeys.commonCancel.tr(),
      onConfirm: onConfirm,
      onCancel: onCancel,
    );
  }
}

class DeskLostItemHandoverViewBody extends StatelessWidget {
  const DeskLostItemHandoverViewBody({super.key, required this.item});

  final DeskFoundItemRowEntity item;

  Future<void> _confirmHandover(
      BuildContext context, DeskLostReportEntity report) async {
    final cubit = context.read<DeskLostItemHandoverCubit>();
    final isConfirmed = await showAppFloatingSheet<bool>(
      context,
      builder: (sheetContext) => DeskLostItemHandoverConfirmSheetWidget(
        itemName: DeskFoundItemTexts.kind(item.what),
        report: report,
        onConfirm: () => Navigator.pop(sheetContext, true),
        onCancel: () => Navigator.pop(sheetContext, false),
      ),
    );
    if (isConfirmed == true) await cubit.putFoundItemHandedOver(report);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeskLostItemHandoverCubit, DeskLostItemHandoverState>(
      builder: (context, state) => switch (state) {
        DeskLostItemHandoverInitialState() ||
        DeskLostItemHandoverLoadingState() =>
          const AppStatusBody.loading(),
        DeskLostItemHandoverFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.deskLostItemReportsFailed.tr(),
            line: message,
          ),
        DeskLostItemHandoverEmptyState() ||
        DeskLostItemHandoverHandOverSuccessState() =>
          AppStatusBody.message(
            icon: AppIcons.inbox,
            title: LocaleKeys.deskLostItemNoReports.tr(),
            line: LocaleKeys.deskLostItemNoReportsLine.tr(),
          ),
        _ => _buildReports(context, state),
      },
    );
  }

  Widget _buildReports(BuildContext context, DeskLostItemHandoverState state) {
    final cubit = context.read<DeskLostItemHandoverCubit>();
    final likelyReports = getLikelyLostReports(state.reports);
    final shownReports = getShownLostReports(
        reports: state.reports, isLikelyOnly: state.isLikelyOnly);
    final isBusy = state is DeskLostItemHandoverHandOverLoadingState;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFilterChipRow(
          labels: [
            LocaleKeys.deskLostItemFilterLikely
                .tr(namedArgs: {'count': '${likelyReports.length}'}),
            LocaleKeys.deskLostItemFilterAll
                .tr(namedArgs: {'count': '${state.reports.length}'}),
          ],
          selectedIndex: state.isLikelyOnly ? 0 : 1,
          onSelected: (index) => cubit.selectFilter(index == 0),
        ),
        Gap.h16,
        if (shownReports.isEmpty)
          AppStatusBody.message(
            icon: AppIcons.searchX,
            title: LocaleKeys.deskLostItemNoLikelyReports.tr(),
            line: LocaleKeys.deskLostItemNoLikelyReportsLine.tr(),
          )
        else
          Padding(
            padding: AppSpace.screenHorizontal,
            child: AppSpacedColumn(
              children: [
                for (final report in shownReports)
                  DeskLostReportRowWidget(
                    report: report,
                    onPressed:
                        isBusy ? null : () => _confirmHandover(context, report),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class DeskLostReportRowWidget extends StatelessWidget {
  const DeskLostReportRowWidget({
    super.key,
    required this.report,
    this.onPressed,
  });

  final DeskLostReportEntity report;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final kindText = DeskFoundItemTexts.kind(report.what);
    return AppListRowCard(
      icon: report.isLikelyMatch ? AppIcons.search : AppIcons.archive,
      title: getLostReportOwnerText(report),
      subtitle: getJoinedText([
        report.isLikelyMatch
            ? LocaleKeys.deskLostItemLikelyMatch
                .tr(namedArgs: {'item': kindText})
            : kindText,
        getLostReportLine(report),
      ]),
      showsChevron: false,
      trailing: AppRoundIconButton(
        icon: AppIcons.phone,
        semanticLabel: LocaleKeys.deskLostItemCallResident.tr(),
        isOnCard: true,
        onPressed: () => callContact(context, report.reporterPhone),
      ),
      onTap: onPressed,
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
      surface: AppSurface.light,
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
  static String unit(int unitId) =>
      LocaleKeys.deskBackendUnit.tr(namedArgs: {'id': '$unitId'});

  static String unitOf(DeskParcelRowEntity row) =>
      row.unitName ?? unit(row.unitId);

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
            onFoundSomethingPressed: () async {
              await context.push(DeskRoutes.foundItem);
              await reload();
            },
          ),
        );
      },
    );
  }
}

class StaffDeskParcelsScreen extends StatelessWidget {
  const StaffDeskParcelsScreen({super.key});

  static ResultFuture<Map<DeskParcelStatus, List<DeskParcelRowEntity>>>
      _loadAll() => StaffCompound.run((compoundId) async {
            final results = await Future.wait([
              for (final status in DeskParcelStatus.values)
                serviceLocator<GetParcels>()(
                    GetParcelsParams(compoundId: compoundId, status: status)),
            ]);
            final lists = <DeskParcelStatus, List<DeskParcelRowEntity>>{};
            for (var i = 0; i < results.length; i++) {
              final failure = results[i].getLeft().toNullable();
              if (failure != null) return Left(failure);
              lists[DeskParcelStatus.values[i]] =
                  results[i].getOrElse((_) => const []);
            }
            return Right(lists);
          });

  @override
  Widget build(BuildContext context) {
    return AppLoadView<Map<DeskParcelStatus, List<DeskParcelRowEntity>>>(
      load: _loadAll,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final status = DeskParcelStatus.values[filterIndex];
            final rows = lists[status] ?? const <DeskParcelRowEntity>[];
            String labelOf(String text, DeskParcelStatus of) =>
                '$text ${ltrIsolate('${(lists[of] ?? const []).length}')}';
            return AppScaffold(
              hasTabBar: true,
              body: DeskParcelsBody(
                filters: [
                  labelOf(LocaleKeys.deskParcelsFilterWaiting.tr(),
                      DeskParcelStatus.waiting),
                  labelOf(LocaleKeys.deskParcelsFilterOnTheWay.tr(),
                      DeskParcelStatus.onTheWay),
                  labelOf(LocaleKeys.deskParcelsFilterDelivered.tr(),
                      DeskParcelStatus.delivered),
                ],
                initialFilterIndex: filterIndex,
                emptyLine: LocaleKeys.deskBackendNoParcels.tr(),
                onFilterChanged: context.read<SelectionCubit>().select,
                parcels: [
                  for (final row in rows)
                    DeskParcelEntity(
                      id: row.id,
                      residentName: row.residentName ?? _DeskTexts.unitOf(row),
                      carrier: _DeskTexts.carrier(row.carrier),
                      unit: row.deliveredToName != null
                          ? LocaleKeys.deskBackendDeliveredTo.tr(namedArgs: {
                              'unit': _DeskTexts.unitOf(row),
                              'name': row.deliveredToName!,
                            })
                          : '${_DeskTexts.unitOf(row)} · ${_DeskTexts.deliveryWay(row.deliveryWay)}',
                      receivedAgo: _DeskTexts.waited(row.waitingFor),
                    ),
                ],
                onParcelPressed: (parcel) async {
                  await context.push(
                    DeskRoutes.parcel(parcel.id),
                    extra: rows.firstWhere((row) => row.id == parcel.id),
                  );
                  await reload();
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class StaffDeskParcelScreen extends StatelessWidget {
  const StaffDeskParcelScreen({super.key, required this.parcel});

  final DeskParcelRowEntity parcel;

  @override
  Widget build(BuildContext context) {
    final unit = _DeskTexts.unitOf(parcel);
    final residentName = parcel.residentName ?? unit;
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
          residentLetter: firstLetter(residentName),
          residentName: residentName,
          residentLine: parcel.residentName == null ? '' : unit,
          onCallPressed: () => callContact(context, parcel.residentPhone),
        ),
        pinned: parcel.isDelivered
            ? null
            : AppPinnedActions(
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
      builder: (context, rows, reload) {
        final items = getUniqueFoundItems(rows);
        final matchedItems = items.where((item) => item.hasMatch).toList();
        Future<void> openItem(DeskFoundItemRowEntity item) async {
          await context.push(DeskRoutes.lostItem(item.id), extra: item);
          await reload();
        }
        return AppScaffold(
          hasTabBar: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DeskLostBody(
                requestTitle: LocaleKeys.deskBackendMatchesTitle
                    .tr(namedArgs: {'count': '${matchedItems.length}'}),
                requestLine: LocaleKeys.deskBackendMatchesLine.tr(),
                onMatchPressed: matchedItems.isEmpty
                    ? null
                    : () => openItem(matchedItems.first),
                onItemPressed: (entity) =>
                    openItem(items.firstWhere((row) => row.id == entity.id)),
                filters: [LocaleKeys.deskLostFilterStored.tr()],
                items: [
                  for (final item in items)
                    DeskLostItemEntity(
                      id: item.id,
                      icon: AppIcons.archive,
                      title: DeskFoundItemTexts.kind(item.what),
                      line: getFoundItemLine(item),
                      foundWhen: item.hasMatch
                          ? (item.reporterName == null
                              ? LocaleKeys.deskBackendHasMatch.tr()
                              : LocaleKeys.deskBackendMatchOf.tr(
                                  namedArgs: {'name': item.reporterName!}))
                          : '',
                    ),
                ],
              ),
              if (items.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.archive,
                  title: LocaleKeys.deskBackendNoFoundItems.tr(),
                  line: LocaleKeys.deskBackendNoFoundItemsLine.tr(),
                ),
            ],
          ),
        );
      },
    );
  }
}

class StaffDeskFoundItemScreen extends StatelessWidget {
  const StaffDeskFoundItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          DeskFoundItemCubit(serviceLocator<PostFoundItemUseCase>()),
      child: BlocConsumer<DeskFoundItemCubit, DeskFoundItemState>(
        listener: (context, state) {
          if (state is DeskFoundItemFailureState) {
            context.showAppMessage(state.message);
          }
          if (state is DeskFoundItemSuccessState) {
            context.showAppMessage(LocaleKeys.deskBackendItemSaved.tr());
            context.pop(true);
          }
        },
        builder: (context, state) {
          final form = context.read<DeskFoundItemCubit>();
          return AppScaffold(
            backRow: AppBackRow(title: LocaleKeys.deskHomeFoundSomething.tr()),
            body: DeskFoundItemBody(
              onAddPhotoPressed: () async {
                final photoBytes = await attachPhoto(context);
                if (photoBytes != null) form.putPhoto(photoBytes);
              },
              onPlacePressed: () =>
                  chooseLocationInto(context, form.placeController),
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.deskFoundItemHint.tr(),
              primary: AppPrimaryButton(
                label: LocaleKeys.deskFoundItemSave.tr(),
                icon: AppIcons.archive,
                isLoading: state is DeskFoundItemLoadingState,
                onPressed: form.postFoundItem,
              ),
            ),
          );
        },
      ),
    );
  }
}

class DeskFoundItemBody extends StatelessWidget {
  const DeskFoundItemBody({
    super.key,
    required this.onAddPhotoPressed,
    this.onPlacePressed,
  });

  final VoidCallback onAddPhotoPressed;
  final VoidCallback? onPlacePressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final form = context.read<DeskFoundItemCubit>();
    return BlocBuilder<DeskFoundItemCubit, DeskFoundItemState>(
      builder: (context, state) => Padding(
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
                  DeskFoundItemKindChipsWidget(
                    selectedKindCode: state.kindCode,
                    onKindSelected: form.selectKind,
                  ),
                  Gap.h16,
                  AppTextField(
                    label: LocaleKeys.deskFoundItemDescription.tr(),
                    icon: AppIcons.pencil,
                    controller: form.descriptionController,
                  ),
                  Gap.h16,
                  AppTextField(
                    label: LocaleKeys.deskFoundItemWhereFound.tr(),
                    icon: AppIcons.mapPin,
                    controller: form.placeController,
                    isReadOnly: onPlacePressed != null,
                    onTap: onPlacePressed,
                  ),
                  Gap.h16,
                  AppTextField(
                    label: LocaleKeys.deskFoundItemWhereKept.tr(),
                    icon: AppIcons.archive,
                    controller: form.storagePlaceController,
                  ),
                ],
              ),
            ),
            Gap.h12,
            DeskFoundItemPhotoWidget(
              photoBytes: state.photoBytes,
              onAddPhotoPressed: onAddPhotoPressed,
              onDeletePhotoPressed: form.deletePhoto,
            ),
          ],
        ),
      ),
    );
  }
}

class DeskFoundItemKindChipsWidget extends StatelessWidget {
  const DeskFoundItemKindChipsWidget({
    super.key,
    required this.selectedKindCode,
    required this.onKindSelected,
  });

  final String selectedKindCode;
  final ValueChanged<String> onKindSelected;

  Future<void> _openMoreKinds(BuildContext context) async {
    final kindCode = await showAppFloatingSheet<String>(
      context,
      builder: (sheetContext) => DeskFoundItemMoreKindsSheetWidget(
        selectedKindCode: selectedKindCode,
        onKindSelected: (code) => Navigator.pop(sheetContext, code),
      ),
    );
    if (kindCode != null) onKindSelected(kindCode);
  }

  @override
  Widget build(BuildContext context) {
    final isMoreKindSelected = getIsFoundItemMoreKind(selectedKindCode);
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        for (final code in foundItemMainKindCodes)
          AppFilterChip(
            label: DeskFoundItemTexts.kind(code),
            isSelected: code == selectedKindCode,
            isOnCard: true,
            onTap: () => onKindSelected(code),
          ),
        AppFilterChip(
          label: isMoreKindSelected
              ? DeskFoundItemTexts.kind(selectedKindCode)
              : LocaleKeys.deskFoundItemMoreKinds.tr(),
          icon: AppIcons.chevronDown,
          isSelected: isMoreKindSelected,
          isOnCard: true,
          onTap: () => _openMoreKinds(context),
        ),
      ],
    );
  }
}

class DeskFoundItemMoreKindsSheetWidget extends StatelessWidget {
  const DeskFoundItemMoreKindsSheetWidget({
    super.key,
    required this.selectedKindCode,
    required this.onKindSelected,
  });

  final String selectedKindCode;
  final ValueChanged<String> onKindSelected;

  @override
  Widget build(BuildContext context) {
    return AppFloatingSheetFrame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(LocaleKeys.deskFoundItemMoreKindsTitle.tr(),
              style: AppTextStyles.navTitle.tint(context.palette.text)),
          Gap.h16,
          Wrap(
            spacing: AppSpace.s8,
            runSpacing: AppSpace.s8,
            children: [
              for (final code in getFoundItemMoreKindCodes())
                AppFilterChip(
                  label: DeskFoundItemTexts.kind(code),
                  isSelected: code == selectedKindCode,
                  onTap: () => onKindSelected(code),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class DeskFoundItemPhotoWidget extends StatelessWidget {
  const DeskFoundItemPhotoWidget({
    super.key,
    required this.photoBytes,
    required this.onAddPhotoPressed,
    required this.onDeletePhotoPressed,
  });

  final Uint8List? photoBytes;
  final VoidCallback onAddPhotoPressed;
  final VoidCallback onDeletePhotoPressed;

  @override
  Widget build(BuildContext context) {
    final bytes = photoBytes;
    if (bytes == null) {
      return AppListRowCard(
        icon: AppIcons.camera,
        title: LocaleKeys.deskFoundItemAddPhoto.tr(),
        subtitle: LocaleKeys.deskFoundItemAddPhotoLine.tr(),
        onTap: onAddPhotoPressed,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPressable(
          onTap: () => openMemoryPhotoViewer(context, photoBytes: bytes),
          semanticLabel: LocaleKeys.photoViewerTitle.tr(),
          builder: (context, pressed) => ClipRRect(
            borderRadius: AppRadii.sheetAll,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.memory(bytes, fit: BoxFit.cover),
            ),
          ),
        ),
        Gap.h8,
        Row(
          children: [
            Expanded(
              child: AppSecondaryButton(
                label: LocaleKeys.deskFoundItemChangePhoto.tr(),
                icon: AppIcons.refreshCw,
                onPressed: onAddPhotoPressed,
              ),
            ),
            Gap.w8,
            Expanded(
              child: AppSecondaryButton(
                label: LocaleKeys.deskFoundItemDeletePhoto.tr(),
                icon: AppIcons.trash2,
                onPressed: onDeletePhotoPressed,
              ),
            ),
          ],
        ),
      ],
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
      this.initialFilterIndex = 0,
      this.emptyLine});

  final List<String> filters;
  final List<DeskParcelEntity> parcels;
  final ValueChanged<DeskParcelEntity>? onParcelPressed;
  final ValueChanged<int>? onFilterChanged;
  final int initialFilterIndex;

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
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterChanged),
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
