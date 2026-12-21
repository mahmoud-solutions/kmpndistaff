import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/call_contact.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/helpers/load_all.dart';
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
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_data.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_list.dart';
import 'package:kmpndi_staff/core/widgets/app_detail_card.dart';
import 'package:kmpndi_staff/core/widgets/app_dot_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_index_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_info_list.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_note_field.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_photo_viewer_screen.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_route_point_marker.dart';
import 'package:kmpndi_staff/core/widgets/app_route_point_state.dart';
import 'package:kmpndi_staff/core/widgets/app_row_time_trailing.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_chip_wrap.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_toggle_row.dart';
import 'package:kmpndi_staff/core/widgets/app_sheet_action_row.dart';
import 'package:kmpndi_staff/core/widgets/app_shortcut_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_small_pill_button.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_summary_card.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_text_link.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/shift/domain/entities/break_kind.dart';
import 'package:kmpndi_staff/features/shift/presentation/cubit/my_shift_cubit.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';
import 'package:kmpndi_staff/features/staff_more/presentation/screens/staff_more_screen.dart';

/// Everything the Tech feature needs, created on first use.
void registerTechFeature() {
  serviceLocator
    ..registerLazySingleton<TechRemoteDataSource>(
      () => TechRemoteDataSourceImpl(
        serviceLocator<RpcClient>(),
        serviceLocator<StorageFiles>(),
      ),
    )
    ..registerLazySingleton<TechRepository>(
      () => TechRepositoryImpl(serviceLocator<TechRemoteDataSource>()),
    )
    ..registerLazySingleton(() => GetMyTasks(serviceLocator<TechRepository>()))
    ..registerLazySingleton(() => GetTechTask(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => SetWorkOrderOnTheWay(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => StartWorkOrder(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => WaitForWorkOrderPart(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => MarkWorkOrderPartArrived(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => FinishWorkOrder(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => MarkWorkOrderResidentAbsent(serviceLocator<TechRepository>()))
    ..registerLazySingleton(() => ReportFault(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => SetCleaningItem(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => FinishCleaningRound(serviceLocator<TechRepository>()))
    ..registerLazySingleton(
        () => MarkParcelPickedUp(serviceLocator<TechRepository>()))
    ..registerLazySingleton(TechRefreshCubit.new);
}

class TechCleaningItemEntity {
  const TechCleaningItemEntity(
      {required this.number,
      required this.title,
      required this.line,
      this.isPostponed = false,
      this.isDone = false,
      this.index});

  final int number;
  final String title;
  final String line;
  final bool isPostponed;
  final bool isDone;
  final int? index;
}

class TechTaskEntity {
  const TechTaskEntity({
    required this.id,
    required this.icon,
    required this.title,
    required this.line,
    required this.time,
  });

  final String id;
  final IconData icon;
  final String title;
  final String line;
  final String time;
}

enum TechTaskStage {
  assigned('assigned'),
  onTheWay('on-the-way');

  const TechTaskStage(this.queryValue);

  final String queryValue;

  static TechTaskStage fromQuery(String? value) =>
      TechTaskStage.values.firstWhere((stage) => stage.queryValue == value,
          orElse: () => TechTaskStage.assigned);
}

/// The states of a work order (`ops.work_order_status`).
enum WorkOrderStatus {
  newOrder,
  reopened,
  onTheWay,
  inProgress,
  waitingForPart,
  done,
  notSolved,
  cancelled;

  static WorkOrderStatus fromCode(String? value) => switch (value) {
        'reopened' => reopened,
        'on_the_way' => onTheWay,
        'in_progress' => inProgress,
        'waiting_for_part' => waitingForPart,
        'done' || 'closed' => done,
        'not_solved' => notSolved,
        'cancelled' || 'canceled' => cancelled,
        _ => newOrder,
      };

  bool get canStartGoing => this == newOrder || this == reopened;
  bool get isWorking => this == inProgress || this == waitingForPart;
  bool get isFinished => this == done || this == notSolved || this == cancelled;
}

/// A technician's work order: a row of `my_tasks`, completed with
/// `task_detail` when the order is opened.
class TechWorkOrderEntity extends Equatable {
  const TechWorkOrderEntity({
    required this.id,
    required this.status,
    required this.version,
    this.kind,
    this.trade,
    this.unitName,
    this.place,
    this.title,
    this.description,
    this.isUrgent = false,
    this.preferredWindow,
    this.dueAt,
    this.isCurrent = false,
    this.residentName,
    this.residentPhone,
    this.allowsEntryWhenAway,
    this.reference,
    this.cleaningItems = const [],
    this.photoPaths = const [],
    this.parcelId,
    this.parcelStatus,
  });

  final String id;
  final WorkOrderStatus status;

  /// Sent back with every step (optimistic locking).
  final int version;

  /// request, fault, planned, recurring, delivery…
  final String? kind;

  /// plumbing, electricity, ac, carpentry, cleaning, delivery, other.
  final String? trade;
  final String? unitName;
  final String? place;
  final String? title;
  final String? description;
  final bool isUrgent;
  final String? preferredWindow;
  final DateTime? dueAt;
  final bool isCurrent;
  final String? residentName;
  final String? residentPhone;

  /// Whether the resident lets the technician in with the security key
  /// when nobody is home (`allow_entry_when_away` of `task_detail`).
  final bool? allowsEntryWhenAway;
  final String? reference;
  final List<TechCleaningItemEntity> cleaningItems;
  final List<String> photoPaths;
  final String? parcelId;
  final String? parcelStatus;

  TechWorkOrderEntity withDetail({
    String? residentName,
    String? residentPhone,
    bool? allowsEntryWhenAway,
    String? reference,
    String? description,
    String? place,
    List<TechCleaningItemEntity>? cleaningItems,
    List<String>? photoPaths,
    String? parcelId,
    String? parcelStatus,
  }) =>
      TechWorkOrderEntity(
        id: id,
        status: status,
        version: version,
        kind: kind,
        trade: trade,
        unitName: unitName,
        place: place ?? this.place,
        title: title,
        description: description ?? this.description,
        isUrgent: isUrgent,
        preferredWindow: preferredWindow,
        dueAt: dueAt,
        isCurrent: isCurrent,
        residentName: residentName ?? this.residentName,
        residentPhone: residentPhone ?? this.residentPhone,
        allowsEntryWhenAway: allowsEntryWhenAway ?? this.allowsEntryWhenAway,
        reference: reference ?? this.reference,
        cleaningItems: cleaningItems ?? this.cleaningItems,
        photoPaths: photoPaths ?? this.photoPaths,
        parcelId: parcelId ?? this.parcelId,
        parcelStatus: parcelStatus ?? this.parcelStatus,
      );

  @override
  List<Object?> get props => [id, status, version, residentName];
}

abstract interface class TechRepository {
  /// my_tasks of a day (null = today), the current one first.
  ResultFuture<List<TechWorkOrderEntity>> getMyTasks(DateTime? date);

  /// One order: its my_tasks row completed with task_detail.
  ResultFuture<TechWorkOrderEntity> getTask(String id);

  /// wo_on_the_way.
  ResultVoid setOnTheWay({required String id, required int version});

  /// wo_start with resident_opened or key_from_security.
  ResultVoid startWork(
      {required String id,
      required int compoundId,
      required String entryMethod,
      required int version,
      Uint8List? beforePhoto});

  /// wo_wait_for_part (brought by resident or technician).
  ResultVoid waitForPart(
      {required String id,
      required String partName,
      required String broughtBy,
      required int version});

  /// wo_part_arrived.
  ResultVoid partArrived({required String id, required int version});

  /// wo_finish: solved or not (a note is required when not).
  ResultVoid finish(
      {required String id,
      required bool solved,
      required String note,
      required int version});

  /// wo_resident_absent: nobody_there, asked_to_postpone or door_locked.
  ResultVoid residentAbsent(
      {required String id,
      required int compoundId,
      required String reason,
      required int version,
      Uint8List? doorPhoto});

  /// report_fault seen in a common area.
  ResultVoid reportFault(
      {required int compoundId,
      required String trade,
      required String place,
      required String description,
      required bool urgent,
      Uint8List? photo,
      double? latitude,
      double? longitude});

  /// set_cleaning_item: pending, done or postponed.
  ResultVoid setCleaningItem(
      {required String workOrderId,
      required int itemIndex,
      required String state});

  /// finish_cleaning_round.
  ResultVoid finishCleaningRound({required String id, required int version});

  /// parcel_picked_up by the delivery technician.
  ResultVoid parcelPickedUp(String parcelId);
}

class FinishCleaningRoundParams extends Equatable {
  const FinishCleaningRoundParams({
    required this.id,
    required this.version,
  });

  final String id;
  final int version;

  @override
  List<Object?> get props => [id, version];
}

/// finish_cleaning_round.
class FinishCleaningRound extends UseCase<void, FinishCleaningRoundParams> {
  const FinishCleaningRound(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(FinishCleaningRoundParams params) =>
      _repository.finishCleaningRound(id: params.id, version: params.version);
}

class FinishWorkOrderParams extends Equatable {
  const FinishWorkOrderParams({
    required this.id,
    required this.solved,
    required this.note,
    required this.version,
  });

  final String id;
  final bool solved;
  final String note;
  final int version;

  @override
  List<Object?> get props => [id, solved, note, version];
}

/// wo_finish: solved or not (a note is required when not).
class FinishWorkOrder extends UseCase<void, FinishWorkOrderParams> {
  const FinishWorkOrder(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(FinishWorkOrderParams params) => _repository.finish(
      id: params.id,
      solved: params.solved,
      note: params.note,
      version: params.version);
}

/// my_tasks of a day (null = today), the current one first.
class GetMyTasks extends UseCase<List<TechWorkOrderEntity>, DateTime?> {
  const GetMyTasks(this._repository);

  final TechRepository _repository;

  @override
  ResultFuture<List<TechWorkOrderEntity>> call(DateTime? params) =>
      _repository.getMyTasks(params);
}

/// One order: its my_tasks row completed with task_detail.
class GetTechTask extends UseCase<TechWorkOrderEntity, String> {
  const GetTechTask(this._repository);

  final TechRepository _repository;

  @override
  ResultFuture<TechWorkOrderEntity> call(String params) =>
      _repository.getTask(params);
}

/// parcel_picked_up by the delivery technician.
class MarkParcelPickedUp extends UseCase<void, String> {
  const MarkParcelPickedUp(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(String params) => _repository.parcelPickedUp(params);
}

class MarkWorkOrderPartArrivedParams extends Equatable {
  const MarkWorkOrderPartArrivedParams({
    required this.id,
    required this.version,
  });

  final String id;
  final int version;

  @override
  List<Object?> get props => [id, version];
}

/// wo_part_arrived.
class MarkWorkOrderPartArrived
    extends UseCase<void, MarkWorkOrderPartArrivedParams> {
  const MarkWorkOrderPartArrived(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(MarkWorkOrderPartArrivedParams params) =>
      _repository.partArrived(id: params.id, version: params.version);
}

class MarkWorkOrderResidentAbsentParams extends Equatable {
  const MarkWorkOrderResidentAbsentParams({
    required this.id,
    required this.compoundId,
    required this.reason,
    required this.version,
    this.doorPhoto,
  });

  final String id;
  final int compoundId;
  final String reason;
  final int version;
  final Uint8List? doorPhoto;

  @override
  List<Object?> get props => [id, compoundId, reason, version, doorPhoto];
}

/// wo_resident_absent: nobody_there, asked_to_postpone or door_locked.
class MarkWorkOrderResidentAbsent
    extends UseCase<void, MarkWorkOrderResidentAbsentParams> {
  const MarkWorkOrderResidentAbsent(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(MarkWorkOrderResidentAbsentParams params) =>
      _repository.residentAbsent(
          id: params.id,
          compoundId: params.compoundId,
          reason: params.reason,
          version: params.version,
          doorPhoto: params.doorPhoto);
}

class ReportFaultParams extends Equatable {
  const ReportFaultParams({
    required this.compoundId,
    required this.trade,
    required this.place,
    required this.description,
    required this.urgent,
    this.photo,
    this.latitude,
    this.longitude,
  });

  final int compoundId;
  final String trade;
  final String place;
  final String description;
  final bool urgent;
  final Uint8List? photo;
  final double? latitude;
  final double? longitude;

  @override
  List<Object?> get props =>
      [compoundId, trade, place, description, urgent, photo, latitude, longitude];
}

/// report_fault seen in a common area.
class ReportFault extends UseCase<void, ReportFaultParams> {
  const ReportFault(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(ReportFaultParams params) => _repository.reportFault(
      compoundId: params.compoundId,
      trade: params.trade,
      place: params.place,
      description: params.description,
      urgent: params.urgent,
      photo: params.photo,
      latitude: params.latitude,
      longitude: params.longitude);
}

class SetCleaningItemParams extends Equatable {
  const SetCleaningItemParams({
    required this.workOrderId,
    required this.itemIndex,
    required this.state,
  });

  final String workOrderId;
  final int itemIndex;
  final String state;

  @override
  List<Object?> get props => [workOrderId, itemIndex, state];
}

/// set_cleaning_item: pending, done or postponed.
class SetCleaningItem extends UseCase<void, SetCleaningItemParams> {
  const SetCleaningItem(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(SetCleaningItemParams params) => _repository.setCleaningItem(
      workOrderId: params.workOrderId,
      itemIndex: params.itemIndex,
      state: params.state);
}

class SetWorkOrderOnTheWayParams extends Equatable {
  const SetWorkOrderOnTheWayParams({
    required this.id,
    required this.version,
  });

  final String id;
  final int version;

  @override
  List<Object?> get props => [id, version];
}

/// wo_on_the_way.
class SetWorkOrderOnTheWay extends UseCase<void, SetWorkOrderOnTheWayParams> {
  const SetWorkOrderOnTheWay(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(SetWorkOrderOnTheWayParams params) =>
      _repository.setOnTheWay(id: params.id, version: params.version);
}

class StartWorkOrderParams extends Equatable {
  const StartWorkOrderParams({
    required this.id,
    required this.compoundId,
    required this.entryMethod,
    required this.version,
    this.beforePhoto,
  });

  final String id;
  final int compoundId;
  final String entryMethod;
  final int version;
  final Uint8List? beforePhoto;

  @override
  List<Object?> get props => [id, compoundId, entryMethod, version, beforePhoto];
}

/// wo_start with resident_opened or key_from_security.
class StartWorkOrder extends UseCase<void, StartWorkOrderParams> {
  const StartWorkOrder(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(StartWorkOrderParams params) => _repository.startWork(
      id: params.id,
      compoundId: params.compoundId,
      entryMethod: params.entryMethod,
      version: params.version,
      beforePhoto: params.beforePhoto);
}

class WaitForWorkOrderPartParams extends Equatable {
  const WaitForWorkOrderPartParams({
    required this.id,
    required this.partName,
    required this.broughtBy,
    required this.version,
  });

  final String id;
  final String partName;
  final String broughtBy;
  final int version;

  @override
  List<Object?> get props => [id, partName, broughtBy, version];
}

/// wo_wait_for_part (brought by resident or technician).
class WaitForWorkOrderPart extends UseCase<void, WaitForWorkOrderPartParams> {
  const WaitForWorkOrderPart(this._repository);

  final TechRepository _repository;

  @override
  ResultVoid call(WaitForWorkOrderPartParams params) => _repository.waitForPart(
      id: params.id,
      partName: params.partName,
      broughtBy: params.broughtBy,
      version: params.version);
}

/// Calls of the Tech feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class TechRemoteDataSource {
  Future<List<TechWorkOrderEntity>> getMyTasks(DateTime? date);

  Future<TechWorkOrderEntity> getTask(String id);

  Future<void> setOnTheWay({required String id, required int version});

  Future<void> startWork(
      {required String id,
      required int compoundId,
      required String entryMethod,
      required int version,
      Uint8List? beforePhoto});

  Future<void> waitForPart(
      {required String id,
      required String partName,
      required String broughtBy,
      required int version});

  Future<void> partArrived({required String id, required int version});

  Future<void> finish(
      {required String id,
      required bool solved,
      required String note,
      required int version});

  Future<void> residentAbsent(
      {required String id,
      required int compoundId,
      required String reason,
      required int version,
      Uint8List? doorPhoto});

  Future<void> reportFault(
      {required int compoundId,
      required String trade,
      required String place,
      required String description,
      required bool urgent,
      Uint8List? photo,
      double? latitude,
      double? longitude});

  Future<void> setCleaningItem(
      {required String workOrderId,
      required int itemIndex,
      required String state});

  Future<void> finishCleaningRound({required String id, required int version});

  Future<void> parcelPickedUp(String parcelId);
}

/// Section W4-01 of the API guide (the technician's work orders).
class TechRemoteDataSourceImpl implements TechRemoteDataSource {
  TechRemoteDataSourceImpl(this._rpc, this._storage);

  final RpcClient _rpc;
  final StorageFiles _storage;

  Future<String?> _uploadPhoto({
    required int compoundId,
    required String workOrderId,
    required String name,
    required Uint8List? bytes,
  }) async {
    if (bytes == null) return null;
    return _storage.upload(
      bucket: StorageFiles.maintenance,
      path: '$compoundId/maintenance/$workOrderId/$name-${const Uuid().v4()}.jpg',
      bytes: bytes,
      contentType: 'image/jpeg',
    );
  }

  static TechWorkOrderEntity _orderOf(DataMap json) => TechWorkOrderEntity(
        id: json.readStringOrDefault('id'),
        status: WorkOrderStatus.fromCode(json.readStringOrNull('status')),
        version: json.readIntOrNull('version') ?? 0,
        kind: json.readStringOrNull('kind'),
        trade: json.readStringOrNull('trade'),
        unitName: json.readStringOrNull('unit_name'),
        place: json.readStringOrNull('place'),
        title: json.readStringOrNull('title'),
        description: json.readStringOrNull('description'),
        isUrgent: json.readBoolOrDefault('urgent'),
        preferredWindow: json.readStringOrNull('preferred_window'),
        dueAt: json.readLocalDateTimeOrNull('due_at'),
        isCurrent: json.readBoolOrDefault('is_current'),
        reference:
            json.readStringOrNull('reference') ?? json.readStringOrNull('code'),
      );

  static String? _date(DateTime? date) {
    if (date == null) return null;
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Future<List<TechWorkOrderEntity>> getMyTasks(DateTime? date) async {
    final rows = await _rpc
        .callRpcFunctionReturningList('my_tasks', {'p_date': _date(date)});
    return rows.map(_orderOf).toList(growable: false);
  }

  @override
  Future<TechWorkOrderEntity> getTask(String id) async {
    final rowsFuture = _rpc.callRpcFunctionReturningList('my_tasks');
    final detailFuture =
        _rpc.callRpcFunctionReturningObject('task_detail', {'p_id': id});
    final rows = await rowsFuture;
    final detail = await detailFuture ?? const <String, dynamic>{};
    final row = rows.where((row) => row.readStringOrNull('id') == id);
    final base =
        row.isNotEmpty ? _orderOf(row.first) : _orderOf({...detail, 'id': id});
    final allowsEntry = detail['allow_entry_when_away'];
    return base.withDetail(
      residentName: detail.readStringOrNull('resident_first_name'),
      residentPhone: detail.readStringOrNull('resident_phone'),
      allowsEntryWhenAway: allowsEntry is bool ? allowsEntry : null,
      description: detail.readStringOrNull('description'),
      place: detail.readStringOrNull('place'),
      photoPaths: detail.readListOfStrings('photo_paths'),
      parcelId: detail.readMapOrNull('parcel')?.readStringOrNull('parcel_id'),
      parcelStatus: detail.readMapOrNull('parcel')?.readStringOrNull('status'),
      cleaningItems: [
        for (final (i, item) in detail.readListOfMaps('cleaning_items').indexed)
          TechCleaningItemEntity(
            number: i + 1,
            index: item.readIntOrNull('item_index') ?? i,
            title: item.readStringOrNull('item_a') ??
                item.readStringOrDefault('item_e'),
            line: '',
            isDone: item.readStringOrNull('state') == 'done',
            isPostponed: item.readStringOrNull('state') == 'postponed',
          ),
      ],
    );
  }

  @override
  Future<void> setOnTheWay({required String id, required int version}) =>
      _rpc.callRpcFunction('wo_on_the_way', {
        'p_id': id,
        'p_expected_version': version,
      });

  @override
  Future<void> startWork({
    required String id,
    required int compoundId,
    required String entryMethod,
    required int version,
    Uint8List? beforePhoto,
  }) async {
    final photoPath = await _uploadPhoto(
      compoundId: compoundId,
      workOrderId: id,
      name: 'before',
      bytes: beforePhoto,
    );
    await _rpc.callRpcFunctionKeepingNulls('wo_start', {
      'p_id': id,
      'p_entry_method': entryMethod,
      'p_before_photo_path': photoPath,
      'p_expected_version': version,
    });
  }

  @override
  Future<void> waitForPart({
    required String id,
    required String partName,
    required String broughtBy,
    required int version,
  }) =>
      _rpc.callRpcFunction('wo_wait_for_part', {
        'p_id': id,
        'p_part_name': partName.trim(),
        'p_brought_by': broughtBy,
        'p_expected_version': version,
      });

  @override
  Future<void> partArrived({required String id, required int version}) =>
      _rpc.callRpcFunction('wo_part_arrived', {
        'p_id': id,
        'p_expected_version': version,
      });

  @override
  Future<void> finish({
    required String id,
    required bool solved,
    required String note,
    required int version,
  }) =>
      _rpc.callRpcFunction('wo_finish', {
        'p_id': id,
        'p_solved': solved,
        'p_note': note.trim(),
        'p_expected_version': version,
      });

  @override
  Future<void> residentAbsent({
    required String id,
    required int compoundId,
    required String reason,
    required int version,
    Uint8List? doorPhoto,
  }) async {
    final photoPath = await _uploadPhoto(
      compoundId: compoundId,
      workOrderId: id,
      name: 'door',
      bytes: doorPhoto,
    );
    await _rpc.callRpcFunctionKeepingNulls('wo_resident_absent', {
      'p_id': id,
      'p_reason': reason,
      'p_door_photo_path': photoPath,
      'p_expected_version': version,
    });
  }

  @override
  Future<void> reportFault({
    required int compoundId,
    required String trade,
    required String place,
    required String description,
    required bool urgent,
    Uint8List? photo,
    double? latitude,
    double? longitude,
  }) async {
    final id = const Uuid().v7();
    final photoPath = await _uploadPhoto(
      compoundId: compoundId,
      workOrderId: id,
      name: 'fault',
      bytes: photo,
    );
    await _rpc.callRpcFunction('report_fault', {
      'p_id': id,
      'p_compound_id': compoundId,
      'p_trade': trade,
      'p_place': place.trim(),
      'p_description': description.trim(),
      'p_urgent': urgent,
      if (photoPath != null) 'p_photo_path': photoPath,
      if (latitude != null && longitude != null) ...{
        'p_latitude': latitude,
        'p_longitude': longitude,
      },
    });
  }

  @override
  Future<void> setCleaningItem({
    required String workOrderId,
    required int itemIndex,
    required String state,
  }) =>
      _rpc.callRpcFunction('set_cleaning_item', {
        'p_work_order_id': workOrderId,
        'p_item_index': itemIndex,
        'p_state': state,
      });

  @override
  Future<void> finishCleaningRound({
    required String id,
    required int version,
  }) =>
      _rpc.callRpcFunction('finish_cleaning_round', {
        'p_id': id,
        'p_expected_version': version,
      });

  @override
  Future<void> parcelPickedUp(String parcelId) =>
      _rpc.callRpcFunction('parcel_picked_up', {'p_parcel_id': parcelId});
}

class TechRepositoryImpl implements TechRepository {
  TechRepositoryImpl(this._remote);

  final TechRemoteDataSource _remote;

  @override
  ResultFuture<List<TechWorkOrderEntity>> getMyTasks(DateTime? date) =>
      runAndCatchFailure(() => _remote.getMyTasks(date));

  @override
  ResultFuture<TechWorkOrderEntity> getTask(String id) =>
      runAndCatchFailure(() => _remote.getTask(id));

  @override
  ResultVoid setOnTheWay({required String id, required int version}) =>
      runAndCatchFailure(() => _remote.setOnTheWay(id: id, version: version));

  @override
  ResultVoid startWork(
          {required String id,
          required int compoundId,
          required String entryMethod,
          required int version,
          Uint8List? beforePhoto}) =>
      runAndCatchFailure(() => _remote.startWork(
          id: id,
          compoundId: compoundId,
          entryMethod: entryMethod,
          version: version,
          beforePhoto: beforePhoto));

  @override
  ResultVoid waitForPart(
          {required String id,
          required String partName,
          required String broughtBy,
          required int version}) =>
      runAndCatchFailure(() => _remote.waitForPart(
          id: id, partName: partName, broughtBy: broughtBy, version: version));

  @override
  ResultVoid partArrived({required String id, required int version}) =>
      runAndCatchFailure(() => _remote.partArrived(id: id, version: version));

  @override
  ResultVoid finish(
          {required String id,
          required bool solved,
          required String note,
          required int version}) =>
      runAndCatchFailure(() =>
          _remote.finish(id: id, solved: solved, note: note, version: version));

  @override
  ResultVoid residentAbsent(
          {required String id,
          required int compoundId,
          required String reason,
          required int version,
          Uint8List? doorPhoto}) =>
      runAndCatchFailure(() => _remote.residentAbsent(
          id: id,
          compoundId: compoundId,
          reason: reason,
          version: version,
          doorPhoto: doorPhoto));

  @override
  ResultVoid reportFault(
          {required int compoundId,
          required String trade,
          required String place,
          required String description,
          required bool urgent,
          Uint8List? photo,
          double? latitude,
          double? longitude}) =>
      runAndCatchFailure(() => _remote.reportFault(
          compoundId: compoundId,
          trade: trade,
          place: place,
          description: description,
          urgent: urgent,
          photo: photo,
          latitude: latitude,
          longitude: longitude));

  @override
  ResultVoid setCleaningItem(
          {required String workOrderId,
          required int itemIndex,
          required String state}) =>
      runAndCatchFailure(() => _remote.setCleaningItem(
          workOrderId: workOrderId, itemIndex: itemIndex, state: state));

  @override
  ResultVoid finishCleaningRound({required String id, required int version}) =>
      runAndCatchFailure(
          () => _remote.finishCleaningRound(id: id, version: version));

  @override
  ResultVoid parcelPickedUp(String parcelId) =>
      runAndCatchFailure(() => _remote.parcelPickedUp(parcelId));
}

class TechDeliveryCubit extends Cubit<bool> {
  TechDeliveryCubit({required bool isPickedUp}) : super(isPickedUp);

  void pickedUp() => emit(true);
}

class TechFaultState extends Equatable {
  const TechFaultState({
    this.typeIndex = 0,
    this.isUrgent = false,
    this.photo,
    this.location,
  });

  final int typeIndex;
  final bool isUrgent;
  final Uint8List? photo;
  final PickedLocation? location;

  @override
  List<Object?> get props => [typeIndex, isUrgent, photo, location];
}

class TechFaultCubit extends Cubit<TechFaultState> {
  TechFaultCubit() : super(const TechFaultState());

  final TextEditingController placeController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  void selectType(int index) => emit(TechFaultState(
        typeIndex: index,
        isUrgent: state.isUrgent,
        photo: state.photo,
        location: state.location,
      ));

  void setUrgent(bool isUrgent) => emit(TechFaultState(
        typeIndex: state.typeIndex,
        isUrgent: isUrgent,
        photo: state.photo,
        location: state.location,
      ));

  void setPhoto(Uint8List photo) => emit(TechFaultState(
        typeIndex: state.typeIndex,
        isUrgent: state.isUrgent,
        photo: photo,
        location: state.location,
      ));

  void setLocation(PickedLocation location) {
    placeController.text = location.label;
    emit(TechFaultState(
      typeIndex: state.typeIndex,
      isUrgent: state.isUrgent,
      photo: state.photo,
      location: location,
    ));
  }

  @override
  Future<void> close() {
    placeController.dispose();
    descriptionController.dispose();
    return super.close();
  }
}

class TechNoAnswerState extends Equatable {
  const TechNoAnswerState({this.reasonIndex = 0, this.photo});

  final int reasonIndex;
  final Uint8List? photo;

  @override
  List<Object?> get props => [reasonIndex, photo];
}

class TechNoAnswerCubit extends Cubit<TechNoAnswerState> {
  TechNoAnswerCubit() : super(const TechNoAnswerState());

  void selectReason(int index) =>
      emit(TechNoAnswerState(reasonIndex: index, photo: state.photo));

  void setPhoto(Uint8List photo) =>
      emit(TechNoAnswerState(reasonIndex: state.reasonIndex, photo: photo));
}

class TechNoteFormCubit extends Cubit<int> {
  TechNoteFormCubit() : super(0);

  final TextEditingController noteController = TextEditingController();
  final TextEditingController partController = TextEditingController();

  void select(int index) => emit(index);

  @override
  Future<void> close() {
    noteController.dispose();
    partController.dispose();
    return super.close();
  }
}

class TechPartSheetCubit extends Cubit<int> {
  TechPartSheetCubit() : super(0);

  final TextEditingController partController = TextEditingController();

  void selectBringer(int index) => emit(index);

  @override
  Future<void> close() {
    partController.dispose();
    return super.close();
  }
}

class TechRefreshCubit extends Cubit<int> {
  TechRefreshCubit() : super(0);

  void tasksChanged() => emit(state + 1);
}

class TechStartSheetState extends Equatable {
  const TechStartSheetState({this.accessIndex = 0, this.photo});

  final int accessIndex;
  final Uint8List? photo;

  @override
  List<Object?> get props => [accessIndex, photo];
}

class TechStartSheetCubit extends Cubit<TechStartSheetState> {
  TechStartSheetCubit() : super(const TechStartSheetState());

  void selectAccess(int index) =>
      emit(TechStartSheetState(accessIndex: index, photo: state.photo));

  void setPhoto(Uint8List photo) =>
      emit(TechStartSheetState(accessIndex: state.accessIndex, photo: photo));
}

/// Texts and icons for the technician's work orders.
abstract final class TechBackendTexts {
  /// The fault screen's three chips, in order.
  static const List<String> faultTrades = ['plumbing', 'electricity', 'other'];

  static String trade(String? code) => switch (code) {
        'plumbing' => LocaleKeys.techBackendTradePlumbing.tr(),
        'electricity' => LocaleKeys.techBackendTradeElectricity.tr(),
        'ac' => LocaleKeys.techBackendTradeAc.tr(),
        'carpentry' => LocaleKeys.techBackendTradeCarpentry.tr(),
        'cleaning' => LocaleKeys.techBackendTradeCleaning.tr(),
        'delivery' => LocaleKeys.techBackendTradeDelivery.tr(),
        _ => LocaleKeys.techBackendTradeOther.tr(),
      };

  static String status(WorkOrderStatus status) => switch (status) {
        WorkOrderStatus.newOrder ||
        WorkOrderStatus.reopened =>
          LocaleKeys.techBackendStatusNew.tr(),
        WorkOrderStatus.onTheWay => LocaleKeys.techBackendStatusOnTheWay.tr(),
        WorkOrderStatus.inProgress =>
          LocaleKeys.techBackendStatusInProgress.tr(),
        WorkOrderStatus.waitingForPart =>
          LocaleKeys.techBackendStatusWaitingPart.tr(),
        WorkOrderStatus.done => LocaleKeys.techBackendStatusDone.tr(),
        WorkOrderStatus.notSolved ||
        WorkOrderStatus.cancelled =>
          LocaleKeys.techBackendStatusNotSolved.tr(),
      };

  static IconData icon(TechWorkOrderEntity order) => switch (order.status) {
        WorkOrderStatus.done => AppIcons.circleCheck,
        WorkOrderStatus.waitingForPart => AppIcons.circlePause,
        WorkOrderStatus.notSolved ||
        WorkOrderStatus.cancelled =>
          AppIcons.circleX,
        _ => order.trade == 'cleaning' ? AppIcons.sparkles : AppIcons.wrench,
      };

  static String title(TechWorkOrderEntity order) =>
      order.title ?? trade(order.trade);

  /// «فيلا 27، جارية الآن» (+ عاجلة).
  static String line(TechWorkOrderEntity order) => [
        order.unitName ?? order.place,
        status(order.status),
        if (order.isUrgent) LocaleKeys.techBackendUrgent.tr(),
      ].whereType<String>().join('، ');

  static String photosLabel(int count) => switch (count) {
        1 => LocaleKeys.techBackendPhotoOne.tr(),
        2 => LocaleKeys.techBackendPhotoTwo.tr(),
        _ => LocaleKeys.techBackendPhotoMany
            .tr(namedArgs: {'count': ltrIsolate('$count')}),
      };

  static String windowLabel(String code) => switch (code) {
        'morning' => LocaleKeys.techBackendWindowMorning.tr(),
        'afternoon' => LocaleKeys.techBackendWindowAfternoon.tr(),
        'evening' => LocaleKeys.techBackendWindowEvening.tr(),
        _ => code,
      };

  static String time(TechWorkOrderEntity order) {
    final dueAt = order.dueAt;
    if (order.preferredWindow case final window?) return windowLabel(window);
    return dueAt == null ? '' : clockOf(dueAt);
  }

  static TechTaskEntity row(TechWorkOrderEntity order) => TechTaskEntity(
        id: order.id,
        icon: icon(order),
        title: title(order),
        line: line(order),
        time: time(order),
      );
}

class StaffTechBlockedScreen extends StatelessWidget {
  const StaffTechBlockedScreen({super.key, required this.taskId});

  final String taskId;

  static List<AppChoiceData> _reasons() => [
        AppChoiceData(
          icon: AppIcons.packageX,
          title: LocaleKeys.techBlockedPartMissing.tr(),
          line: LocaleKeys.techBlockedPartMissingLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.users,
          title: LocaleKeys.techBlockedOtherSkill.tr(),
          line: LocaleKeys.techBlockedOtherSkillLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.shieldAlert,
          title: LocaleKeys.techBlockedUnsafe.tr(),
          line: LocaleKeys.techBlockedUnsafeLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techBlockedTitle.tr());
    final reasons = _reasons();
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(taskId),
      backRow: backRow,
      builder: (context, order, reload) => BlocProvider(
        create: (_) => TechNoteFormCubit(),
        child: Builder(
          builder: (context) {
            final form = context.read<TechNoteFormCubit>();
            return AppBackendAction(
              builder: (context, isBusy, send) => AppScaffold(
                backRow: backRow,
                body: TechBlockedBody(
                  reasons: reasons,
                  initialPart: '',
                  onReasonChanged: form.select,
                  partController: form.partController,
                  noteController: form.noteController,
                ),
                pinned: AppPinnedActions(
                  explanation: LocaleKeys.techBlockedHint.tr(),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.techBlockedSend.tr(),
                    icon: AppIcons.send,
                    isLoading: isBusy,
                    onPressed: () {
                      final note = [
                        reasons[form.state].title,
                        form.partController.text.trim(),
                        form.noteController.text.trim(),
                      ].where((part) => part.isNotEmpty).join(' — ');
                      send(
                        () => serviceLocator<FinishWorkOrder>()(
                          FinishWorkOrderParams(
                            id: order.id,
                            solved: false,
                            note: note,
                            version: order.version,
                          ),
                        ),
                        onSuccess: (_) {
                          context.showAppMessage(
                              LocaleKeys.techBackendSentToPlanner.tr());
                          serviceLocator<TechRefreshCubit>().tasksChanged();
                          context.go(TechRoutes.tasks);
                        },
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class StaffTechCleaningScreen extends StatelessWidget {
  const StaffTechCleaningScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techCleaningTitle.tr());
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(taskId),
      backRow: backRow,
      builder: (context, order, reload) {
        final items = order.cleaningItems;
        final doneCount = items.where((item) => item.isDone).length;
        final dueTime =
            order.dueAt == null ? '' : formatClock(clockOf(order.dueAt!));
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: TechCleaningBody(
              placeName: order.place ??
                  order.title ??
                  LocaleKeys.techCleaningTitle.tr(),
              progressLine: LocaleKeys.techCleaningProgress.tr(
                namedArgs: {
                  'done': ltrIsolate('$doneCount'),
                  'total': ltrIsolate('${items.length}'),
                  'time': dueTime,
                },
              ),
              items: items,
              onItemDone: (index) => send(
                () => serviceLocator<SetCleaningItem>()(
                  SetCleaningItemParams(
                    workOrderId: order.id,
                    itemIndex: items[index].index ?? index,
                    state: 'done',
                  ),
                ),
                onSuccess: (_) => reload(),
              ),
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.techCleaningHint.tr(),
              primary: AppPrimaryButton(
                label: LocaleKeys.techCleaningFinish.tr(),
                icon: AppIcons.checkCheck,
                isLoading: isBusy,
                onPressed: () => send(
                  () => serviceLocator<FinishCleaningRound>()(
                    FinishCleaningRoundParams(
                      id: order.id,
                      version: order.version,
                    ),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                        LocaleKeys.techBackendCleaningFinished.tr());
                    serviceLocator<TechRefreshCubit>().tasksChanged();
                    context.go(TechRoutes.tasks);
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class StaffTechDeliveryScreen extends StatelessWidget {
  const StaffTechDeliveryScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techDeliveryTitle.tr());
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(taskId),
      backRow: backRow,
      builder: (context, order, reload) => BlocProvider(
        create: (_) => TechDeliveryCubit(
          isPickedUp: order.parcelId == null || order.parcelStatus != 'waiting',
        ),
        child: BlocBuilder<TechDeliveryCubit, bool>(
          builder: (context, isPickedUp) {
            final parcelId = order.parcelId;
            final residentName = order.residentName ??
                order.unitName ??
                LocaleKeys.techDeliveryTitle.tr();
            final destination = order.unitName ??
                order.place ??
                LocaleKeys.techDeliveryTitle.tr();
            return AppBackendAction(
              builder: (context, isBusy, send) => AppScaffold(
                backRow: backRow,
                body: TechDeliveryBody(
                  title: LocaleKeys.techDeliveryParcelFor
                      .tr(namedArgs: {'name': residentName}),
                  line: order.description ?? order.title ?? '',
                  facts: [
                    AppInfoLineData(
                      icon: AppIcons.inbox,
                      label: LocaleKeys.techDeliveryFrom.tr(),
                      value: LocaleKeys.rolesDeskPost.tr(),
                    ),
                    AppInfoLineData(
                      icon: AppIcons.house,
                      label: LocaleKeys.techDeliveryTo.tr(),
                      value: destination,
                    ),
                  ],
                  residentLetter: firstLetter(residentName),
                  residentName: residentName,
                  onCallPressed: () =>
                      callContact(context, order.residentPhone),
                ),
                pinned: AppPinnedActions(
                  explanation: LocaleKeys.techDeliveryHint
                      .tr(namedArgs: {'name': residentName}),
                  primary: AppPrimaryButton(
                    label: isPickedUp
                        ? LocaleKeys.techBackendDeliverDone.tr()
                        : LocaleKeys.techDeliveryPickedUp.tr(),
                    icon: isPickedUp ? AppIcons.check : AppIcons.packageCheck,
                    isLoading: isBusy,
                    onPressed: () {
                      if (!isPickedUp && parcelId != null) {
                        send(
                          () => serviceLocator<MarkParcelPickedUp>()(parcelId),
                          onSuccess: (_) {
                            context.read<TechDeliveryCubit>().pickedUp();
                            context.showAppMessage(
                                LocaleKeys.techBackendParcelPickedUp.tr());
                          },
                        );
                        return;
                      }
                      send(
                        () => serviceLocator<FinishWorkOrder>()(
                          FinishWorkOrderParams(
                            id: order.id,
                            solved: true,
                            note: '',
                            version: order.version,
                          ),
                        ),
                        onSuccess: (_) {
                          context.showAppMessage(
                              LocaleKeys.techBackendDeliverDone.tr());
                          serviceLocator<TechRefreshCubit>().tasksChanged();
                          context.go(TechRoutes.tasks);
                        },
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class StaffTechFaultScreen extends StatelessWidget {
  const StaffTechFaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TechFaultCubit(),
      child: BlocBuilder<TechFaultCubit, TechFaultState>(
        builder: (context, form) {
          final cubit = context.read<TechFaultCubit>();
          return AppBackendAction(
            builder: (context, isBusy, send) => AppScaffold(
              backRow: AppBackRow(title: LocaleKeys.techFaultTitle.tr()),
              body: TechFaultBody(
                types: [
                  LocaleKeys.techFaultPipes.tr(),
                  LocaleKeys.techFaultElectricity.tr(),
                  LocaleKeys.techFaultDamage.tr(),
                ],
                initialPlace: '',
                onTypeChanged: cubit.selectType,
                placeController: cubit.placeController,
                onPlacePressed: () async {
                  final picked =
                      await chooseLocation(context, initial: form.location);
                  if (picked != null) cubit.setLocation(picked);
                },
                descriptionController: cubit.descriptionController,
                onUrgentChanged: cubit.setUrgent,
                photoAttached: form.photo != null,
                onAddPhotoPressed: () async {
                  final photo = await attachPhoto(context);
                  if (photo != null) cubit.setPhoto(photo);
                },
              ),
              pinned: AppPinnedActions(
                explanation: LocaleKeys.techFaultHint.tr(),
                primary: AppPrimaryButton(
                  label: LocaleKeys.techFaultSend.tr(),
                  icon: AppIcons.send,
                  isLoading: isBusy,
                  onPressed: () {
                    final place = cubit.placeController.text.trim();
                    final description =
                        cubit.descriptionController.text.trim();
                    if (place.isEmpty || description.isEmpty) {
                      context
                          .showAppMessage(LocaleKeys.techBackendTypeFault.tr());
                      return;
                    }
                    send(
                      () => StaffCompound.run(
                        (compoundId) => serviceLocator<ReportFault>()(
                          ReportFaultParams(
                            compoundId: compoundId,
                            trade: TechBackendTexts.faultTrades[form.typeIndex],
                            place: place,
                            description: description,
                            urgent: form.isUrgent,
                            photo: form.photo,
                            latitude: form.location?.latitude,
                            longitude: form.location?.longitude,
                          ),
                        ),
                      ),
                      onSuccess: (_) {
                        context.showAppMessage(
                            LocaleKeys.techBackendFaultSent.tr());
                        context.pop();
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

class StaffTechNoAnswerScreen extends StatelessWidget {
  const StaffTechNoAnswerScreen({super.key, required this.taskId});

  final String taskId;

  static const List<String> _reasonCodes = [
    'nobody_there',
    'asked_to_postpone',
    'door_locked',
  ];

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techNoAnswerTitle.tr());
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(taskId),
      backRow: backRow,
      builder: (context, order, reload) => BlocProvider(
        create: (_) => TechNoAnswerCubit(),
        child: BlocBuilder<TechNoAnswerCubit, TechNoAnswerState>(
          builder: (context, form) {
            final cubit = context.read<TechNoAnswerCubit>();
            final residentName =
                order.residentName ?? LocaleKeys.techBackendResident.tr();
            return AppBackendAction(
              builder: (context, isBusy, send) => AppScaffold(
                backRow: backRow,
                body: TechNoAnswerBody(
                  title: LocaleKeys.techNoAnswerCantEnter.tr(
                      namedArgs: {'unit': order.unitName ?? order.place ?? ''}),
                  line: LocaleKeys.techNoAnswerCalledLine
                      .tr(namedArgs: {'name': residentName}),
                  reasons: [
                    AppChoiceData(
                        icon: AppIcons.userX,
                        title: LocaleKeys.techNoAnswerNobody.tr(),
                        line: LocaleKeys.techNoAnswerNobodyLine.tr()),
                    AppChoiceData(
                      icon: AppIcons.calendarClock,
                      title: LocaleKeys.techNoAnswerPostpone.tr(),
                      line: LocaleKeys.techNoAnswerPostponeLine.tr(),
                    ),
                    AppChoiceData(
                        icon: AppIcons.lock,
                        title: LocaleKeys.techNoAnswerLocked.tr(),
                        line: LocaleKeys.techNoAnswerLockedLine.tr()),
                  ],
                  onReasonChanged: cubit.selectReason,
                  photoAttached: form.photo != null,
                  onPhotoPressed: () async {
                    final photo = await attachPhoto(context);
                    if (photo != null) cubit.setPhoto(photo);
                  },
                ),
                pinned: AppPinnedActions(
                  explanation: LocaleKeys.techNoAnswerHint
                      .tr(namedArgs: {'name': residentName}),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.techNoAnswerLog.tr(),
                    icon: AppIcons.calendarCheck,
                    isLoading: isBusy,
                    onPressed: () => send(
                      () => StaffCompound.run(
                        (compoundId) =>
                            serviceLocator<MarkWorkOrderResidentAbsent>()(
                          MarkWorkOrderResidentAbsentParams(
                            id: order.id,
                            compoundId: compoundId,
                            reason: _reasonCodes[form.reasonIndex],
                            version: order.version,
                            doorPhoto: form.photo,
                          ),
                        ),
                      ),
                      onSuccess: (_) {
                        context.showAppMessage(
                            LocaleKeys.techBackendSentToPlanner.tr());
                        serviceLocator<TechRefreshCubit>().tasksChanged();
                        context.go(TechRoutes.tasks);
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// «إنهاء المهمة» with a backend: solved closes the order with
/// `wo_finish(true)`; not solved opens the reason screen.
class StaffTechDoneScreen extends StatelessWidget {
  const StaffTechDoneScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techDoneTitle.tr());
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(taskId),
      backRow: backRow,
      builder: (context, order, reload) => BlocProvider(
        create: (_) => TechNoteFormCubit(),
        child: BlocBuilder<TechNoteFormCubit, int>(
          builder: (context, selectedIndex) => AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: TechDoneBody(
              outcomes: [
                AppChoiceData(
                    icon: AppIcons.circleCheck,
                    title: LocaleKeys.techDoneSolved.tr(),
                    line: LocaleKeys.techDoneSolvedLine.tr()),
                AppChoiceData(
                    icon: AppIcons.circleX,
                    title: LocaleKeys.techDoneNotSolved.tr(),
                    line: LocaleKeys.techDoneNotSolvedLine.tr()),
              ],
              onOutcomeChanged: context.read<TechNoteFormCubit>().select,
              noteController:
                  context.read<TechNoteFormCubit>().noteController,
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.techDoneHint.tr(),
              primary: AppPrimaryButton(
                label: LocaleKeys.techDoneTitle.tr(),
                icon: AppIcons.check,
                isLoading: isBusy,
                onPressed: () {
                  if (selectedIndex != 0) {
                    context.pushReplacement(TechRoutes.blocked(order.id));
                    return;
                  }
                  send(
                    () => serviceLocator<FinishWorkOrder>()(
                      FinishWorkOrderParams(
                        id: order.id,
                        solved: true,
                        note: context
                            .read<TechNoteFormCubit>()
                            .noteController
                            .text,
                        version: order.version,
                      ),
                    ),
                    onSuccess: (_) {
                      context
                          .showAppMessage(LocaleKeys.techBackendFinished.tr());
                      serviceLocator<TechRefreshCubit>().tasksChanged();
                      context.go(TechRoutes.tasks);
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class StaffTechScheduleScreen extends StatelessWidget {
  const StaffTechScheduleScreen({super.key});

  static const int _dayCount = 5;

  static DateTime _dayAt(int index) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + index);
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final dayNames = [
      for (var i = 0; i < _dayCount; i++)
        i == 0
            ? LocaleKeys.commonToday.tr()
            : DateFormat('EEEE', languageCode).format(_dayAt(i)),
    ];
    return AppLoadView<List<List<TechWorkOrderEntity>>>(
      load: () => loadAll([
        for (var i = 0; i < _dayCount; i++)
          serviceLocator<GetMyTasks>()(_dayAt(i)),
      ]),
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, days, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, dayIndex) {
            final orders = days[dayIndex];
            return BlocListener<TechRefreshCubit, int>(
              bloc: serviceLocator<TechRefreshCubit>(),
              listener: (_, __) => reload(),
              child: AppScaffold(
              hasTabBar: true,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TechScheduleBody(
                    shiftLine: LocaleKeys.techScheduleSubtitle
                        .tr(namedArgs: {'range': dayNames[dayIndex]}),
                    days: [
                      for (var i = 0; i < _dayCount; i++)
                        '${dayNames[i]} ${ltrIsolate('${days[i].length}')}',
                    ],
                    tasks: [
                      for (final order in orders) TechBackendTexts.row(order),
                    ],
                    onTaskPressed: (task) async {
                      await context.push(TechRoutes.scheduleTask(task.id));
                      await reload();
                    },
                    onDaySelected: context.read<SelectionCubit>().select,
                    initialDayIndex: dayIndex,
                  ),
                  if (orders.isEmpty)
                    AppStatusBody.message(
                      icon: AppIcons.calendar,
                      title: LocaleKeys.techBackendNoTasks.tr(),
                      line: LocaleKeys.techBackendNoTasksLine.tr(),
                    ),
                ],
              ),
            ),
            );
          },
        ),
      ),
    );
  }
}

/// One work order with a backend (`task_detail`). New: «أنا في الطريق»
/// (`wo_on_the_way`). On the way: «وصلت» opens how the technician got in,
/// then `wo_start`, or «الساكن غير موجود». Working: opens the work screen.
class StaffTechTaskScreen extends StatelessWidget {
  const StaffTechTaskScreen({super.key, required this.taskId});

  final String taskId;

  static const List<String> _entryMethods = [
    'resident_opened',
    'key_from_security',
  ];

  static List<AppInfoLineData> factsOf(TechWorkOrderEntity order) => [
        AppInfoLineData(
          icon: AppIcons.mapPin,
          label: LocaleKeys.techTaskPlace.tr(),
          value: [order.unitName, order.place].whereType<String>().join('، '),
        ),
        AppInfoLineData(
          icon: AppIcons.clock,
          label: LocaleKeys.techTaskTime.tr(),
          value: TechBackendTexts.time(order),
        ),
        if (order.allowsEntryWhenAway case final allows?)
          AppInfoLineData(
            icon: AppIcons.keyRound,
            label: LocaleKeys.techTaskAbsentResident.tr(),
            value: allows
                ? LocaleKeys.techBackendEntryWhenAwayAllowed.tr()
                : LocaleKeys.techBackendEntryWhenAwayNotAllowed.tr(),
          ),
      ];

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techTaskTitle.tr());
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(taskId),
      backRow: backRow,
      builder: (context, order, reload) {
        final residentName =
            order.residentName ?? LocaleKeys.techBackendResident.tr();
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: TechTaskBody(
              reference: order.reference ?? '',
              title: TechBackendTexts.title(order),
              description: order.description ?? '',
              facts: factsOf(order),
              residentLetter: firstLetter(residentName),
              residentName: residentName,
              onCallPressed: () => callContact(context, order.residentPhone),
              photosLabel: order.photoPaths.isEmpty
                  ? null
                  : TechBackendTexts.photosLabel(order.photoPaths.length),
              onPhotosPressed: () => openPhotoViewer(
                context,
                bucket: StorageFiles.maintenance,
                paths: order.photoPaths,
              ),
            ),
            pinned: AppPinnedActions(
              explanation: order.status.canStartGoing
                  ? LocaleKeys.techTaskHint
                      .tr(namedArgs: {'name': residentName})
                  : null,
              primary: switch (order.status) {
                WorkOrderStatus.newOrder ||
                WorkOrderStatus.reopened =>
                  AppPrimaryButton(
                    label: LocaleKeys.techTaskOnMyWay.tr(),
                    icon: AppIcons.navigation,
                    isLoading: isBusy,
                    onPressed: () => send(
                      () => serviceLocator<SetWorkOrderOnTheWay>()(
                        SetWorkOrderOnTheWayParams(
                            id: order.id, version: order.version),
                      ),
                      onSuccess: (_) {
                        context.showAppMessage(
                            LocaleKeys.techBackendOnTheWayDone.tr());
                        reload();
                      },
                    ),
                  ),
                WorkOrderStatus.onTheWay => AppPrimaryButton(
                    label: LocaleKeys.techTaskArrived.tr(),
                    icon: AppIcons.mapPin,
                    isLoading: isBusy,
                    onPressed: () => showAppFloatingSheet<void>(
                      context,
                      builder: (sheetContext) => BlocProvider(
                        create: (_) => TechStartSheetCubit(),
                        child: BlocBuilder<TechStartSheetCubit,
                            TechStartSheetState>(
                          builder: (cubitContext, sheet) =>
                              TechTaskStartSheetWidget(
                            placeName: [order.unitName, order.place]
                                .whereType<String>()
                                .join('، '),
                            accessOptions: [
                              AppChoiceData(
                                icon: AppIcons.doorOpen,
                                title: LocaleKeys.techTaskResidentOpened.tr(),
                                line: LocaleKeys.techTaskResidentHere
                                    .tr(namedArgs: {'name': residentName}),
                              ),
                              AppChoiceData(
                                icon: AppIcons.keyRound,
                                title: LocaleKeys.techTaskKeyFromSecurity.tr(),
                                line: LocaleKeys.techTaskKeyLine.tr(),
                              ),
                            ],
                            onAccessChanged: cubitContext
                                .read<TechStartSheetCubit>()
                                .selectAccess,
                            photoAttached: sheet.photo != null,
                            onAddPhotoPressed: () async {
                              final photo = await attachPhoto(cubitContext);
                              if (photo != null && cubitContext.mounted) {
                                cubitContext
                                    .read<TechStartSheetCubit>()
                                    .setPhoto(photo);
                              }
                            },
                            onStartPressed: () {
                              final entryMethod =
                                  _entryMethods[sheet.accessIndex];
                              final photo = sheet.photo;
                              Navigator.pop(sheetContext);
                              send(
                                () => StaffCompound.run(
                                  (compoundId) =>
                                      serviceLocator<StartWorkOrder>()(
                                    StartWorkOrderParams(
                                      id: order.id,
                                      compoundId: compoundId,
                                      entryMethod: entryMethod,
                                      version: order.version,
                                      beforePhoto: photo,
                                    ),
                                  ),
                                ),
                                onSuccess: (_) {
                                  context.showAppMessage(
                                      LocaleKeys.techBackendStarted.tr());
                                  context.pushReplacement(
                                      TechRoutes.working(order.id));
                                },
                              );
                            },
                            onResidentAbsentPressed: () {
                              Navigator.pop(sheetContext);
                              context.pushReplacement(
                                  TechRoutes.noAnswer(order.id));
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                WorkOrderStatus.inProgress ||
                WorkOrderStatus.waitingForPart =>
                  AppPrimaryButton(
                    label: LocaleKeys.techTaskStartWork.tr(),
                    icon: AppIcons.play,
                    onPressed: () =>
                        context.pushReplacement(TechRoutes.working(order.id)),
                  ),
                WorkOrderStatus.done ||
                WorkOrderStatus.notSolved ||
                WorkOrderStatus.cancelled =>
                  AppPrimaryButton(
                    label: TechBackendTexts.status(order.status),
                    icon: AppIcons.check,
                  ),
              },
            ),
          ),
        );
      },
    );
  }
}

/// «مهامي» with a backend: today's orders from `my_tasks`, the current
/// one (on the way or in progress) on top.
class StaffTechTasksScreen extends StatelessWidget {
  const StaffTechTasksScreen({super.key});

  static const List<String> _pauseReasonCodes = [
    'break',
    'outside_compound',
    'shift_over',
  ];

  void _openTask(BuildContext context, TechWorkOrderEntity order) {
    if (order.trade == 'cleaning') {
      context.push(TechRoutes.cleaning(order.id));
    } else if (order.trade == 'delivery') {
      context.push(TechRoutes.delivery(order.id));
    } else {
      context.push(TechRoutes.task(order.id));
    }
  }

  void _openAvailabilitySheet(BuildContext context) {
    var selectedReason = 0;
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => TechTasksAvailabilitySheetWidget(
        reasons: [
          AppChoiceData(
            icon: AppIcons.coffee,
            title: LocaleKeys.techAvailabilityBreak.tr(),
            line: LocaleKeys.techAvailabilityBreakLine.tr(),
          ),
          AppChoiceData(
            icon: AppIcons.truck,
            title: LocaleKeys.techAvailabilityOutside.tr(),
            line: LocaleKeys.techAvailabilityOutsideLine.tr(),
          ),
          AppChoiceData(
            icon: AppIcons.logOut,
            title: LocaleKeys.techAvailabilityShiftOver.tr(),
            line: LocaleKeys.techAvailabilityShiftOverLine.tr(),
          ),
        ],
        line: LocaleKeys.techAvailabilityTransferLine.tr(),
        onReasonChanged: (index) => selectedReason = index,
        onStopPressed: () async {
          Navigator.pop(sheetContext);
          final failure = await serviceLocator<MyShiftCubit>().startMyBreak(
            BreakKind.techPause,
            reasonCode: _pauseReasonCodes[selectedReason],
          );
          if (!context.mounted) return;
          if (failure != null) {
            context.showFailureMessage(failure);
          } else {
            context.showAppMessage(LocaleKeys.techBackendPaused.tr());
          }
        },
        onCancelPressed: () => Navigator.pop(sheetContext),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppLoadView<List<TechWorkOrderEntity>>(
      load: () => serviceLocator<GetMyTasks>()(null),
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(seconds: 30),
      builder: (context, orders, reload) {
        final open = orders.where((order) => !order.status.isFinished).toList();
        final current = open.where((order) => order.isCurrent).firstOrNull ??
            open.firstOrNull;
        return BlocListener<TechRefreshCubit, int>(
          bloc: serviceLocator<TechRefreshCubit>(),
          listener: (_, __) => reload(),
          child: AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TechTasksBody(
                staffName: StaffCompound.nameOr(
                  LocaleKeys.rolesTechTitle.tr(),
                  languageCode: context.locale.languageCode,
                ),
                postLine: LocaleKeys.rolesTechTitle.tr(),
                todayCount: orders.length,
                doneCount: orders.length - open.length,
                currentTask:
                    current == null ? null : TechBackendTexts.row(current),
                laterTasks: [
                  for (final order in orders)
                    if (order.id != current?.id) TechBackendTexts.row(order),
                ],
                onAvailabilityPressed: () => _openAvailabilitySheet(context),
                onTaskPressed: (task) => _openTask(
                  context,
                  orders.firstWhere((order) => order.id == task.id),
                ),
                onReportFaultPressed: () => context.push(TechRoutes.fault),
              ),
              if (orders.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.listChecks,
                  title: LocaleKeys.techBackendNoTasks.tr(),
                  line: LocaleKeys.techBackendNoTasksLine.tr(),
                ),
            ],
          ),
        ),
        );
      },
    );
  }
}

/// The work in progress with a backend. «بانتظار قطعة» sends
/// `wo_wait_for_part`; while waiting, the main button is «وصلت القطعة»
/// (`wo_part_arrived`), otherwise «إنهاء المهمة» opens the outcome screen.
class StaffTechWorkingScreen extends StatelessWidget {
  const StaffTechWorkingScreen({super.key, required this.taskId});

  final String taskId;

  static const List<String> _bringers = ['resident', 'technician'];

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.techTaskTitle.tr());
    return AppLoadView<TechWorkOrderEntity>(
      load: () => serviceLocator<GetTechTask>()(taskId),
      backRow: backRow,
      builder: (context, order, reload) {
        final residentName =
            order.residentName ?? LocaleKeys.techBackendResident.tr();
        final isWaiting = order.status == WorkOrderStatus.waitingForPart;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: TechWorkingBody(
              workingSince: TechBackendTexts.status(order.status),
              title: TechBackendTexts.title(order),
              description: order.description ?? '',
              facts: StaffTechTaskScreen.factsOf(order),
              residentLetter: firstLetter(residentName),
              residentName: residentName,
              onCallPressed: () =>
                  callContact(context, order.residentPhone),
            ),
            pinned: AppPinnedActions(
              secondary: isWaiting
                  ? null
                  : AppSecondaryButton(
                      label: LocaleKeys.techTaskWaitingPart.tr(),
                      icon: AppIcons.circlePause,
                      onPressed: () => showAppFloatingSheet<void>(
                        context,
                        builder: (sheetContext) => BlocProvider(
                          create: (_) => TechPartSheetCubit(),
                          child: Builder(
                            builder: (cubitContext) {
                              final sheet =
                                  cubitContext.read<TechPartSheetCubit>();
                              return TechWorkingPartSheetWidget(
                                initialPart: '',
                                partController: sheet.partController,
                                options: [
                                  AppChoiceData(
                                    icon: AppIcons.house,
                                    title:
                                        LocaleKeys.techTaskResidentBrings.tr(),
                                    line: LocaleKeys.techTaskResidentBringsLine
                                        .tr(namedArgs: {'name': residentName}),
                                  ),
                                  AppChoiceData(
                                    icon: AppIcons.user,
                                    title: LocaleKeys.techTaskIBring.tr(),
                                    line: LocaleKeys.techTaskIBringLine.tr(),
                                  ),
                                ],
                                onBringerChanged: sheet.selectBringer,
                                onPausePressed: () {
                                  final part = sheet.partController.text.trim();
                                  if (part.isEmpty) {
                                    context.showAppMessage(
                                        LocaleKeys.techBackendTypePart.tr());
                                    return;
                                  }
                                  final bringer = _bringers[sheet.state];
                                  Navigator.pop(sheetContext);
                                  send(
                                    () =>
                                        serviceLocator<WaitForWorkOrderPart>()(
                                      WaitForWorkOrderPartParams(
                                        id: order.id,
                                        partName: part,
                                        broughtBy: bringer,
                                        version: order.version,
                                      ),
                                    ),
                                    onSuccess: (_) {
                                      context.showAppMessage(
                                          LocaleKeys.techBackendPaused.tr());
                                      serviceLocator<TechRefreshCubit>().tasksChanged();
                                      context.go(TechRoutes.tasks);
                                    },
                                  );
                                },
                                onCancelPressed: () =>
                                    Navigator.pop(sheetContext),
                              );
                            },
                          ),
                          ),
                      ),
                    ),
              primary: isWaiting
                  ? AppPrimaryButton(
                      label: LocaleKeys.techBackendPartArrived.tr(),
                      icon: AppIcons.play,
                      isLoading: isBusy,
                      onPressed: () => send(
                        () => serviceLocator<MarkWorkOrderPartArrived>()(
                          MarkWorkOrderPartArrivedParams(
                              id: order.id, version: order.version),
                        ),
                        onSuccess: (_) {
                          context.showAppMessage(
                              LocaleKeys.techBackendResumed.tr());
                          reload();
                        },
                      ),
                    )
                  : AppPrimaryButton(
                      label: LocaleKeys.techTaskFinish.tr(),
                      icon: AppIcons.flag,
                      onPressed: () => context.push(TechRoutes.done(order.id)),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class TechBlockedScreen extends StatelessWidget {
  const TechBlockedScreen({super.key, required this.taskId});

  final String taskId;

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
          icon: AppIcons.packageX,
          title: LocaleKeys.techBlockedPartMissing.tr(),
          line: LocaleKeys.techBlockedPartMissingLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.users,
          title: LocaleKeys.techBlockedOtherSkill.tr(),
          line: LocaleKeys.techBlockedOtherSkillLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.shieldAlert,
          title: LocaleKeys.techBlockedUnsafe.tr(),
          line: LocaleKeys.techBlockedUnsafeLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techBlockedTitle.tr()),
      body: TechBlockedBody(
          reasons: _reasons, initialPart: LocaleKeys.techSampleAngleValve.tr()),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.techBlockedHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.techBlockedSend.tr(),
          icon: AppIcons.send,
          onPressed: () => context.go(TechRoutes.tasks),
        ),
      ),
    );
  }
}

class TechCleaningScreen extends StatelessWidget {
  const TechCleaningScreen({super.key, required this.taskId});

  final String taskId;

  List<TechCleaningItemEntity> get _items => [
        TechCleaningItemEntity(
            number: 9,
            title: LocaleKeys.techSampleC9.tr(),
            line: LocaleKeys.techSampleC9Line.tr()),
        TechCleaningItemEntity(
            number: 10,
            title: LocaleKeys.techSampleC10.tr(),
            line: LocaleKeys.techSampleC10Line.tr()),
        TechCleaningItemEntity(
            number: 11,
            title: LocaleKeys.techSampleC11.tr(),
            line: LocaleKeys.techSampleC11Line.tr()),
        TechCleaningItemEntity(
          number: 12,
          title: LocaleKeys.techSampleC12.tr(),
          line: LocaleKeys.techSampleC12Line.tr(),
          isPostponed: true,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techCleaningTitle.tr()),
      body: TechCleaningBody(
        placeName: LocaleKeys.techSamplePool.tr(),
        progressLine: LocaleKeys.techCleaningProgress.tr(
          namedArgs: {
            'done': ltrIsolate('8'),
            'total': ltrIsolate('12'),
            'time': formatClock('10:00')
          },
        ),
        items: _items,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.techCleaningHint.tr(),
        primary: AppPrimaryButton(
            label: LocaleKeys.techCleaningFinish.tr(),
            icon: AppIcons.checkCheck),
      ),
    );
  }
}

class TechDeliveryScreen extends StatelessWidget {
  const TechDeliveryScreen({super.key, required this.taskId});

  final String taskId;

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
            icon: AppIcons.inbox,
            label: LocaleKeys.techDeliveryFrom.tr(),
            value: LocaleKeys.techSampleFrontDesk.tr()),
        AppInfoLineData(
            icon: AppIcons.house,
            label: LocaleKeys.techDeliveryTo.tr(),
            value: LocaleKeys.techSampleVilla27Door.tr()),
        AppInfoLineData(
            icon: AppIcons.footprints,
            label: LocaleKeys.techDeliveryDistance.tr(),
            value: LocaleKeys.techSampleWalk6.tr()),
      ];

  @override
  Widget build(BuildContext context) {
    final residentName = LocaleKeys.techSampleOmarName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techDeliveryTitle.tr()),
      body: TechDeliveryBody(
        title: LocaleKeys.techDeliveryParcelFor
            .tr(namedArgs: {'name': residentName}),
        line: LocaleKeys.techSampleMediumBox.tr(),
        facts: _facts,
        residentLetter: LocaleKeys.techSampleOmarLetter.tr(),
        residentName: residentName,
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.techDeliveryHint.tr(namedArgs: {'name': residentName}),
        primary: AppPrimaryButton(
          label: LocaleKeys.techDeliveryPickedUp.tr(),
          icon: AppIcons.packageCheck,
          onPressed: () => context.go(TechRoutes.tasks),
        ),
      ),
    );
  }
}

class TechDoneScreen extends StatelessWidget {
  const TechDoneScreen({super.key, required this.taskId});

  final String taskId;

  List<AppChoiceData> get _outcomes => [
        AppChoiceData(
            icon: AppIcons.circleCheck,
            title: LocaleKeys.techDoneSolved.tr(),
            line: LocaleKeys.techDoneSolvedLine.tr()),
        AppChoiceData(
            icon: AppIcons.circleX,
            title: LocaleKeys.techDoneNotSolved.tr(),
            line: LocaleKeys.techDoneNotSolvedLine.tr()),
      ];

  @override
  Widget build(BuildContext context) {
    return AppIndexScope(
      builder: (context, selectedIndex, onSelected) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.techDoneTitle.tr()),
        body: TechDoneBody(outcomes: _outcomes, onOutcomeChanged: onSelected),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.techDoneHint.tr(),
          primary: AppPrimaryButton(
            label: LocaleKeys.techDoneTitle.tr(),
            icon: AppIcons.check,
            onPressed: () => selectedIndex == 0
                ? context.go(TechRoutes.tasks)
                : context.pushReplacement(TechRoutes.blocked(taskId)),
          ),
        ),
      ),
    );
  }
}

class TechFaultScreen extends StatelessWidget {
  const TechFaultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techFaultTitle.tr()),
      body: TechFaultBody(
        types: [
          LocaleKeys.techFaultPipes.tr(),
          LocaleKeys.techFaultElectricity.tr(),
          LocaleKeys.techFaultDamage.tr()
        ],
        initialPlace: LocaleKeys.techSampleBuilding5Entrance.tr(),
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.techFaultHint.tr(),
        primary: AppPrimaryButton(
            label: LocaleKeys.techFaultSend.tr(),
            icon: AppIcons.send,
            onPressed: () => context.pop()),
      ),
    );
  }
}

class TechNoAnswerScreen extends StatelessWidget {
  const TechNoAnswerScreen({super.key, required this.taskId});

  final String taskId;

  List<AppChoiceData> get _reasons => [
        AppChoiceData(
            icon: AppIcons.userX,
            title: LocaleKeys.techNoAnswerNobody.tr(),
            line: LocaleKeys.techNoAnswerNobodyLine.tr()),
        AppChoiceData(
          icon: AppIcons.calendarClock,
          title: LocaleKeys.techNoAnswerPostpone.tr(),
          line: LocaleKeys.techNoAnswerPostponeLine.tr(),
        ),
        AppChoiceData(
            icon: AppIcons.lock,
            title: LocaleKeys.techNoAnswerLocked.tr(),
            line: LocaleKeys.techNoAnswerLockedLine.tr()),
      ];

  @override
  Widget build(BuildContext context) {
    final residentName = LocaleKeys.techSampleOmarName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techNoAnswerTitle.tr()),
      body: TechNoAnswerBody(
        title: LocaleKeys.techNoAnswerCantEnter
            .tr(namedArgs: {'unit': LocaleKeys.techSampleVilla27.tr()}),
        line: LocaleKeys.techNoAnswerCalledLine
            .tr(namedArgs: {'name': residentName}),
        reasons: _reasons,
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.techNoAnswerHint.tr(namedArgs: {'name': residentName}),
        primary: AppPrimaryButton(
          label: LocaleKeys.techNoAnswerLog.tr(),
          icon: AppIcons.calendarCheck,
          onPressed: () => context.go(TechRoutes.tasks),
        ),
      ),
    );
  }
}

class TechScheduleScreen extends StatelessWidget {
  const TechScheduleScreen({super.key});

  List<String> get _days => [
        LocaleKeys.commonToday.tr(),
        LocaleKeys.techSampleTomorrow.tr(),
        LocaleKeys.techSampleSaturday.tr(),
        LocaleKeys.techSampleSunday.tr(),
        LocaleKeys.techSampleMonday.tr(),
      ];

  List<TechTaskEntity> get _tasks => [
        TechTaskEntity(
          id: 'bathroom-leak',
          icon: AppIcons.circleCheck,
          title: LocaleKeys.techSampleBathroomLeak.tr(),
          line: LocaleKeys.techScheduleFinishedAt
              .tr(namedArgs: {'time': formatClock('09:10')}),
          time: formatClock('08:30'),
        ),
        TechTaskEntity(
          id: 'kitchen-leak',
          icon: AppIcons.wrench,
          title: LocaleKeys.techSampleKitchenLeak.tr(),
          line: LocaleKeys.techSampleKitchenLeakWorking.tr(),
          time: formatClock('10:00'),
        ),
        TechTaskEntity(
          id: 'sink-seal',
          icon: AppIcons.wrench,
          title: LocaleKeys.techSampleT2.tr(),
          line: LocaleKeys.techSampleT2Line.tr(),
          time: formatClock('12:00'),
        ),
        TechTaskEntity(
          id: 'water-pressure',
          icon: AppIcons.gauge,
          title: LocaleKeys.techSampleT3.tr(),
          line: LocaleKeys.techSampleT3Line.tr(),
          time: formatClock('14:00'),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: TechScheduleBody(
        shiftLine: LocaleKeys.techScheduleSubtitle
            .tr(namedArgs: {'range': formatTimeRange('08:00', '16:00')}),
        days: _days,
        tasks: _tasks,
        onTaskPressed: (task) => context.push(TechRoutes.scheduleTask(task.id)),
      ),
    );
  }
}

class TechTaskScreen extends StatelessWidget {
  const TechTaskScreen(
      {super.key, required this.taskId, this.stage = TechTaskStage.assigned});

  final String taskId;
  final TechTaskStage stage;

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
            icon: AppIcons.mapPin,
            label: LocaleKeys.techTaskPlace.tr(),
            value: LocaleKeys.techSampleKitchenPlace.tr()),
        AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.techTaskTime.tr(),
            value: formatClock('10:00')),
        AppInfoLineData(
          icon: AppIcons.keyRound,
          label: LocaleKeys.techTaskAbsentResident.tr(),
          value: LocaleKeys.techSampleKeyWithSecurity.tr(),
        ),
      ];

  List<AppChoiceData> _accessOptions(String residentName) => [
        AppChoiceData(
          icon: AppIcons.doorOpen,
          title: LocaleKeys.techTaskResidentOpened.tr(),
          line: LocaleKeys.techTaskResidentHere
              .tr(namedArgs: {'name': residentName}),
        ),
        AppChoiceData(
          icon: AppIcons.keyRound,
          title: LocaleKeys.techTaskKeyFromSecurity.tr(),
          line: LocaleKeys.techTaskKeyLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final residentName = LocaleKeys.techSampleOmarName.tr();
    final isOnTheWay = stage == TechTaskStage.onTheWay;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techTaskTitle.tr()),
      body: TechTaskBody(
        photosLabel: LocaleKeys.techTaskPhotosFromResident.tr(),
        reference: 'SR-0188',
        title: LocaleKeys.techSampleKitchenLeak.tr(),
        description: LocaleKeys.techSampleKitchenLeakDescription.tr(),
        facts: _facts,
        residentLetter: LocaleKeys.techSampleOmarLetter.tr(),
        residentName: residentName,
      ),
      pinned: AppPinnedActions(
        explanation: isOnTheWay
            ? null
            : LocaleKeys.techTaskHint.tr(namedArgs: {'name': residentName}),
        primary: isOnTheWay
            ? AppPrimaryButton(
                label: LocaleKeys.techTaskArrived.tr(),
                icon: AppIcons.mapPin,
                onPressed: () => showAppFloatingSheet<void>(
                  context,
                  builder: (sheetContext) => TechTaskStartSheetWidget(
                    placeName: LocaleKeys.techSampleKitchenPlace.tr(),
                    accessOptions: _accessOptions(residentName),
                    onStartPressed: () {
                      Navigator.pop(sheetContext);
                      context.pushReplacement(TechRoutes.working(taskId));
                    },
                    onResidentAbsentPressed: () {
                      Navigator.pop(sheetContext);
                      context.pushReplacement(TechRoutes.noAnswer(taskId));
                    },
                  ),
                ),
              )
            : AppPrimaryButton(
                label: LocaleKeys.techTaskOnMyWay.tr(),
                icon: AppIcons.navigation,
                onPressed: () => context.pushReplacement(
                    TechRoutes.task(taskId, stage: TechTaskStage.onTheWay)),
              ),
      ),
    );
  }
}

class TechTasksScreen extends StatelessWidget {
  const TechTasksScreen({super.key});

  TechTaskEntity get _currentTask => TechTaskEntity(
        id: 'kitchen-leak',
        icon: AppIcons.wrench,
        title: LocaleKeys.techSampleKitchenLeak.tr(),
        line: LocaleKeys.techSampleKitchenLeakLine.tr(),
        time: LocaleKeys.techHomeWalkMinutes
            .tr(namedArgs: {'count': ltrIsolate('4')}),
      );

  List<TechTaskEntity> get _laterTasks => [
        TechTaskEntity(
          id: 'tap-cartridge',
          icon: AppIcons.circlePause,
          title: LocaleKeys.techSampleT1.tr(),
          line: LocaleKeys.techSampleT1Line.tr(),
          time: LocaleKeys.techSampleYesterday.tr(),
        ),
        TechTaskEntity(
          id: 'sink-seal',
          icon: AppIcons.wrench,
          title: LocaleKeys.techSampleT2.tr(),
          line: LocaleKeys.techSampleT2Line.tr(),
          time: formatClock('12:00'),
        ),
        TechTaskEntity(
          id: 'water-pressure',
          icon: AppIcons.gauge,
          title: LocaleKeys.techSampleT3.tr(),
          line: LocaleKeys.techSampleT3Line.tr(),
          time: formatClock('14:00'),
        ),
      ];

  List<AppChoiceData> get _pauseReasons => [
        AppChoiceData(
          icon: AppIcons.coffee,
          title: LocaleKeys.techAvailabilityBreak.tr(),
          line: LocaleKeys.techAvailabilityBreakLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.truck,
          title: LocaleKeys.techAvailabilityOutside.tr(),
          line: LocaleKeys.techAvailabilityOutsideLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.logOut,
          title: LocaleKeys.techAvailabilityShiftOver.tr(),
          line: LocaleKeys.techAvailabilityShiftOverLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: TechTasksBody(
        staffName: LocaleKeys.rolesTechStaff.tr(),
        postLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.rolesTechTitle.tr(),
            'post': LocaleKeys.rolesTechPost.tr()
          },
        ),
        todayCount: 4,
        doneCount: 1,
        currentTask: _currentTask,
        laterTasks: _laterTasks,
        onAvailabilityPressed: () => showAppFloatingSheet<void>(
          context,
          builder: (sheetContext) => TechTasksAvailabilitySheetWidget(
            reasons: _pauseReasons,
            line: LocaleKeys.techSampleAvailabilityLine.tr(),
            onStopPressed: () => Navigator.pop(sheetContext),
            onCancelPressed: () => Navigator.pop(sheetContext),
          ),
        ),
        onTaskPressed: (task) => context.push(TechRoutes.task(task.id)),
        onTodayLongPressed: () => context.push(TechRoutes.delivery('parcel')),
        onDoneLongPressed: () => context.push(TechRoutes.cleaning('pool')),
        onReportFaultPressed: () => context.push(TechRoutes.fault),
      ),
    );
  }
}

class TechWorkingScreen extends StatelessWidget {
  const TechWorkingScreen({super.key, required this.taskId});

  final String taskId;

  List<AppInfoLineData> get _facts => [
        AppInfoLineData(
            icon: AppIcons.mapPin,
            label: LocaleKeys.techTaskPlace.tr(),
            value: LocaleKeys.techSampleKitchenPlace.tr()),
        AppInfoLineData(
          icon: AppIcons.doorOpen,
          label: LocaleKeys.techTaskAccess.tr(),
          value: LocaleKeys.techTaskResidentOpened.tr(),
        ),
      ];

  List<AppChoiceData> _bringOptions(String residentName) => [
        AppChoiceData(
          icon: AppIcons.house,
          title: LocaleKeys.techTaskResidentBrings.tr(),
          line: LocaleKeys.techTaskResidentBringsLine
              .tr(namedArgs: {'name': residentName}),
        ),
        AppChoiceData(
            icon: AppIcons.user,
            title: LocaleKeys.techTaskIBring.tr(),
            line: LocaleKeys.techTaskIBringLine.tr()),
      ];

  @override
  Widget build(BuildContext context) {
    final residentName = LocaleKeys.techSampleOmarName.tr();
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.techTaskTitle.tr()),
      body: TechWorkingBody(
        workingSince: LocaleKeys.techTaskWorkingSince
            .tr(namedArgs: {'time': formatClock('10:04')}),
        title: LocaleKeys.techSampleKitchenLeak.tr(),
        description: LocaleKeys.techSampleKitchenLeakDescription.tr(),
        facts: _facts,
        residentLetter: LocaleKeys.techSampleOmarLetter.tr(),
        residentName: residentName,
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.techTaskWaitingPart.tr(),
          icon: AppIcons.circlePause,
          onPressed: () => showAppFloatingSheet<void>(
            context,
            builder: (sheetContext) => TechWorkingPartSheetWidget(
              initialPart: LocaleKeys.techSampleAngleValve.tr(),
              options: _bringOptions(residentName),
              onPausePressed: () {
                Navigator.pop(sheetContext);
                context.go(TechRoutes.tasks);
              },
              onCancelPressed: () => Navigator.pop(sheetContext),
            ),
          ),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.techTaskFinish.tr(),
          icon: AppIcons.flag,
          onPressed: () => context.push(TechRoutes.done(taskId)),
        ),
      ),
    );
  }
}

abstract final class TechRoutes {
  static const String tasks = '/tech/tasks';
  static const String schedule = '/tech/schedule';
  static const String idParam = 'id';
  static const String stageQuery = 'stage';
  static const String taskSegment = 'task/:$idParam';
  static const String workingSegment = 'working/:$idParam';
  static const String doneSegment = 'done/:$idParam';
  static const String blockedSegment = 'blocked/:$idParam';
  static const String noAnswerSegment = 'no-answer/:$idParam';
  static const String deliverySegment = 'delivery/:$idParam';
  static const String cleaningSegment = 'cleaning/:$idParam';
  static const String faultSegment = 'fault';
  static const String fault = '$tasks/$faultSegment';

  static String task(String id,
          {TechTaskStage stage = TechTaskStage.assigned}) =>
      stage == TechTaskStage.assigned
          ? '$tasks/task/$id'
          : '$tasks/task/$id?$stageQuery=${stage.queryValue}';

  static String scheduleTask(String id) => '$schedule/task/$id';

  static String working(String id) => '$tasks/working/$id';

  static String done(String id) => '$tasks/done/$id';

  static String blocked(String id) => '$tasks/blocked/$id';

  static String noAnswer(String id) => '$tasks/no-answer/$id';

  static String delivery(String id) => '$tasks/delivery/$id';

  static String cleaning(String id) => '$tasks/cleaning/$id';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'more':
        return const StaffMoreScreen(role: StaffRole.tech);
      case 'tasks':
        return AppEnv.hasBackend
            ? const StaffTechTasksScreen()
            : const TechTasksScreen();
      case 'schedule':
        return AppEnv.hasBackend
            ? const StaffTechScheduleScreen()
            : const TechScheduleScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    if (segment != 'tasks' && segment != 'schedule') return const [];
    return [
      GoRoute(
        path: taskSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? StaffTechTaskScreen(taskId: state.pathParameters[idParam] ?? '')
            : TechTaskScreen(
                taskId: state.pathParameters[idParam] ?? '',
                stage: TechTaskStage.fromQuery(
                    state.uri.queryParameters[stageQuery]),
              ),
      ),
      if (segment == 'tasks')
        GoRoute(
          path: workingSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffTechWorkingScreen(
                  taskId: state.pathParameters[idParam] ?? '')
              : TechWorkingScreen(taskId: state.pathParameters[idParam] ?? ''),
        ),
      if (segment == 'tasks')
        GoRoute(
          path: faultSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? const StaffTechFaultScreen()
              : const TechFaultScreen(),
        ),
      if (segment == 'tasks')
        GoRoute(
          path: doneSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffTechDoneScreen(taskId: state.pathParameters[idParam] ?? '')
              : TechDoneScreen(taskId: state.pathParameters[idParam] ?? ''),
        ),
      if (segment == 'tasks')
        GoRoute(
          path: blockedSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffTechBlockedScreen(
                  taskId: state.pathParameters[idParam] ?? '')
              : TechBlockedScreen(taskId: state.pathParameters[idParam] ?? ''),
        ),
      if (segment == 'tasks')
        GoRoute(
          path: noAnswerSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffTechNoAnswerScreen(
                  taskId: state.pathParameters[idParam] ?? '')
              : TechNoAnswerScreen(taskId: state.pathParameters[idParam] ?? ''),
        ),
      if (segment == 'tasks')
        GoRoute(
          path: deliverySegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffTechDeliveryScreen(
                  taskId: state.pathParameters[idParam] ?? '')
              : TechDeliveryScreen(taskId: state.pathParameters[idParam] ?? ''),
        ),
      if (segment == 'tasks')
        GoRoute(
          path: cleaningSegment,
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) => AppEnv.hasBackend
              ? StaffTechCleaningScreen(
                  taskId: state.pathParameters[idParam] ?? '')
              : TechCleaningScreen(taskId: state.pathParameters[idParam] ?? ''),
        ),
    ];
  }
}

class TechBlockedBody extends StatelessWidget {
  const TechBlockedBody(
      {super.key,
      required this.reasons,
      required this.initialPart,
      this.onReasonChanged,
      this.partController,
      this.noteController});

  final List<AppChoiceData> reasons;
  final String initialPart;
  final ValueChanged<int>? onReasonChanged;
  final TextEditingController? partController;
  final TextEditingController? noteController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppChoiceList(choices: reasons, onChanged: onReasonChanged),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: LocaleKeys.techBlockedPartLabel.tr(),
                  icon: AppIcons.search,
                  controller: partController,
                  initialValue: initialPart,
                  helper: LocaleKeys.techBlockedPartHelper.tr(),
                ),
                Gap.h16,
                AppNoteField(
                  label: LocaleKeys.techBlockedNote.tr(),
                  hint: LocaleKeys.techBlockedNoteHint.tr(),
                  controller: noteController,
                  isOnCard: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TechCleaningBody extends StatelessWidget {
  const TechCleaningBody({
    super.key,
    required this.placeName,
    required this.progressLine,
    required this.items,
    this.onItemDone,
  });

  final String placeName;
  final String progressLine;
  final List<TechCleaningItemEntity> items;
  final ValueChanged<int>? onItemDone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSummaryCard(title: placeName, line: progressLine),
          AppSectionHeader(title: LocaleKeys.techCleaningRemaining.tr()),
          AppSpacedColumn(children: [
            for (var index = 0; index < items.length; index++)
              TechCleaningItemRowWidget(
                item: items[index],
                onDone: onItemDone == null ? null : () => onItemDone!(index),
              ),
          ]),
        ],
      ),
    );
  }
}

class TechCleaningItemRowWidget extends StatelessWidget {
  const TechCleaningItemRowWidget({super.key, required this.item, this.onDone});

  final TechCleaningItemEntity item;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    return AppListRowCard(
      leading: AppRoutePointMarker(
        state:
            item.isDone ? AppRoutePointState.done : AppRoutePointState.remaining,
        number: item.number,
        size: AppSizes.avatar,
      ),
      title: item.title,
      subtitle: item.line,
      showsChevron: false,
      trailing: item.isPostponed
          ? AppStatusChip(
              icon: AppIcons.clock,
              label: LocaleKeys.techCleaningPostponed.tr())
          : item.isDone
              ? AppStatusChip(
                  icon: AppIcons.check,
                  label: LocaleKeys.techCleaningMarkDone.tr())
              : AppSmallPillButton(
                  label: LocaleKeys.techCleaningMarkDone.tr(),
                  icon: AppIcons.check,
                  onPressed: onDone ?? () {}),
    );
  }
}

class TechDeliveryBody extends StatelessWidget {
  const TechDeliveryBody({
    super.key,
    required this.title,
    required this.line,
    required this.facts,
    required this.residentLetter,
    required this.residentName,
    this.onCallPressed,
  });

  final String title;
  final String line;
  final List<AppInfoLineData> facts;
  final String residentLetter;
  final String residentName;
  final VoidCallback? onCallPressed;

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
                AppStatusChip(
                    icon: AppIcons.package,
                    label: LocaleKeys.techDeliveryWaitingPickup.tr()),
                Gap.h12,
                Text(title, style: AppTextStyles.title.tint(palette.text)),
                Gap.h8,
                Text(line,
                    style: AppTextStyles.body.tint(palette.textSecondary)),
                Gap.h16,
                AppInfoList(lines: facts),
              ],
            ),
          ),
          Gap.h12,
          TechResidentRowWidget(
            letter: residentLetter,
            name: residentName,
            onCallPressed: onCallPressed,
          ),
        ],
      ),
    );
  }
}

class TechDoneBody extends StatelessWidget {
  const TechDoneBody(
      {super.key,
      required this.outcomes,
      this.onOutcomeChanged,
      this.noteController});

  final List<AppChoiceData> outcomes;
  final ValueChanged<int>? onOutcomeChanged;
  final TextEditingController? noteController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppChoiceList(choices: outcomes, onChanged: onOutcomeChanged),
          Gap.h12,
          AppCard(
            child: AppNoteField(
              label: LocaleKeys.techDoneNote.tr(),
              hint: LocaleKeys.techDoneNoteHint.tr(),
              controller: noteController,
              isOnCard: true,
            ),
          ),
        ],
      ),
    );
  }
}

class TechFaultBody extends StatelessWidget {
  const TechFaultBody(
      {super.key,
      required this.types,
      required this.initialPlace,
      this.onAddPhotoPressed,
      this.onTypeChanged,
      this.placeController,
    this.onPlacePressed,
      this.descriptionController,
      this.onUrgentChanged,
      this.photoAttached = false});

  final List<String> types;
  final String initialPlace;
  final VoidCallback? onAddPhotoPressed;
  final ValueChanged<int>? onTypeChanged;
  final TextEditingController? placeController;
  final VoidCallback? onPlacePressed;
  final TextEditingController? descriptionController;
  final ValueChanged<bool>? onUrgentChanged;
  final bool photoAttached;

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
                Text(LocaleKeys.techFaultType.tr(),
                    style: AppTextStyles.label.tint(palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: types, isOnCard: true, onSelected: onTypeChanged),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.techFaultPlace.tr(),
                  icon: AppIcons.mapPin,
                  controller: placeController,
                  initialValue: initialPlace,
                  helper: LocaleKeys.techFaultPlaceHelper.tr(),
                  isReadOnly: onPlacePressed != null,
                  onTap: onPlacePressed,
                ),
              ],
            ),
          ),
          Gap.h12,
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppNoteField(
                  label: LocaleKeys.techFaultWhatSeen.tr(),
                  hint: LocaleKeys.techFaultWhatSeenHint.tr(),
                  controller: descriptionController,
                  isOnCard: true,
                ),
                Gap.h8,
                AppSelectableToggleRow(
                    title: LocaleKeys.techFaultUrgent.tr(),
                    line: LocaleKeys.techFaultUrgentLine.tr(),
                    onChanged: onUrgentChanged),
              ],
            ),
          ),
          Gap.h12,
          AppListRowCard(
            icon: photoAttached ? AppIcons.circleCheck : AppIcons.camera,
            title: LocaleKeys.techFaultAddPhoto.tr(),
            subtitle: photoAttached
                ? LocaleKeys.techBackendPhotoAttached.tr()
                : LocaleKeys.techFaultOptional.tr(),
            onTap: onAddPhotoPressed,
          ),
        ],
      ),
    );
  }
}

class TechNoAnswerBody extends StatelessWidget {
  const TechNoAnswerBody(
      {super.key,
      required this.title,
      required this.line,
      required this.reasons,
      this.onPhotoPressed,
      this.onReasonChanged,
      this.photoAttached = false});

  final String title;
  final String line;
  final List<AppChoiceData> reasons;
  final VoidCallback? onPhotoPressed;
  final ValueChanged<int>? onReasonChanged;
  final bool photoAttached;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TechNoAnswerSummaryCardWidget(title: title, line: line),
          Gap.h24,
          Text(LocaleKeys.techNoAnswerWhatHappened.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppChoiceList(choices: reasons, onChanged: onReasonChanged),
          Gap.h12,
          AppListRowCard(
            icon: photoAttached ? AppIcons.circleCheck : AppIcons.camera,
            title: LocaleKeys.techNoAnswerDoorPhoto.tr(),
            subtitle: photoAttached
                ? LocaleKeys.techBackendPhotoAttached.tr()
                : LocaleKeys.techNoAnswerOptional.tr(),
            onTap: onPhotoPressed,
          ),
        ],
      ),
    );
  }
}

class TechNoAnswerSummaryCardWidget extends StatelessWidget {
  const TechNoAnswerSummaryCardWidget(
      {super.key, required this.title, required this.line});

  final String title;
  final String line;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppStatusChip(
              icon: AppIcons.phoneMissed,
              label: LocaleKeys.techNoAnswerMissedCalls.tr()),
          Gap.h12,
          Text(title, style: AppTextStyles.section.tint(palette.text)),
          Gap.h4,
          Text(line,
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
        ],
      ),
    );
  }
}

class TechScheduleBody extends StatelessWidget {
  const TechScheduleBody({
    super.key,
    required this.shiftLine,
    required this.days,
    required this.tasks,
    this.onTaskPressed,
    this.onDaySelected,
    this.initialDayIndex = 0,
  });

  final String shiftLine;
  final List<String> days;
  final List<TechTaskEntity> tasks;
  final ValueChanged<TechTaskEntity>? onTaskPressed;
  final ValueChanged<int>? onDaySelected;
  final int initialDayIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.techScheduleTitle.tr(), subtitle: shiftLine),
        AppSelectableFilterChipRow(
            labels: days,
            initialIndex: initialDayIndex,
            onSelected: onDaySelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final task in tasks)
                AppListRowCard(
                  icon: task.icon,
                  title: task.title,
                  subtitle: task.line,
                  trailing: AppRowTimeTrailing(time: task.time),
                  onTap:
                      onTaskPressed == null ? null : () => onTaskPressed!(task),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class TechResidentRowWidget extends StatelessWidget {
  const TechResidentRowWidget(
      {super.key,
      required this.letter,
      required this.name,
      this.onCallPressed});

  final String letter;
  final String name;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return AppListRowCard(
      letter: letter,
      title: name,
      subtitle: LocaleKeys.techTaskResidentOwner.tr(),
      trailing: AppSmallPillButton(
        label: LocaleKeys.commonCall.tr(),
        icon: AppIcons.phone,
        onPressed: onCallPressed ?? () {},
      ),
    );
  }
}

class TechTaskBody extends StatelessWidget {
  const TechTaskBody({
    super.key,
    required this.reference,
    required this.title,
    required this.description,
    required this.facts,
    required this.residentLetter,
    required this.residentName,
    this.onCallPressed,
    this.onPhotosPressed,
    this.photosLabel,
  });

  final String reference;
  final String title;
  final String description;
  final List<AppInfoLineData> facts;
  final String residentLetter;
  final String residentName;
  final VoidCallback? onCallPressed;
  final VoidCallback? onPhotosPressed;
  final String? photosLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDetailCard(
            chipIcon: AppIcons.wrench,
            chipLabel: ltrIsolate(reference),
            title: title,
            description: description,
            facts: facts,
          ),
          Gap.h12,
          TechResidentRowWidget(
              letter: residentLetter,
              name: residentName,
              onCallPressed: onCallPressed),
          if (photosLabel case final label?) ...[
            Gap.h8,
            AppListRowCard(
              icon: AppIcons.images,
              title: label,
              subtitle: LocaleKeys.techTaskTapToView.tr(),
              onTap: onPhotosPressed,
            ),
          ],
        ],
      ),
    );
  }
}

class TechTaskStartSheetWidget extends StatelessWidget {
  const TechTaskStartSheetWidget({
    super.key,
    required this.placeName,
    required this.accessOptions,
    this.onAddPhotoPressed,
    this.onStartPressed,
    this.onResidentAbsentPressed,
    this.onAccessChanged,
    this.photoAttached = false,
  });

  final String placeName;
  final List<AppChoiceData> accessOptions;
  final VoidCallback? onAddPhotoPressed;
  final VoidCallback? onStartPressed;
  final VoidCallback? onResidentAbsentPressed;
  final ValueChanged<int>? onAccessChanged;
  final bool photoAttached;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.techTaskStartTitle.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(placeName,
            style: AppTextStyles.secondary.tint(palette.textSecondary)),
        Gap.h16,
        AppChoiceList(
            choices: accessOptions, isOnCard: true, onChanged: onAccessChanged),
        Gap.h12,
        AppSheetActionRow(
            icon: photoAttached ? AppIcons.circleCheck : AppIcons.camera,
            label: photoAttached
                ? LocaleKeys.techBackendPhotoAttached.tr()
                : LocaleKeys.techTaskAddPhoto.tr(),
            onTap: onAddPhotoPressed),
        Gap.h16,
        AppPrimaryButton(
            label: LocaleKeys.techTaskStartWork.tr(),
            icon: AppIcons.play,
            onPressed: onStartPressed),
        Gap.h8,
        Center(
          child: AppTextLink(
              label: LocaleKeys.techTaskResidentAbsent.tr(),
              onPressed: onResidentAbsentPressed ?? () {}),
        ),
      ],
    );
  }
}

class TechTasksAvailabilitySheetWidget extends StatelessWidget {
  const TechTasksAvailabilitySheetWidget({
    super.key,
    required this.reasons,
    required this.line,
    this.onReasonChanged,
    this.onStopPressed,
    this.onCancelPressed,
  });

  final List<AppChoiceData> reasons;
  final String line;
  final ValueChanged<int>? onReasonChanged;
  final VoidCallback? onStopPressed;
  final VoidCallback? onCancelPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.techAvailabilityTitle.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(line, style: AppTextStyles.secondary.tint(palette.textSecondary)),
        Gap.h16,
        AppChoiceList(
          choices: reasons,
          isOnCard: true,
          onChanged: onReasonChanged,
        ),
        Gap.h20,
        AppPrimaryButton(
            label: LocaleKeys.techAvailabilityStop.tr(),
            icon: AppIcons.pause,
            onPressed: onStopPressed),
        Gap.h8,
        AppSecondaryButton(
            label: LocaleKeys.commonCancel.tr(),
            isOnCard: true,
            onPressed: onCancelPressed),
      ],
    );
  }
}

class TechTasksBody extends StatelessWidget {
  const TechTasksBody({
    super.key,
    required this.staffName,
    required this.postLine,
    required this.todayCount,
    required this.doneCount,
    this.currentTask,
    required this.laterTasks,
    this.onAvailabilityPressed,
    this.onTaskPressed,
    this.onTodayLongPressed,
    this.onDoneLongPressed,
    this.onReportFaultPressed,
  });

  final String staffName;
  final String postLine;
  final int todayCount;
  final int doneCount;

  /// Hidden when there is no task to do now.
  final TechTaskEntity? currentTask;
  final List<TechTaskEntity> laterTasks;
  final VoidCallback? onAvailabilityPressed;
  final ValueChanged<TechTaskEntity>? onTaskPressed;
  final VoidCallback? onTodayLongPressed;
  final VoidCallback? onDoneLongPressed;
  final VoidCallback? onReportFaultPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechTasksTopSheetWidget(
          staffName: staffName,
          postLine: postLine,
          todayCount: todayCount,
          doneCount: doneCount,
          onAvailabilityPressed: onAvailabilityPressed,
          onTodayLongPressed: onTodayLongPressed,
          onDoneLongPressed: onDoneLongPressed,
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (currentTask case final task?) ...[
                AppSectionHeader(title: LocaleKeys.techHomeCurrentTask.tr()),
                AppActionCard(
                  chipIcon: AppIcons.footprints,
                  chipLabel: task.time,
                  title: task.title,
                  line: task.line,
                  buttonLabel: LocaleKeys.techHomeOpenTask.tr(),
                  onPressed:
                      onTaskPressed == null ? null : () => onTaskPressed!(task),
                ),
              ],
              AppSectionHeader(title: LocaleKeys.techHomeRestOfDay.tr()),
              TechTasksLaterListWidget(
                  tasks: laterTasks, onTaskPressed: onTaskPressed),
              Gap.h12,
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppShortcutChip(
                  icon: AppIcons.triangleAlert,
                  label: LocaleKeys.techFaultTitle.tr(),
                  onTap: onReportFaultPressed,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class TechTasksLaterListWidget extends StatelessWidget {
  const TechTasksLaterListWidget(
      {super.key, required this.tasks, this.onTaskPressed});

  final List<TechTaskEntity> tasks;
  final ValueChanged<TechTaskEntity>? onTaskPressed;

  @override
  Widget build(BuildContext context) {
    return AppSpacedColumn(
      children: [
        for (final task in tasks)
          AppListRowCard(
            icon: task.icon,
            title: task.title,
            subtitle: task.line,
            trailing: AppRowTimeTrailing(time: task.time),
            onTap: onTaskPressed == null ? null : () => onTaskPressed!(task),
          ),
      ],
    );
  }
}

class TechTasksTopSheetWidget extends StatelessWidget {
  const TechTasksTopSheetWidget({
    super.key,
    required this.staffName,
    required this.postLine,
    required this.todayCount,
    required this.doneCount,
    this.onAvailabilityPressed,
    this.onTodayLongPressed,
    this.onDoneLongPressed,
  });

  final String staffName;
  final String postLine;
  final int todayCount;
  final int doneCount;
  final VoidCallback? onAvailabilityPressed;
  final VoidCallback? onTodayLongPressed;
  final VoidCallback? onDoneLongPressed;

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
            line: postLine,
            trailingAction: AppDotPillButton(
              label: LocaleKeys.techHomeAvailable.tr(),
              onPressed: onAvailabilityPressed,
            ),
          ),
          Gap.h24,
          AppLimeTilePair(
            startTile: GestureDetector(
              onLongPress: onTodayLongPressed,
              child: AppLimeTile(
                  number: '$todayCount',
                  label: LocaleKeys.techHomeTodayTasks.tr()),
            ),
            endTile: GestureDetector(
              onLongPress: onDoneLongPressed,
              child: AppLimeTile(
                  number: '$doneCount', label: LocaleKeys.techHomeDone.tr()),
            ),
          ),
        ],
      ),
    );
  }
}

class TechWorkingBody extends StatelessWidget {
  const TechWorkingBody({
    super.key,
    required this.workingSince,
    required this.title,
    required this.description,
    required this.facts,
    required this.residentLetter,
    required this.residentName,
    this.onCallPressed,
  });

  final String workingSince;
  final String title;
  final String description;
  final List<AppInfoLineData> facts;
  final String residentLetter;
  final String residentName;
  final VoidCallback? onCallPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDetailCard(
            chipIcon: AppIcons.timer,
            chipLabel: workingSince,
            title: title,
            description: description,
            facts: facts,
          ),
          Gap.h12,
          TechResidentRowWidget(
              letter: residentLetter,
              name: residentName,
              onCallPressed: onCallPressed),
        ],
      ),
    );
  }
}

class TechWorkingPartSheetWidget extends StatelessWidget {
  const TechWorkingPartSheetWidget({
    super.key,
    required this.initialPart,
    required this.options,
    this.onPausePressed,
    this.onCancelPressed,
    this.partController,
    this.onBringerChanged,
  });

  final String initialPart;
  final List<AppChoiceData> options;
  final VoidCallback? onPausePressed;
  final VoidCallback? onCancelPressed;
  final TextEditingController? partController;
  final ValueChanged<int>? onBringerChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.techTaskWaitingPart.tr(),
            style: AppTextStyles.section.tint(palette.text)),
        Gap.h4,
        Text(LocaleKeys.techTaskWaitingLine.tr(),
            style: AppTextStyles.secondary.tint(palette.textSecondary)),
        Gap.h16,
        AppTextField(
            label: LocaleKeys.techTaskPartLabel.tr(),
            icon: AppIcons.wrench,
            controller: partController,
            initialValue: initialPart),
        Gap.h16,
        Text(LocaleKeys.techTaskWhoBrings.tr(),
            style: AppTextStyles.label.tint(palette.textSecondary)),
        Gap.h8,
        AppChoiceList(
            choices: options, isOnCard: true, onChanged: onBringerChanged),
        Gap.h20,
        AppPrimaryButton(
            label: LocaleKeys.techTaskPause.tr(),
            icon: AppIcons.circlePause,
            onPressed: onPausePressed),
        Gap.h8,
        AppSecondaryButton(
            label: LocaleKeys.commonCancel.tr(),
            isOnCard: true,
            onPressed: onCancelPressed),
      ],
    );
  }
}
