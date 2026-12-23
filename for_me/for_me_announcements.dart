import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/errors/failure_message.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/helpers/pick_photo.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/network/storage_files.dart';
import 'package:kmpndi_staff/core/presentation/selection_cubit.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_search.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_backend_action.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_data.dart';
import 'package:kmpndi_staff/core/widgets/app_filter_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_icon_circle.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_ltr_text.dart';
import 'package:kmpndi_staff/core/widgets/app_memory_photo_viewer_screen.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_note_field.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_pressable.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_chip_wrap.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_selection_card_list.dart';
import 'package:kmpndi_staff/core/widgets/app_selection_card.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_storage_photo.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/gate/presentation/screens/staff_gate_notifications_screen.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';

/// Everything the Announcements feature needs, created on first use.
void registerAnnouncementsFeature() {
  serviceLocator
    ..registerLazySingleton<AnnouncementsRemoteDataSource>(
      () => AnnouncementsRemoteDataSourceImpl(
          serviceLocator<RpcClient>(), serviceLocator<StorageFiles>()),
    )
    ..registerLazySingleton<AnnouncementsRepository>(
      () => AnnouncementsRepositoryImpl(
          serviceLocator<AnnouncementsRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetAnnouncementsHome(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(
        () => GetAnnouncements(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(() =>
        CountAnnouncementAudience(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(
        () => PublishNewAnnouncement(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(
        () => PublishAnnouncementNow(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(
        () => GetAnnouncementZones(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(() => GetAnnouncementTargetsUseCase(
        serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(() => GetAnnouncementDetailUseCase(
        serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(() =>
        PostAnnouncementUseCase(serviceLocator<AnnouncementsRepository>()))
    ..registerLazySingleton(() => PutAnnouncementPublishedUseCase(
        serviceLocator<AnnouncementsRepository>()));
}

class AnnouncementAudienceEntity {
  const AnnouncementAudienceEntity({
    required this.kind,
    required this.label,
    required this.memberCount,
    this.targetId,
    this.unitIds = const [],
  });

  final String kind;
  final String label;
  final int memberCount;
  final int? targetId;
  final List<int> unitIds;
}

/// `announcements_home`.
class AnnouncementsHomeEntity extends Equatable {
  const AnnouncementsHomeEntity({
    this.scheduledCount = 0,
    this.readRate = 0,
    this.nextId,
    this.nextSubject,
    this.nextSendAt,
    this.nextRecipients,
    this.publishedCount = 0,
    this.recentPublished = const [],
  });

  final int scheduledCount;

  /// Percent.
  final int readRate;
  final int? nextId;
  final String? nextSubject;
  final DateTime? nextSendAt;
  final int? nextRecipients;
  final int publishedCount;
  final List<AnnouncementRowEntity> recentPublished;

  @override
  List<Object?> get props =>
      [scheduledCount, readRate, nextId, publishedCount, recentPublished];
}

/// The filters of `announcements_list`.
enum AnnouncementsFilter {
  published('published'),
  scheduled('scheduled'),
  drafts('drafts');

  const AnnouncementsFilter(this.code);

  final String code;
}

/// A row of `announcements_list`.
class AnnouncementRowEntity extends Equatable {
  const AnnouncementRowEntity({
    required this.id,
    required this.typeCode,
    required this.subject,
    this.status,
    this.sendAt,
    this.publishedAt,
    this.recipientCount = 0,
    this.readRate = 0,
    this.readCount = 0,
  });

  final int id;

  /// alert, event, maintenance or general.
  final String typeCode;
  final String subject;
  final String? status;
  final DateTime? sendAt;
  final DateTime? publishedAt;
  final int recipientCount;
  final int readRate;
  final int readCount;

  @override
  List<Object?> get props => [id, status, readRate];
}

class AnnouncementZoneEntity extends Equatable {
  const AnnouncementZoneEntity({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.compoundId,
  });

  final int id;
  final String nameEn;
  final String nameAr;
  final int compoundId;

  String displayName(String languageCode) => languageCode == 'en'
      ? (nameEn.isNotEmpty ? nameEn : nameAr)
      : (nameAr.isNotEmpty ? nameAr : nameEn);

  @override
  List<Object?> get props => [id, nameEn, nameAr, compoundId];
}

class AnnouncementDetailEntity {
  const AnnouncementDetailEntity({
    required this.id,
    required this.typeCode,
    required this.status,
    required this.subjectAr,
    required this.subjectEn,
    required this.bodyAr,
    required this.bodyEn,
    required this.audienceKind,
    required this.recipientCount,
    required this.readCount,
    required this.readers,
    this.coverPath,
    this.createdAt,
    this.sendAt,
    this.publishedAt,
    this.zoneNameAr,
    this.zoneNameEn,
    this.buildingNumber,
    this.unitNames = const [],
  });

  final int id;
  final String typeCode;
  final String status;
  final String subjectAr;
  final String subjectEn;
  final String bodyAr;
  final String bodyEn;
  final String audienceKind;
  final int recipientCount;
  final int readCount;
  final List<AnnouncementReaderEntity> readers;
  final String? coverPath;
  final DateTime? createdAt;
  final DateTime? sendAt;
  final DateTime? publishedAt;
  final String? zoneNameAr;
  final String? zoneNameEn;
  final String? buildingNumber;
  final List<String> unitNames;
}

class AnnouncementReaderEntity {
  const AnnouncementReaderEntity({
    required this.nameAr,
    required this.nameEn,
    this.readAt,
  });

  final String nameAr;
  final String nameEn;
  final DateTime? readAt;
}

class AnnouncementTargetsEntity {
  const AnnouncementTargetsEntity({
    required this.allCount,
    required this.ownersCount,
    required this.tenantsCount,
    required this.zones,
    required this.buildings,
  });

  final int allCount;
  final int ownersCount;
  final int tenantsCount;
  final List<AnnouncementZoneTargetEntity> zones;
  final List<AnnouncementBuildingTargetEntity> buildings;
}

class AnnouncementZoneTargetEntity {
  const AnnouncementZoneTargetEntity({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.buildingCount,
    required this.memberCount,
  });

  final int id;
  final String nameAr;
  final String nameEn;
  final int buildingCount;
  final int memberCount;
}

class AnnouncementBuildingTargetEntity {
  const AnnouncementBuildingTargetEntity({
    required this.id,
    required this.number,
    required this.zoneNameAr,
    required this.zoneNameEn,
    required this.memberCount,
    required this.units,
  });

  final int id;
  final String number;
  final String zoneNameAr;
  final String zoneNameEn;
  final int memberCount;
  final List<AnnouncementUnitTargetEntity> units;
}

class AnnouncementUnitTargetEntity {
  const AnnouncementUnitTargetEntity({
    required this.id,
    required this.name,
    required this.memberCount,
  });

  final int id;
  final String name;
  final int memberCount;
}

class AnnouncementsPostEntity {
  const AnnouncementsPostEntity(
      {required this.id,
      required this.icon,
      required this.title,
      required this.line});

  final String id;
  final IconData icon;
  final String title;
  final String line;
}

abstract interface class AnnouncementsRepository {
  /// announcements_home figures.
  ResultFuture<AnnouncementsHomeEntity> getHome(int compoundId);

  /// announcements_list: published, scheduled or drafts.
  ResultFuture<List<AnnouncementRowEntity>> getList(
      {required int compoundId, required AnnouncementsFilter filter});

  /// audience_count for all, zone, building, owners or tenants.
  ResultFuture<int> countAudience(
      {required int compoundId, required String audienceKind, int? audienceId});

  /// save_announcement as a draft, then publish_announcement or schedule_announcement.
  ResultVoid publishNew(
      {required int compoundId,
      required String typeCode,
      required String subject,
      required String body,
      required String audienceKind,
      int? audienceId,
      DateTime? sendAt});

  /// publish_now for a draft or scheduled announcement.
  ResultVoid publishNow(int id);

  /// mp_list_zones: zones of the compound.
  ResultFuture<List<AnnouncementZoneEntity>> getZones(int compoundId);

  ResultFuture<AnnouncementTargetsEntity> getTargets(int compoundId);

  ResultFuture<AnnouncementDetailEntity> getDetail(int id);

  ResultVoid postAnnouncement({
    required int compoundId,
    required String typeCode,
    required String subject,
    required String body,
    required AnnouncementAudienceEntity audience,
    DateTime? sendAt,
    Uint8List? photoBytes,
  });
}

class CountAnnouncementAudienceParams extends Equatable {
  const CountAnnouncementAudienceParams({
    required this.compoundId,
    required this.audienceKind,
    this.audienceId,
  });

  final int compoundId;
  final String audienceKind;
  final int? audienceId;

  @override
  List<Object?> get props => [compoundId, audienceKind, audienceId];
}

/// audience_count for all, zone, building, owners or tenants.
class CountAnnouncementAudience
    extends UseCase<int, CountAnnouncementAudienceParams> {
  const CountAnnouncementAudience(this._repository);

  final AnnouncementsRepository _repository;

  @override
  ResultFuture<int> call(CountAnnouncementAudienceParams params) =>
      _repository.countAudience(
          compoundId: params.compoundId,
          audienceKind: params.audienceKind,
          audienceId: params.audienceId);
}

class GetAnnouncementDetailUseCase
    extends UseCase<AnnouncementDetailEntity, int> {
  const GetAnnouncementDetailUseCase(this.announcementsRepository);

  final AnnouncementsRepository announcementsRepository;

  @override
  ResultFuture<AnnouncementDetailEntity> call(int params) =>
      announcementsRepository.getDetail(params);
}

class GetAnnouncementTargetsUseCase
    extends UseCase<AnnouncementTargetsEntity, int> {
  const GetAnnouncementTargetsUseCase(this.announcementsRepository);

  final AnnouncementsRepository announcementsRepository;

  @override
  ResultFuture<AnnouncementTargetsEntity> call(int params) =>
      announcementsRepository.getTargets(params);
}

/// mp_list_zones: zones of the compound.
class GetAnnouncementZones extends UseCase<List<AnnouncementZoneEntity>, int> {
  const GetAnnouncementZones(this._repository);

  final AnnouncementsRepository _repository;

  @override
  ResultFuture<List<AnnouncementZoneEntity>> call(int params) =>
      _repository.getZones(params);
}

class GetAnnouncementsParams extends Equatable {
  const GetAnnouncementsParams({
    required this.compoundId,
    required this.filter,
  });

  final int compoundId;
  final AnnouncementsFilter filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// announcements_list: published, scheduled or drafts.
class GetAnnouncements
    extends UseCase<List<AnnouncementRowEntity>, GetAnnouncementsParams> {
  const GetAnnouncements(this._repository);

  final AnnouncementsRepository _repository;

  @override
  ResultFuture<List<AnnouncementRowEntity>> call(
          GetAnnouncementsParams params) =>
      _repository.getList(compoundId: params.compoundId, filter: params.filter);
}

/// announcements_home figures.
class GetAnnouncementsHome extends UseCase<AnnouncementsHomeEntity, int> {
  const GetAnnouncementsHome(this._repository);

  final AnnouncementsRepository _repository;

  @override
  ResultFuture<AnnouncementsHomeEntity> call(int params) =>
      _repository.getHome(params);
}

class PostAnnouncementParams {
  const PostAnnouncementParams({
    required this.compoundId,
    required this.typeCode,
    required this.subject,
    required this.body,
    required this.audience,
    this.sendAt,
    this.photoBytes,
  });

  final int compoundId;
  final String typeCode;
  final String subject;
  final String body;
  final AnnouncementAudienceEntity audience;
  final DateTime? sendAt;
  final Uint8List? photoBytes;
}

class PostAnnouncementUseCase extends UseCase<void, PostAnnouncementParams> {
  const PostAnnouncementUseCase(this.announcementsRepository);

  final AnnouncementsRepository announcementsRepository;

  @override
  ResultVoid call(PostAnnouncementParams params) =>
      announcementsRepository.postAnnouncement(
        compoundId: params.compoundId,
        typeCode: params.typeCode,
        subject: params.subject,
        body: params.body,
        audience: params.audience,
        sendAt: params.sendAt,
        photoBytes: params.photoBytes,
      );
}

/// publish_now for a draft or scheduled announcement.
class PublishAnnouncementNow extends UseCase<void, int> {
  const PublishAnnouncementNow(this._repository);

  final AnnouncementsRepository _repository;

  @override
  ResultVoid call(int params) => _repository.publishNow(params);
}

class PublishNewAnnouncementParams extends Equatable {
  const PublishNewAnnouncementParams({
    required this.compoundId,
    required this.typeCode,
    required this.subject,
    required this.body,
    required this.audienceKind,
    this.audienceId,
    this.sendAt,
  });

  final int compoundId;
  final String typeCode;
  final String subject;
  final String body;
  final String audienceKind;
  final int? audienceId;
  final DateTime? sendAt;

  @override
  List<Object?> get props =>
      [compoundId, typeCode, subject, body, audienceKind, audienceId, sendAt];
}

/// save_announcement as a draft, then publish_announcement or schedule_announcement.
class PublishNewAnnouncement
    extends UseCase<void, PublishNewAnnouncementParams> {
  const PublishNewAnnouncement(this._repository);

  final AnnouncementsRepository _repository;

  @override
  ResultVoid call(PublishNewAnnouncementParams params) =>
      _repository.publishNew(
          compoundId: params.compoundId,
          typeCode: params.typeCode,
          subject: params.subject,
          body: params.body,
          audienceKind: params.audienceKind,
          audienceId: params.audienceId,
          sendAt: params.sendAt);
}

class PutAnnouncementPublishedUseCase extends UseCase<void, int> {
  const PutAnnouncementPublishedUseCase(this.announcementsRepository);

  final AnnouncementsRepository announcementsRepository;

  @override
  ResultVoid call(int params) => announcementsRepository.publishNow(params);
}

/// Calls of the Announcements feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class AnnouncementsRemoteDataSource {
  Future<AnnouncementsHomeEntity> getHome(int compoundId);

  Future<List<AnnouncementRowEntity>> getList(
      {required int compoundId, required AnnouncementsFilter filter});

  Future<int> countAudience(
      {required int compoundId, required String audienceKind, int? audienceId});

  Future<void> publishNew(
      {required int compoundId,
      required String typeCode,
      required String subject,
      required String body,
      required String audienceKind,
      int? audienceId,
      DateTime? sendAt});

  Future<void> publishNow(int id);

  Future<List<AnnouncementZoneEntity>> getZones(int compoundId);

  Future<AnnouncementTargetsEntity> getTargets(int compoundId);

  Future<AnnouncementDetailEntity> getDetail(int id);

  Future<void> postAnnouncement({
    required int compoundId,
    required String typeCode,
    required String subject,
    required String body,
    required AnnouncementAudienceEntity audience,
    DateTime? sendAt,
    Uint8List? photoBytes,
  });
}

/// Section W4-06 of the API guide (announcements).
class AnnouncementsRemoteDataSourceImpl
    implements AnnouncementsRemoteDataSource {
  AnnouncementsRemoteDataSourceImpl(this._rpc, this._storage);

  final RpcClient _rpc;
  final StorageFiles _storage;

  @override
  Future<AnnouncementsHomeEntity> getHome(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'announcements_home',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    final next = json.readMapOrNull('next_scheduled');
    final published = await getList(
        compoundId: compoundId, filter: AnnouncementsFilter.published);
    return AnnouncementsHomeEntity(
      scheduledCount: json.readIntOrNull('scheduled_count') ?? 0,
      readRate: json.readIntOrNull('read_rate') ?? 0,
      nextId: next?.readIntOrNull('id'),
      nextSubject: next?.findFirstString(
        const ['subject_a', 'subject', 'subject_e'],
        maxDepth: 0,
      ),
      nextSendAt: next?.readLocalDateTimeOrNull('send_at'),
      nextRecipients: next?.readIntOrNull('recipient_count'),
      publishedCount: json.readIntOrNull('published_count') ?? 0,
      recentPublished: published.take(5).toList(),
    );
  }

  @override
  Future<List<AnnouncementRowEntity>> getList({
    required int compoundId,
    required AnnouncementsFilter filter,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'announcements_list',
      {'p_compound_id': compoundId, 'p_filter': filter.code},
    );
    return [
      for (final row in rows)
        AnnouncementRowEntity(
          id: row.readIntOrNull('id') ?? 0,
          typeCode: row.readStringOrDefault('type_code', 'general'),
          subject: row.readStringOrNull('subject_a') ??
              row.readStringOrDefault('subject_e'),
          status: row.readStringOrNull('status'),
          sendAt: row.readLocalDateTimeOrNull('send_at'),
          publishedAt: row.readLocalDateTimeOrNull('published_at'),
          recipientCount: row.readIntOrNull('recipient_count') ?? 0,
          readRate: row.readIntOrNull('read_rate') ?? 0,
          readCount: row.readIntOrNull('read_count') ?? 0,
        ),
    ];
  }

  static DataMap _audienceOf(String audienceKind, int? audienceId) => {
        'kind': audienceKind,
        if (audienceId != null &&
            (audienceKind == 'zone' || audienceKind == 'building'))
          'id': audienceId,
      };

  @override
  Future<int> countAudience({
    required int compoundId,
    required String audienceKind,
    int? audienceId,
  }) async {
    final count = await _rpc.callRpcFunction('audience_count', {
      'p_compound_id': compoundId,
      'p_audience': _audienceOf(audienceKind, audienceId),
    });
    return count is num ? count.toInt() : 0;
  }

  @override
  Future<void> publishNew({
    required int compoundId,
    required String typeCode,
    required String subject,
    required String body,
    required String audienceKind,
    int? audienceId,
    DateTime? sendAt,
  }) async {
    final row = await _rpc.callRpcFunctionReturningObject('save_announcement', {
      'p_client_id': const Uuid().v7(),
      'p_compound_id': compoundId,
      'p_type_code': typeCode,
      'p_subject_a': subject.trim(),
      'p_subject_e': subject.trim(),
      'p_body_a': body.trim(),
      'p_body_e': body.trim(),
      'p_audience': _audienceOf(audienceKind, audienceId),
    });
    final id = row?.readIntOrNull('id');
    if (id == null) {
      throw const FormatException('save_announcement: no id returned');
    }
    if (sendAt != null) {
      await _rpc.callRpcFunction('schedule_announcement', {
        'p_id': id,
        'p_send_at': sendAt.toUtc().toIso8601String(),
      });
    } else {
      await _rpc.callRpcFunction('publish_announcement', {'p_id': id});
    }
  }

  @override
  Future<void> publishNow(int id) =>
      _rpc.callRpcFunction('publish_announcement', {'p_id': id});

  @override
  Future<List<AnnouncementZoneEntity>> getZones(int compoundId) async {
    final rows = await _rpc.callRpcFunctionReturningList(
      'mp_list_zones',
      {'p_compound_id': compoundId},
    );
    return [
      for (final row in rows)
        AnnouncementZoneEntity(
          id: row.readIntOrNull('id') ?? 0,
          nameEn: row.readStringOrDefault('name_e'),
          nameAr: row.readStringOrDefault('name_a'),
          compoundId: row.readIntOrNull('compound') ?? compoundId,
        ),
    ];
  }

  @override
  Future<AnnouncementTargetsEntity> getTargets(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'announcement_targets',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    return AnnouncementTargetsEntity(
      allCount: json.readIntOrNull('all_count') ?? 0,
      ownersCount: json.readIntOrNull('owners_count') ?? 0,
      tenantsCount: json.readIntOrNull('tenants_count') ?? 0,
      zones: [
        for (final zone in json.readListOfMaps('zones'))
          AnnouncementZoneTargetEntity(
            id: zone.readIntOrNull('id') ?? 0,
            nameAr: zone.readStringOrDefault('name_a'),
            nameEn: zone.readStringOrDefault('name_e'),
            buildingCount: zone.readIntOrNull('building_count') ?? 0,
            memberCount: zone.readIntOrNull('member_count') ?? 0,
          ),
      ],
      buildings: [
        for (final building in json.readListOfMaps('buildings'))
          AnnouncementBuildingTargetEntity(
            id: building.readIntOrNull('id') ?? 0,
            number: building.readStringOrDefault('number'),
            zoneNameAr: building.readStringOrDefault('zone_name_a'),
            zoneNameEn: building.readStringOrDefault('zone_name_e'),
            memberCount: building.readIntOrNull('member_count') ?? 0,
            units: [
              for (final unit in building.readListOfMaps('units'))
                AnnouncementUnitTargetEntity(
                  id: unit.readIntOrNull('id') ?? 0,
                  name: unit.readStringOrDefault('name'),
                  memberCount: unit.readIntOrNull('member_count') ?? 0,
                ),
            ],
          ),
      ],
    );
  }

  @override
  Future<AnnouncementDetailEntity> getDetail(int id) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'announcement_detail',
          {'p_id': id},
        ) ??
        const <String, dynamic>{};
    return AnnouncementDetailEntity(
      id: json.readIntOrNull('id') ?? id,
      typeCode: json.readStringOrDefault('type_code', 'general'),
      status: json.readStringOrDefault('status', 'draft'),
      subjectAr: json.readStringOrDefault('subject_a'),
      subjectEn: json.readStringOrDefault('subject_e'),
      bodyAr: json.readStringOrDefault('body_a'),
      bodyEn: json.readStringOrDefault('body_e'),
      audienceKind: json.readStringOrDefault('audience_kind', 'all'),
      recipientCount: json.readIntOrNull('recipient_count') ?? 0,
      readCount: json.readIntOrNull('read_count') ?? 0,
      coverPath: json.readStringOrNull('cover_path'),
      createdAt: json.readLocalDateTimeOrNull('created_at'),
      sendAt: json.readLocalDateTimeOrNull('send_at'),
      publishedAt: json.readLocalDateTimeOrNull('published_at'),
      zoneNameAr: json.readStringOrNull('zone_name_a'),
      zoneNameEn: json.readStringOrNull('zone_name_e'),
      buildingNumber: json.readStringOrNull('building_number'),
      unitNames: json.readListOfStrings('unit_names'),
      readers: [
        for (final reader in json.readListOfMaps('readers'))
          AnnouncementReaderEntity(
            nameAr: reader.readStringOrDefault('name_a'),
            nameEn: reader.readStringOrDefault('name_e'),
            readAt: reader.readLocalDateTimeOrNull('read_at'),
          ),
      ],
    );
  }

  @override
  Future<void> postAnnouncement({
    required int compoundId,
    required String typeCode,
    required String subject,
    required String body,
    required AnnouncementAudienceEntity audience,
    DateTime? sendAt,
    Uint8List? photoBytes,
  }) async {
    final coverPath = photoBytes == null
        ? null
        : await _storage.upload(
            bucket: StorageFiles.announcements,
            path: getAnnouncementCoverPath(
                compoundId: compoundId, fileId: const Uuid().v4()),
            bytes: photoBytes,
            contentType: 'image/jpeg',
          );
    final row = await _rpc.callRpcFunctionReturningObject('save_announcement', {
      'p_client_id': const Uuid().v7(),
      'p_compound_id': compoundId,
      'p_type_code': typeCode,
      'p_subject_a': subject.trim(),
      'p_subject_e': subject.trim(),
      'p_body_a': body.trim(),
      'p_body_e': body.trim(),
      'p_audience': getAnnouncementAudienceJson(audience),
      if (coverPath != null) 'p_cover_path': coverPath,
    });
    final id = row?.readIntOrNull('id');
    if (id == null) {
      throw const FormatException('save_announcement: no id returned');
    }
    if (sendAt != null) {
      await _rpc.callRpcFunction('schedule_announcement', {
        'p_id': id,
        'p_send_at': sendAt.toUtc().toIso8601String(),
      });
    } else {
      await _rpc.callRpcFunction('publish_announcement', {'p_id': id});
    }
  }
}

class AnnouncementsRepositoryImpl implements AnnouncementsRepository {
  AnnouncementsRepositoryImpl(this._remote);

  final AnnouncementsRemoteDataSource _remote;

  @override
  ResultFuture<AnnouncementsHomeEntity> getHome(int compoundId) =>
      runAndCatchFailure(() => _remote.getHome(compoundId));

  @override
  ResultFuture<List<AnnouncementRowEntity>> getList(
          {required int compoundId, required AnnouncementsFilter filter}) =>
      runAndCatchFailure(
          () => _remote.getList(compoundId: compoundId, filter: filter));

  @override
  ResultFuture<int> countAudience(
          {required int compoundId,
          required String audienceKind,
          int? audienceId}) =>
      runAndCatchFailure(() => _remote.countAudience(
          compoundId: compoundId,
          audienceKind: audienceKind,
          audienceId: audienceId));

  @override
  ResultVoid publishNew(
          {required int compoundId,
          required String typeCode,
          required String subject,
          required String body,
          required String audienceKind,
          int? audienceId,
          DateTime? sendAt}) =>
      runAndCatchFailure(() => _remote.publishNew(
          compoundId: compoundId,
          typeCode: typeCode,
          subject: subject,
          body: body,
          audienceKind: audienceKind,
          audienceId: audienceId,
          sendAt: sendAt));

  @override
  ResultVoid publishNow(int id) =>
      runAndCatchFailure(() => _remote.publishNow(id));

  @override
  ResultFuture<List<AnnouncementZoneEntity>> getZones(int compoundId) =>
      runAndCatchFailure(() => _remote.getZones(compoundId));

  @override
  ResultFuture<AnnouncementTargetsEntity> getTargets(int compoundId) =>
      runAndCatchFailure(() => _remote.getTargets(compoundId));

  @override
  ResultFuture<AnnouncementDetailEntity> getDetail(int id) =>
      runAndCatchFailure(() => _remote.getDetail(id));

  @override
  ResultVoid postAnnouncement({
    required int compoundId,
    required String typeCode,
    required String subject,
    required String body,
    required AnnouncementAudienceEntity audience,
    DateTime? sendAt,
    Uint8List? photoBytes,
  }) =>
      runAndCatchFailure(() => _remote.postAnnouncement(
            compoundId: compoundId,
            typeCode: typeCode,
            subject: subject,
            body: body,
            audience: audience,
            sendAt: sendAt,
            photoBytes: photoBytes,
          ));
}

const List<String> announcementTypeCodes = ['alert', 'event', 'maintenance'];

const List<String> announcementAudienceKinds = [
  'all',
  'zone',
  'building',
  'owners',
  'tenants',
];

const List<String> announcementWhenKinds = ['now', 'today', 'custom'];

String getAnnouncementTypeText(String typeCode) => switch (typeCode) {
      'alert' => LocaleKeys.announcementsNewAlert.tr(),
      'event' => LocaleKeys.announcementsNewEvent.tr(),
      'maintenance' => LocaleKeys.announcementsNewMaintenance.tr(),
      _ => LocaleKeys.announcementsComposeGeneral.tr(),
    };

IconData getAnnouncementTypeIcon(String typeCode) => switch (typeCode) {
      'alert' => AppIcons.triangleAlert,
      'event' => AppIcons.partyPopper,
      'maintenance' => AppIcons.wrench,
      _ => AppIcons.megaphone,
    };

AnnouncementAudienceEntity getAllResidentsAudience({int memberCount = 0}) =>
    AnnouncementAudienceEntity(
      kind: 'all',
      label: LocaleKeys.announcementsPickAll.tr(),
      memberCount: memberCount,
    );

Map<String, dynamic> getAnnouncementAudienceJson(
        AnnouncementAudienceEntity audience) =>
    {
      'kind': audience.kind,
      if (audience.targetId != null &&
          (audience.kind == 'zone' || audience.kind == 'building'))
        'id': audience.targetId,
      if (audience.kind == 'building' && audience.unitIds.isNotEmpty)
        'unit_ids': audience.unitIds,
    };

String getAnnouncementCoverPath({
  required int compoundId,
  required String fileId,
}) =>
    '$compoundId/announcements/$fileId.jpg';

String? getAnnouncementMissingFieldMessage({
  required String title,
  required String body,
  required DateTime? sendAt,
  required DateTime now,
}) {
  if (title.trim().isEmpty || body.trim().isEmpty) {
    return LocaleKeys.announcementsBackendTypeTitleAndText.tr();
  }
  if (sendAt != null && !sendAt.isAfter(now)) {
    return LocaleKeys.announcementsComposeTimeInPast.tr();
  }
  return null;
}

String getAnnouncementMomentText(DateTime moment, String languageCode) {
  final local = moment.toLocal();
  final now = DateTime.now();
  final isToday = local.year == now.year &&
      local.month == now.month &&
      local.day == now.day;
  final clock = formatClock(clockOf(local));
  return isToday
      ? LocaleKeys.announcementsWhenTodayAt.tr(namedArgs: {'time': clock})
      : '${dayAndDateOf(local, languageCode)} $clock';
}

String getAnnouncementWhenText({
  required String whenKind,
  required DateTime? sendAt,
  required String languageCode,
}) =>
    whenKind == 'now' || sendAt == null
        ? LocaleKeys.announcementsWhenNow.tr()
        : getAnnouncementMomentText(sendAt, languageCode);

String getAnnouncementWhenTitle(String whenKind) => switch (whenKind) {
      'today' => LocaleKeys.announcementsWhenToday.tr(),
      'custom' => LocaleKeys.announcementsWhenCustom.tr(),
      _ => LocaleKeys.announcementsWhenNow.tr(),
    };

String getAnnouncementWhenLine(String whenKind) => switch (whenKind) {
      'today' => LocaleKeys.announcementsWhenTodayLine.tr(),
      'custom' => LocaleKeys.announcementsWhenCustomLine.tr(),
      _ => LocaleKeys.announcementsWhenNowLine.tr(),
    };

IconData getAnnouncementWhenIcon(String whenKind) => switch (whenKind) {
      'today' => AppIcons.clock,
      'custom' => AppIcons.calendar,
      _ => AppIcons.send,
    };

DateTime getAnnouncementSendAt({
  required DateTime day,
  required TimeOfDay time,
}) =>
    DateTime(day.year, day.month, day.day, time.hour, time.minute);

String getMembersCountText(int count) => LocaleKeys.announcementsPickCount
    .tr(namedArgs: {'count': ltrIsolate('$count')});

String getAudienceKindTitle(String kind) => switch (kind) {
      'zone' => LocaleKeys.announcementsPickZone.tr(),
      'building' => LocaleKeys.announcementsPickBuilding.tr(),
      'owners' => LocaleKeys.announcementsPickOwners.tr(),
      'tenants' => LocaleKeys.announcementsPickTenants.tr(),
      _ => LocaleKeys.announcementsPickAll.tr(),
    };

IconData getAudienceKindIcon(String kind) => switch (kind) {
      'zone' => AppIcons.map,
      'building' => AppIcons.building,
      'owners' => AppIcons.keyRound,
      'tenants' => AppIcons.user,
      _ => AppIcons.users,
    };

String getAudienceKindLine(String kind, AnnouncementTargetsEntity targets) =>
    switch (kind) {
      'zone' => LocaleKeys.announcementsAudienceAreaLine.tr(),
      'building' => LocaleKeys.announcementsAudienceBuildingLine.tr(),
      'owners' => getMembersCountText(targets.ownersCount),
      'tenants' => getMembersCountText(targets.tenantsCount),
      _ => getMembersCountText(targets.allCount),
    };

String getZoneName(AnnouncementZoneTargetEntity zone, String languageCode) =>
    getLocalizedName(
        nameAr: zone.nameAr, nameEn: zone.nameEn, languageCode: languageCode);

String getLocalizedName({
  required String? nameAr,
  required String? nameEn,
  required String languageCode,
}) {
  final arabic = nameAr ?? '';
  final english = nameEn ?? '';
  return languageCode == 'en'
      ? (english.isNotEmpty ? english : arabic)
      : (arabic.isNotEmpty ? arabic : english);
}

String getZoneLine(AnnouncementZoneTargetEntity zone) =>
    LocaleKeys.announcementsPickZoneLine.tr(namedArgs: {
      'buildings': ltrIsolate('${zone.buildingCount}'),
      'count': ltrIsolate('${zone.memberCount}'),
    });

String getBuildingName(String number) =>
    LocaleKeys.announcementsPickBuildingName.tr(namedArgs: {'number': number});

String getBuildingLine(
        AnnouncementBuildingTargetEntity building, String languageCode) =>
    LocaleKeys.announcementsPickBuildingLine.tr(namedArgs: {
      'zone': getLocalizedName(
          nameAr: building.zoneNameAr,
          nameEn: building.zoneNameEn,
          languageCode: languageCode),
      'count': ltrIsolate('${building.memberCount}'),
    });

String getUnitLine(AnnouncementUnitTargetEntity unit) =>
    LocaleKeys.announcementsPickUnitLine
        .tr(namedArgs: {'count': ltrIsolate('${unit.memberCount}')});

List<AnnouncementUnitTargetEntity> getVisibleUnits(
  List<AnnouncementUnitTargetEntity> units,
  String query,
) {
  final text = query.trim().toLowerCase();
  if (text.isEmpty) return units;
  return [
    for (final unit in units)
      if (unit.name.toLowerCase().contains(text)) unit,
  ];
}

AnnouncementBuildingTargetEntity? getBuildingOf(
  AnnouncementTargetsEntity targets,
  int? buildingId,
) {
  for (final building in targets.buildings) {
    if (building.id == buildingId) return building;
  }
  return null;
}

AnnouncementZoneTargetEntity? getZoneOf(
  AnnouncementTargetsEntity targets,
  int? zoneId,
) {
  for (final zone in targets.zones) {
    if (zone.id == zoneId) return zone;
  }
  return null;
}

List<int> getToggledUnitIds(List<int> unitIds, int unitId) => [
      for (final id in unitIds)
        if (id != unitId) id,
      if (!unitIds.contains(unitId)) unitId,
    ];

AnnouncementAudienceEntity? getPickedAudience({
  required AnnouncementTargetsEntity targets,
  required String kind,
  required int? zoneId,
  required int? buildingId,
  required List<int> unitIds,
  required String languageCode,
}) {
  switch (kind) {
    case 'zone':
      final zone = getZoneOf(targets, zoneId);
      if (zone == null) return null;
      return AnnouncementAudienceEntity(
        kind: 'zone',
        targetId: zone.id,
        label: getZoneName(zone, languageCode),
        memberCount: zone.memberCount,
      );
    case 'building':
      final building = getBuildingOf(targets, buildingId);
      if (building == null) return null;
      final name = getBuildingName(building.number);
      final isWholeBuilding =
          unitIds.isEmpty || unitIds.length == building.units.length;
      return AnnouncementAudienceEntity(
        kind: 'building',
        targetId: building.id,
        unitIds: isWholeBuilding ? const [] : unitIds,
        label: isWholeBuilding
            ? name
            : LocaleKeys.announcementsPickUnitsChosen.tr(namedArgs: {
                'building': name,
                'count': ltrIsolate('${unitIds.length}'),
              }),
        memberCount: isWholeBuilding
            ? building.memberCount
            : building.units
                .where((unit) => unitIds.contains(unit.id))
                .fold(0, (sum, unit) => sum + unit.memberCount),
      );
    case 'owners':
      return AnnouncementAudienceEntity(
        kind: 'owners',
        label: LocaleKeys.announcementsPickOwners.tr(),
        memberCount: targets.ownersCount,
      );
    case 'tenants':
      return AnnouncementAudienceEntity(
        kind: 'tenants',
        label: LocaleKeys.announcementsPickTenants.tr(),
        memberCount: targets.tenantsCount,
      );
    default:
      return getAllResidentsAudience(memberCount: targets.allCount);
  }
}

String getAnnouncementSubject(
        AnnouncementDetailEntity detail, String languageCode) =>
    getLocalizedName(
        nameAr: detail.subjectAr,
        nameEn: detail.subjectEn,
        languageCode: languageCode);

String getAnnouncementBody(
        AnnouncementDetailEntity detail, String languageCode) =>
    getLocalizedName(
        nameAr: detail.bodyAr,
        nameEn: detail.bodyEn,
        languageCode: languageCode);

String getAnnouncementStatusText(String status) => switch (status) {
      'published' => LocaleKeys.announcementsDetailPublished.tr(),
      'scheduled' => LocaleKeys.announcementsDetailScheduled.tr(),
      _ => LocaleKeys.announcementsDetailDraft.tr(),
    };

String getAnnouncementAudienceText(
    AnnouncementDetailEntity detail, String languageCode) {
  switch (detail.audienceKind) {
    case 'zone':
      return getLocalizedName(
          nameAr: detail.zoneNameAr,
          nameEn: detail.zoneNameEn,
          languageCode: languageCode);
    case 'building':
      final name = getBuildingName(detail.buildingNumber ?? '');
      return detail.unitNames.isEmpty
          ? name
          : '$name: ${detail.unitNames.join('، ')}';
    default:
      return getAudienceKindTitle(detail.audienceKind);
  }
}

bool getIsAnnouncementPublished(AnnouncementDetailEntity detail) =>
    detail.status == 'published';

double getAnnouncementReadShare(AnnouncementDetailEntity detail) =>
    detail.recipientCount == 0
        ? 0
        : (detail.readCount / detail.recipientCount).clamp(0, 1).toDouble();

String getAnnouncementReadsText(AnnouncementDetailEntity detail) =>
    LocaleKeys.announcementsDetailReadsLine.tr(namedArgs: {
      'read': ltrIsolate('${detail.readCount}'),
      'total': ltrIsolate('${detail.recipientCount}'),
    });

String getAnnouncementReaderName(
        AnnouncementReaderEntity reader, String languageCode) =>
    getLocalizedName(
        nameAr: reader.nameAr,
        nameEn: reader.nameEn,
        languageCode: languageCode);

int getTotalReads(List<AnnouncementRowEntity> rows) =>
    rows.fold(0, (sum, row) => sum + row.readCount);

int getTotalRecipients(List<AnnouncementRowEntity> rows) =>
    rows.fold(0, (sum, row) => sum + row.recipientCount);

double getReadShare({required int reads, required int recipients}) =>
    recipients == 0 ? 0 : (reads / recipients).clamp(0, 1).toDouble();

String getReadPercentText({required int reads, required int recipients}) =>
    ltrIsolate(
        '${(getReadShare(reads: reads, recipients: recipients) * 100).round()}%');

String getReadsOfTotalText({required int reads, required int recipients}) =>
    LocaleKeys.announcementsDetailReadsLine.tr(namedArgs: {
      'read': ltrIsolate('$reads'),
      'total': ltrIsolate('$recipients'),
    });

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

class AnnouncementsDetailCubit extends Cubit<AnnouncementsDetailState> {
  AnnouncementsDetailCubit(
    this.getAnnouncementDetailUseCase,
    this.putAnnouncementPublishedUseCase, {
    required this.announcementId,
  }) : super(const AnnouncementsDetailInitialState());

  final GetAnnouncementDetailUseCase getAnnouncementDetailUseCase;
  final PutAnnouncementPublishedUseCase putAnnouncementPublishedUseCase;
  final int announcementId;

  Future<void> getDetail() async {
    if (state.detail == null) emit(const AnnouncementsDetailLoadingState());
    final result = await getAnnouncementDetailUseCase(announcementId);
    result.fold(
      (failure) => emit(AnnouncementsDetailFailureState(
          message: failure.toLocalizedMessage())),
      (detail) => emit(AnnouncementsDetailSuccessState(detail: detail)),
    );
  }

  Future<void> putPublished() async {
    emit(AnnouncementsDetailPublishLoadingState(detail: state.detail));
    final result = await putAnnouncementPublishedUseCase(announcementId);
    result.fold(
      (failure) => emit(AnnouncementsDetailPublishFailureState(
          message: failure.toLocalizedMessage(), detail: state.detail)),
      (_) =>
          emit(AnnouncementsDetailPublishSuccessState(detail: state.detail)),
    );
  }
}

sealed class AnnouncementsDetailState {
  const AnnouncementsDetailState({this.detail});

  final AnnouncementDetailEntity? detail;
}

final class AnnouncementsDetailInitialState extends AnnouncementsDetailState {
  const AnnouncementsDetailInitialState();
}

final class AnnouncementsDetailLoadingState extends AnnouncementsDetailState {
  const AnnouncementsDetailLoadingState();
}

final class AnnouncementsDetailSuccessState extends AnnouncementsDetailState {
  const AnnouncementsDetailSuccessState({required super.detail});
}

final class AnnouncementsDetailFailureState extends AnnouncementsDetailState {
  const AnnouncementsDetailFailureState({required this.message});

  final String message;
}

final class AnnouncementsDetailPublishLoadingState
    extends AnnouncementsDetailState {
  const AnnouncementsDetailPublishLoadingState({required super.detail});
}

final class AnnouncementsDetailPublishSuccessState
    extends AnnouncementsDetailState {
  const AnnouncementsDetailPublishSuccessState({required super.detail});
}

final class AnnouncementsDetailPublishFailureState
    extends AnnouncementsDetailState {
  const AnnouncementsDetailPublishFailureState(
      {required this.message, required super.detail});

  final String message;
}

class AnnouncementsNewCubit extends Cubit<AnnouncementsNewState> {
  AnnouncementsNewCubit(this.postAnnouncementUseCase)
      : super(AnnouncementsNewInitialState(
          typeCode: announcementTypeCodes.first,
          audience: getAllResidentsAudience(),
          whenKind: announcementWhenKinds.first,
        ));

  final PostAnnouncementUseCase postAnnouncementUseCase;

  final TextEditingController titleController = TextEditingController();
  final TextEditingController bodyController = TextEditingController();

  void selectType(String typeCode) => emit(AnnouncementsNewInitialState(
        typeCode: typeCode,
        audience: state.audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
        photoBytes: state.photoBytes,
      ));

  void putPhoto(Uint8List photoBytes) => emit(AnnouncementsNewInitialState(
        typeCode: state.typeCode,
        audience: state.audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
        photoBytes: photoBytes,
      ));

  void deletePhoto() => emit(AnnouncementsNewInitialState(
        typeCode: state.typeCode,
        audience: state.audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
      ));

  void putAudience(AnnouncementAudienceEntity audience) =>
      emit(AnnouncementsNewInitialState(
        typeCode: state.typeCode,
        audience: audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
        photoBytes: state.photoBytes,
      ));

  void putWhen({required String whenKind, DateTime? sendAt}) =>
      emit(AnnouncementsNewInitialState(
        typeCode: state.typeCode,
        audience: state.audience,
        whenKind: whenKind,
        sendAt: whenKind == 'now' ? null : sendAt,
        photoBytes: state.photoBytes,
      ));

  Future<void> postAnnouncement() async {
    final missingFieldMessage = getAnnouncementMissingFieldMessage(
      title: titleController.text,
      body: bodyController.text,
      sendAt: state.sendAt,
      now: DateTime.now(),
    );
    if (missingFieldMessage != null) {
      emit(AnnouncementsNewFailureState(
        message: missingFieldMessage,
        typeCode: state.typeCode,
        audience: state.audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
        photoBytes: state.photoBytes,
      ));
      return;
    }
    emit(AnnouncementsNewLoadingState(
      typeCode: state.typeCode,
      audience: state.audience,
      whenKind: state.whenKind,
      sendAt: state.sendAt,
      photoBytes: state.photoBytes,
    ));
    final result = await StaffCompound.run(
      (compoundId) => postAnnouncementUseCase(PostAnnouncementParams(
        compoundId: compoundId,
        typeCode: state.typeCode,
        subject: titleController.text,
        body: bodyController.text,
        audience: state.audience,
        sendAt: state.sendAt,
        photoBytes: state.photoBytes,
      )),
    );
    result.fold(
      (failure) => emit(AnnouncementsNewFailureState(
        message: failure.toLocalizedMessage(),
        typeCode: state.typeCode,
        audience: state.audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
        photoBytes: state.photoBytes,
      )),
      (_) => emit(AnnouncementsNewSuccessState(
        typeCode: state.typeCode,
        audience: state.audience,
        whenKind: state.whenKind,
        sendAt: state.sendAt,
        photoBytes: state.photoBytes,
      )),
    );
  }

  @override
  Future<void> close() {
    titleController.dispose();
    bodyController.dispose();
    return super.close();
  }
}

sealed class AnnouncementsNewState {
  const AnnouncementsNewState({
    required this.typeCode,
    required this.audience,
    required this.whenKind,
    this.sendAt,
    this.photoBytes,
  });

  final String typeCode;
  final AnnouncementAudienceEntity audience;
  final String whenKind;
  final DateTime? sendAt;
  final Uint8List? photoBytes;
}

final class AnnouncementsNewInitialState extends AnnouncementsNewState {
  const AnnouncementsNewInitialState({
    required super.typeCode,
    required super.audience,
    required super.whenKind,
    super.sendAt,
    super.photoBytes,
  });
}

final class AnnouncementsNewLoadingState extends AnnouncementsNewState {
  const AnnouncementsNewLoadingState({
    required super.typeCode,
    required super.audience,
    required super.whenKind,
    super.sendAt,
    super.photoBytes,
  });
}

final class AnnouncementsNewSuccessState extends AnnouncementsNewState {
  const AnnouncementsNewSuccessState({
    required super.typeCode,
    required super.audience,
    required super.whenKind,
    super.sendAt,
    super.photoBytes,
  });

  bool get isScheduled => sendAt != null;
}

final class AnnouncementsNewFailureState extends AnnouncementsNewState {
  const AnnouncementsNewFailureState({
    required this.message,
    required super.typeCode,
    required super.audience,
    required super.whenKind,
    super.sendAt,
    super.photoBytes,
  });

  final String message;
}

class AnnouncementsReadRateCubit extends Cubit<AnnouncementsReadRateState> {
  AnnouncementsReadRateCubit(this.getAnnouncements)
      : super(const AnnouncementsReadRateInitialState());

  final GetAnnouncements getAnnouncements;

  Future<void> getPublishedAnnouncements() async {
    if (state is! AnnouncementsReadRateSuccessState) {
      emit(const AnnouncementsReadRateLoadingState());
    }
    final result = await StaffCompound.run(
      (compoundId) => getAnnouncements(GetAnnouncementsParams(
          compoundId: compoundId, filter: AnnouncementsFilter.published)),
    );
    result.fold(
      (failure) => emit(AnnouncementsReadRateFailureState(
          message: failure.toLocalizedMessage())),
      (rows) => emit(rows.isEmpty
          ? const AnnouncementsReadRateEmptyState()
          : AnnouncementsReadRateSuccessState(rows: rows)),
    );
  }
}

sealed class AnnouncementsReadRateState {
  const AnnouncementsReadRateState();
}

final class AnnouncementsReadRateInitialState
    extends AnnouncementsReadRateState {
  const AnnouncementsReadRateInitialState();
}

final class AnnouncementsReadRateLoadingState
    extends AnnouncementsReadRateState {
  const AnnouncementsReadRateLoadingState();
}

final class AnnouncementsReadRateSuccessState
    extends AnnouncementsReadRateState {
  const AnnouncementsReadRateSuccessState({required this.rows});

  final List<AnnouncementRowEntity> rows;
}

final class AnnouncementsReadRateEmptyState extends AnnouncementsReadRateState {
  const AnnouncementsReadRateEmptyState();
}

final class AnnouncementsReadRateFailureState
    extends AnnouncementsReadRateState {
  const AnnouncementsReadRateFailureState({required this.message});

  final String message;
}

abstract final class AnnouncementsRoutes {
  static const String home = '/announcements/home';
  static const String posts = '/announcements/posts';
  static const String newSegment = 'new';
  static const String newAnnouncement = '$home/$newSegment';
  static const String scheduledPosts = '$posts?filter=1';
  static const String readRateSegment = 'read-rate';
  static const String readRate = '$home/$readRateSegment';
  static const String audienceSegment = 'audience';
  static const String audience = '$home/$audienceSegment';
  static const String notificationsSegment = 'notifications';
  static const String notifications = '$home/$notificationsSegment';
  static const String detailSegment = 'announcement/:id';
  static String homeDetail(int id) => '$home/announcement/$id';
  static String postDetail(int id) => '$posts/announcement/$id';

  static GoRoute _detailRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: detailSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AnnouncementsDetailPage(
            announcementId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0),
      );

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffAnnouncementsHomeScreen()
            : const AnnouncementsHomeScreen();
      case 'posts':
        final filterIndex =
            int.tryParse(state.uri.queryParameters['filter'] ?? '') ?? 0;
        return AppEnv.hasBackend
            ? StaffAnnouncementsListScreen(
                key: ValueKey(filterIndex), initialFilterIndex: filterIndex)
            : const AnnouncementsListScreen();
      case 'more':
        return const AnnouncementsMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'home' => [
          GoRoute(
            path: newSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const AnnouncementsNewPage()
                : const AnnouncementsNewScreen(),
          ),
          GoRoute(
            path: audienceSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AnnouncementsAudiencePage(
              initialAudience: state.extra is AnnouncementAudienceEntity
                  ? state.extra! as AnnouncementAudienceEntity
                  : getAllResidentsAudience(),
            ),
          ),
          GoRoute(
            path: readRateSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const AnnouncementsReadRatePage(),
          ),
          GoRoute(
            path: notificationsSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const StaffGateNotificationsScreen(),
          ),
          _detailRoute(rootNavigatorKey),
        ],
      'posts' => [_detailRoute(rootNavigatorKey)],
      _ => const [],
    };
  }
}

class AnnouncementsAudiencePage extends StatelessWidget {
  const AnnouncementsAudiencePage({super.key, required this.initialAudience});

  final AnnouncementAudienceEntity initialAudience;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AnnouncementsAudienceCubit(
        serviceLocator<GetAnnouncementTargetsUseCase>(),
        initialAudience: initialAudience,
      )..getTargets(),
      child: const AnnouncementsAudienceScreen(),
    );
  }
}

class AnnouncementsAudienceScreen extends StatelessWidget {
  const AnnouncementsAudienceScreen({super.key});

  AnnouncementAudienceEntity? _pickedAudienceOf(
          AnnouncementsAudienceState state, String languageCode) =>
      state is AnnouncementsAudienceSuccessState
          ? getPickedAudience(
              targets: state.targets,
              kind: state.kind,
              zoneId: state.zoneId,
              buildingId: state.buildingId,
              unitIds: state.unitIds,
              languageCode: languageCode,
            )
          : null;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return BlocBuilder<AnnouncementsAudienceCubit, AnnouncementsAudienceState>(
      builder: (context, state) {
        final audience = _pickedAudienceOf(state, languageCode);
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.announcementsAudienceTitle.tr()),
          body: const AnnouncementsAudienceViewBody(),
          pinned: state is AnnouncementsAudienceSuccessState
              ? AppPinnedActions(
                  explanation: audience == null
                      ? LocaleKeys.announcementsPickPickFirst.tr()
                      : LocaleKeys.announcementsComposeAudienceLine.tr(
                          namedArgs: {'count': '${audience.memberCount}'}),
                  primary: AppPrimaryButton(
                    label: LocaleKeys.announcementsPickConfirm.tr(),
                    icon: AppIcons.check,
                    onPressed: () => audience == null
                        ? context.showAppMessage(
                            LocaleKeys.announcementsPickPickFirst.tr())
                        : context.pop(audience),
                  ),
                )
              : null,
        );
      },
    );
  }
}

class AnnouncementsAudienceBuildingsWidget extends StatelessWidget {
  const AnnouncementsAudienceBuildingsWidget({
    super.key,
    required this.buildings,
    required this.selectedBuildingId,
    required this.onBuildingSelected,
  });

  final List<AnnouncementBuildingTargetEntity> buildings;
  final int? selectedBuildingId;
  final ValueChanged<int> onBuildingSelected;

  @override
  Widget build(BuildContext context) {
    if (buildings.isEmpty) {
      return AppListRowCard(
        icon: AppIcons.building,
        title: LocaleKeys.announcementsPickNoBuildings.tr(),
        showsChevron: false,
      );
    }
    final languageCode = context.locale.languageCode;
    final selectedBuilding =
        buildings.where((building) => building.id == selectedBuildingId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: [
            for (final building in buildings)
              AppFilterChip(
                label: getBuildingName(building.number),
                isSelected: building.id == selectedBuildingId,
                onTap: () => onBuildingSelected(building.id),
              ),
          ],
        ),
        if (selectedBuilding.isNotEmpty) ...[
          Gap.h12,
          AppListRowCard(
            icon: AppIcons.building,
            title: getBuildingName(selectedBuilding.first.number),
            subtitle: getBuildingLine(selectedBuilding.first, languageCode),
            showsChevron: false,
          ),
        ],
      ],
    );
  }
}

class AnnouncementsAudienceKindChipsWidget extends StatelessWidget {
  const AnnouncementsAudienceKindChipsWidget({
    super.key,
    required this.selectedKind,
    required this.onKindSelected,
  });

  final String selectedKind;
  final ValueChanged<String> onKindSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.s8,
      runSpacing: AppSpace.s8,
      children: [
        for (final kind in announcementAudienceKinds)
          AppFilterChip(
            label: getAudienceKindTitle(kind),
            icon: getAudienceKindIcon(kind),
            isSelected: kind == selectedKind,
            onTap: () => onKindSelected(kind),
          ),
      ],
    );
  }
}

class AnnouncementsAudienceUnitsWidget extends StatelessWidget {
  const AnnouncementsAudienceUnitsWidget({
    super.key,
    required this.units,
    required this.selectedUnitIds,
    required this.searchController,
    required this.onAllUnitsPressed,
    required this.onUnitPressed,
  });

  final List<AnnouncementUnitTargetEntity> units;
  final List<int> selectedUnitIds;
  final TextEditingController searchController;
  final VoidCallback onAllUnitsPressed;
  final ValueChanged<int> onUnitPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          icon: AppIcons.search,
          hint: LocaleKeys.announcementsPickSearchUnits.tr(),
          controller: searchController,
          isOnPage: true,
        ),
        Gap.h12,
        AppSelectionCard(
          icon: AppIcons.building,
          title: LocaleKeys.announcementsPickAllUnits.tr(),
          isSelected: selectedUnitIds.isEmpty,
          onTap: onAllUnitsPressed,
        ),
        Gap.h8,
        if (units.isEmpty)
          AppListRowCard(
            icon: AppIcons.search,
            title: LocaleKeys.announcementsPickNoUnits.tr(),
            showsChevron: false,
          )
        else
          AppSpacedColumn(
            children: [
              for (final unit in units)
                AppSelectionCard(
                  icon: AppIcons.house,
                  title: unit.name,
                  subtitle: getUnitLine(unit),
                  isSelected: selectedUnitIds.contains(unit.id),
                  onTap: () => onUnitPressed(unit.id),
                ),
            ],
          ),
      ],
    );
  }
}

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

class AnnouncementsAudienceZonesWidget extends StatelessWidget {
  const AnnouncementsAudienceZonesWidget({
    super.key,
    required this.zones,
    required this.selectedZoneId,
    required this.onZoneSelected,
  });

  final List<AnnouncementZoneTargetEntity> zones;
  final int? selectedZoneId;
  final ValueChanged<int> onZoneSelected;

  @override
  Widget build(BuildContext context) {
    if (zones.isEmpty) {
      return AppListRowCard(
        icon: AppIcons.map,
        title: LocaleKeys.announcementsPickNoZones.tr(),
        showsChevron: false,
      );
    }
    final languageCode = context.locale.languageCode;
    final selectedZone = zones.where((zone) => zone.id == selectedZoneId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpace.s8,
          runSpacing: AppSpace.s8,
          children: [
            for (final zone in zones)
              AppFilterChip(
                label: getZoneName(zone, languageCode),
                isSelected: zone.id == selectedZoneId,
                onTap: () => onZoneSelected(zone.id),
              ),
          ],
        ),
        if (selectedZone.isNotEmpty) ...[
          Gap.h12,
          AppListRowCard(
            icon: AppIcons.map,
            title: getZoneName(selectedZone.first, languageCode),
            subtitle: getZoneLine(selectedZone.first),
            showsChevron: false,
          ),
        ],
      ],
    );
  }
}

class AnnouncementsDetailPage extends StatelessWidget {
  const AnnouncementsDetailPage({super.key, required this.announcementId});

  final int announcementId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AnnouncementsDetailCubit(
        serviceLocator<GetAnnouncementDetailUseCase>(),
        serviceLocator<PutAnnouncementPublishedUseCase>(),
        announcementId: announcementId,
      )..getDetail(),
      child: const AnnouncementsDetailScreen(),
    );
  }
}

class AnnouncementsDetailScreen extends StatelessWidget {
  const AnnouncementsDetailScreen({super.key});

  Future<void> _confirmPublish(BuildContext context, String title) async {
    final cubit = context.read<AnnouncementsDetailCubit>();
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.send,
      title: title,
      message: LocaleKeys.announcementsBackendPublishNowQuestion.tr(),
      confirmLabel: LocaleKeys.announcementsBackendPublishNow.tr(),
      confirmIcon: AppIcons.send,
    );
    if (isConfirmed) cubit.putPublished();
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return BlocConsumer<AnnouncementsDetailCubit, AnnouncementsDetailState>(
      listener: (context, state) {
        if (state is AnnouncementsDetailPublishFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is AnnouncementsDetailPublishSuccessState) {
          context.showAppMessage(LocaleKeys.announcementsBackendPublished.tr());
          context.pop(true);
        }
      },
      builder: (context, state) {
        final detail = state.detail;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.announcementsDetailTitle.tr()),
          body: const AnnouncementsDetailViewBody(),
          pinned: detail == null || getIsAnnouncementPublished(detail)
              ? null
              : AppPinnedActions(
                  primary: AppPrimaryButton(
                    label: LocaleKeys.announcementsBackendPublishNow.tr(),
                    icon: AppIcons.send,
                    isLoading: state is AnnouncementsDetailPublishLoadingState,
                    onPressed: () => _confirmPublish(
                        context, getAnnouncementSubject(detail, languageCode)),
                  ),
                ),
        );
      },
    );
  }
}

class AnnouncementsDetailContentWidget extends StatelessWidget {
  const AnnouncementsDetailContentWidget({super.key, required this.detail});

  final AnnouncementDetailEntity detail;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    final body = getAnnouncementBody(detail, languageCode);
    final coverPath = detail.coverPath;
    final momentLabel = getIsAnnouncementPublished(detail)
        ? LocaleKeys.announcementsDetailPublishedAt.tr()
        : LocaleKeys.announcementsDetailScheduledFor.tr();
    final moment = detail.publishedAt ?? detail.sendAt ?? detail.createdAt;
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpace.s8,
                  runSpacing: AppSpace.s8,
                  children: [
                    AppStatusChip(
                      icon: getAnnouncementTypeIcon(detail.typeCode),
                      label: getAnnouncementTypeText(detail.typeCode),
                    ),
                    AppStatusChip(
                      icon: AppIcons.circleDot,
                      label: getAnnouncementStatusText(detail.status),
                    ),
                  ],
                ),
                Gap.h12,
                Text(getAnnouncementSubject(detail, languageCode),
                    style: AppTextStyles.navTitle.tint(palette.text)),
                if (body.isNotEmpty) ...[
                  Gap.h8,
                  Text(body, style: AppTextStyles.body.tint(palette.text)),
                ],
              ],
            ),
          ),
          if (coverPath != null && coverPath.isNotEmpty) ...[
            Gap.h12,
            AppStoragePhoto(
              bucket: StorageFiles.announcements,
              path: coverPath,
              semanticLabel: getAnnouncementSubject(detail, languageCode),
            ),
          ],
          Gap.h12,
          AppSpacedColumn(
            children: [
              AppListRowCard(
                icon: getAudienceKindIcon(detail.audienceKind),
                title: LocaleKeys.announcementsDetailAudience.tr(),
                subtitle: getAnnouncementAudienceText(detail, languageCode),
                showsChevron: false,
              ),
              if (moment != null)
                AppListRowCard(
                  icon: AppIcons.clock,
                  title: momentLabel,
                  subtitle: getAnnouncementMomentText(moment, languageCode),
                  showsChevron: false,
                ),
            ],
          ),
          AppSectionHeader(title: LocaleKeys.announcementsDetailReads.tr()),
          AnnouncementsDetailReadsWidget(detail: detail),
          Gap.h24,
        ],
      ),
    );
  }
}

class AnnouncementsDetailReadsWidget extends StatelessWidget {
  const AnnouncementsDetailReadsWidget({super.key, required this.detail});

  final AnnouncementDetailEntity detail;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    if (!getIsAnnouncementPublished(detail)) {
      return AppListRowCard(
        icon: AppIcons.users,
        title: LocaleKeys.announcementsDetailWillReach.tr(
            namedArgs: {'count': '${detail.recipientCount}'}),
        showsChevron: false,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(getAnnouncementReadsText(detail),
                  style: AppTextStyles.labelStrong.tint(palette.text)),
              Gap.h8,
              ClipRRect(
                borderRadius: AppRadii.pillAll,
                child: SizedBox(
                  height: AppSpace.s8,
                  child: Stack(
                    children: [
                      Positioned.fill(child: ColoredBox(color: palette.circle)),
                      FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: getAnnouncementReadShare(detail),
                        child: ColoredBox(color: palette.selected),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Gap.h12,
        if (detail.readers.isEmpty)
          AppListRowCard(
            icon: AppIcons.eye,
            title: LocaleKeys.announcementsDetailNoReaders.tr(),
            showsChevron: false,
          )
        else
          AppSpacedColumn(
            children: [
              for (final reader in detail.readers)
                AppListRowCard(
                  icon: AppIcons.user,
                  title: getAnnouncementReaderName(reader, languageCode),
                  subtitle: reader.readAt == null
                      ? null
                      : getAnnouncementMomentText(reader.readAt!, languageCode),
                  showsChevron: false,
                ),
            ],
          ),
      ],
    );
  }
}

class AnnouncementsDetailViewBody extends StatelessWidget {
  const AnnouncementsDetailViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnnouncementsDetailCubit, AnnouncementsDetailState>(
      builder: (context, state) => switch (state) {
        AnnouncementsDetailFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.announcementsDetailTitle.tr(),
            line: message,
          ),
        _ => switch (state.detail) {
            null => const AppStatusBody.loading(),
            final detail => AnnouncementsDetailContentWidget(detail: detail),
          },
      },
    );
  }
}

class AnnouncementsHomeScreen extends StatelessWidget {
  const AnnouncementsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: AnnouncementsHomeBody(
        staffName: LocaleKeys.rolesAnnouncementsStaff.tr(),
        roleLine: LocaleKeys.announcementsHomeRoleTitle.tr(),
        scheduledCount: 2,
        readRate: ltrIsolate('84%'),
        posts: const [],
        onScheduledPressed: () => context.go(AnnouncementsRoutes.posts),
        onReadRatePressed: () => context.go(AnnouncementsRoutes.posts),
        onNewPressed: () => context.push(AnnouncementsRoutes.newAnnouncement),
      ),
    );
  }
}

class AnnouncementsListScreen extends StatelessWidget {
  const AnnouncementsListScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.announcementsListPublished.tr(),
        LocaleKeys.announcementsListScheduled.tr(),
        LocaleKeys.announcementsListDrafts.tr(),
      ];

  List<AnnouncementsPostEntity> get _posts => [
        AnnouncementsPostEntity(
          id: 'elevators',
          icon: AppIcons.wrench,
          title: LocaleKeys.announcementsSampleElevators.tr(),
          line: LocaleKeys.announcementsSampleElevatorsLine.tr(),
        ),
        AnnouncementsPostEntity(
          id: 'family-day',
          icon: AppIcons.partyPopper,
          title: LocaleKeys.announcementsSampleFamilyDay.tr(),
          line: LocaleKeys.announcementsSampleFamilyDayLine.tr(),
        ),
        AnnouncementsPostEntity(
          id: 'dues-reminder',
          icon: AppIcons.bell,
          title: LocaleKeys.announcementsSampleDuesReminder.tr(),
          line: LocaleKeys.announcementsSampleDuesReminderLine.tr(),
        ),
        AnnouncementsPostEntity(
          id: 'last-water-cut',
          icon: AppIcons.droplets,
          title: LocaleKeys.announcementsSampleLastWaterCut.tr(),
          line: LocaleKeys.announcementsSampleLastWaterCutLine.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: AnnouncementsListBody(filters: _filters, posts: _posts),
    );
  }
}

class AnnouncementsMoreScreen extends StatelessWidget {
  const AnnouncementsMoreScreen({super.key});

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
      body: AnnouncementsMoreBody(onSignOutPressed: () => _signOut(context)),
    );
  }
}

class AnnouncementsNewPage extends StatelessWidget {
  const AnnouncementsNewPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AnnouncementsNewCubit(serviceLocator<PostAnnouncementUseCase>()),
      child: const AnnouncementsNewScreen(),
    );
  }
}

class AnnouncementsNewScreen extends StatelessWidget {
  const AnnouncementsNewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AnnouncementsNewCubit>();
    return BlocConsumer<AnnouncementsNewCubit, AnnouncementsNewState>(
      listener: (context, state) {
        if (state is AnnouncementsNewFailureState) {
          context.showAppMessage(state.message);
        }
        if (state is AnnouncementsNewSuccessState) {
          context.showAppMessage(state.isScheduled
              ? LocaleKeys.announcementsBackendScheduled.tr()
              : LocaleKeys.announcementsBackendPublished.tr());
          context.go(AnnouncementsRoutes.posts);
        }
      },
      builder: (context, state) {
        final isScheduled = state.sendAt != null;
        return AppScaffold(
          backRow: AppBackRow(title: LocaleKeys.announcementsHomeNew.tr()),
          body: const AnnouncementsNewViewBody(),
          pinned: AppPinnedActions(
            explanation: isScheduled
                ? LocaleKeys.announcementsComposeScheduleHint.tr()
                : LocaleKeys.announcementsComposeNowHint.tr(),
            primary: AppPrimaryButton(
              label: isScheduled
                  ? LocaleKeys.announcementsComposeSchedule.tr()
                  : LocaleKeys.announcementsNewPublish.tr(),
              icon: isScheduled ? AppIcons.clock : AppIcons.send,
              isLoading: state is AnnouncementsNewLoadingState,
              onPressed: cubit.postAnnouncement,
            ),
          ),
        );
      },
    );
  }
}

class AnnouncementsNewPhotoWidget extends StatelessWidget {
  const AnnouncementsNewPhotoWidget({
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
        title: LocaleKeys.announcementsComposeAddPhoto.tr(),
        subtitle: LocaleKeys.announcementsComposeAddPhotoLine.tr(),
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
              aspectRatio: 16 / 10,
              child: Image.memory(bytes, fit: BoxFit.cover),
            ),
          ),
        ),
        Gap.h8,
        Row(
          children: [
            Expanded(
              child: AppSecondaryButton(
                label: LocaleKeys.announcementsComposeChangePhoto.tr(),
                icon: AppIcons.refreshCw,
                onPressed: onAddPhotoPressed,
              ),
            ),
            Gap.w8,
            Expanded(
              child: AppSecondaryButton(
                label: LocaleKeys.announcementsComposeDeletePhoto.tr(),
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

class AnnouncementsNewTypeChipsWidget extends StatelessWidget {
  const AnnouncementsNewTypeChipsWidget({
    super.key,
    required this.selectedTypeCode,
    required this.onTypeSelected,
  });

  final String selectedTypeCode;
  final ValueChanged<String> onTypeSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final typeCode in announcementTypeCodes) ...[
          if (typeCode != announcementTypeCodes.first) Gap.w8,
          Expanded(
            child: AppFilterChip(
              label: getAnnouncementTypeText(typeCode),
              icon: getAnnouncementTypeIcon(typeCode),
              isSelected: typeCode == selectedTypeCode,
              isOnCard: true,
              onTap: () => onTypeSelected(typeCode),
            ),
          ),
        ],
      ],
    );
  }
}

class AnnouncementsNewViewBody extends StatelessWidget {
  const AnnouncementsNewViewBody({super.key});

  Future<void> _pickAudience(BuildContext context) async {
    final cubit = context.read<AnnouncementsNewCubit>();
    final audience = await context.push<AnnouncementAudienceEntity>(
      AnnouncementsRoutes.audience,
      extra: cubit.state.audience,
    );
    if (audience != null) cubit.putAudience(audience);
  }

  Future<void> _pickWhen(BuildContext context) async {
    final cubit = context.read<AnnouncementsNewCubit>();
    final whenKind = await showAppFloatingSheet<String>(
      context,
      builder: (sheetContext) => AnnouncementsNewWhenSheetWidget(
        selectedWhenKind: cubit.state.whenKind,
        onWhenSelected: (kind) => Navigator.pop(sheetContext, kind),
      ),
    );
    if (whenKind == null || !context.mounted) return;
    if (whenKind == 'now') {
      cubit.putWhen(whenKind: whenKind);
      return;
    }
    final now = DateTime.now();
    var day = DateUtils.dateOnly(now);
    if (whenKind == 'custom') {
      final pickedDay = await showDatePicker(
        context: context,
        initialDate: day,
        firstDate: day,
        lastDate: day.add(const Duration(days: 365)),
      );
      if (pickedDay == null || !context.mounted) return;
      day = pickedDay;
    }
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(hours: 1))),
    );
    if (pickedTime == null) return;
    cubit.putWhen(
      whenKind: whenKind,
      sendAt: getAnnouncementSendAt(day: day, time: pickedTime),
    );
  }

  Future<void> _attachPhoto(BuildContext context) async {
    final photoBytes = await attachPhoto(context);
    if (photoBytes != null && context.mounted) {
      context.read<AnnouncementsNewCubit>().putPhoto(photoBytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AnnouncementsNewCubit>();
    final palette = context.palette;
    final languageCode = context.locale.languageCode;
    return BlocBuilder<AnnouncementsNewCubit, AnnouncementsNewState>(
      builder: (context, state) => Padding(
        padding: AppSpace.screenHorizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(LocaleKeys.announcementsNewType.tr(),
                      style: AppTextStyles.label.tint(palette.textSecondary)),
                  Gap.h8,
                  AnnouncementsNewTypeChipsWidget(
                    selectedTypeCode: state.typeCode,
                    onTypeSelected: cubit.selectType,
                  ),
                  Gap.h16,
                  AppTextField(
                    label: LocaleKeys.announcementsNewTitleField.tr(),
                    icon: AppIcons.typeIcon,
                    controller: cubit.titleController,
                  ),
                  Gap.h16,
                  AppNoteField(
                    label: LocaleKeys.announcementsNewText.tr(),
                    controller: cubit.bodyController,
                    isOnCard: true,
                  ),
                ],
              ),
            ),
            Gap.h12,
            Text(LocaleKeys.announcementsComposePhoto.tr(),
                style: AppTextStyles.label.tint(palette.textSecondary)),
            Gap.h8,
            AnnouncementsNewPhotoWidget(
              photoBytes: state.photoBytes,
              onAddPhotoPressed: () => _attachPhoto(context),
              onDeletePhotoPressed: cubit.deletePhoto,
            ),
            Gap.h12,
            AppListRowCard(
              icon: getAudienceKindIcon(state.audience.kind),
              title: LocaleKeys.announcementsNewAudience.tr(),
              subtitle: state.audience.memberCount > 0
                  ? '${state.audience.label} · '
                      '${getMembersCountText(state.audience.memberCount)}'
                  : state.audience.label,
              onTap: () => _pickAudience(context),
            ),
            Gap.h8,
            AppListRowCard(
              icon: getAnnouncementWhenIcon(state.whenKind),
              title: LocaleKeys.announcementsNewWhen.tr(),
              subtitle: getAnnouncementWhenText(
                whenKind: state.whenKind,
                sendAt: state.sendAt,
                languageCode: languageCode,
              ),
              onTap: () => _pickWhen(context),
            ),
            Gap.h24,
          ],
        ),
      ),
    );
  }
}

class AnnouncementsNewWhenSheetWidget extends StatelessWidget {
  const AnnouncementsNewWhenSheetWidget({
    super.key,
    required this.selectedWhenKind,
    required this.onWhenSelected,
  });

  final String selectedWhenKind;
  final ValueChanged<String> onWhenSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.announcementsWhenTitle.tr(),
            style: AppTextStyles.section.tint(context.palette.text)),
        Gap.h16,
        AppSpacedColumn(
          children: [
            for (final whenKind in announcementWhenKinds)
              AppSelectionCard(
                icon: getAnnouncementWhenIcon(whenKind),
                title: getAnnouncementWhenTitle(whenKind),
                subtitle: getAnnouncementWhenLine(whenKind),
                isSelected: whenKind == selectedWhenKind,
                isOnCard: true,
                onTap: () => onWhenSelected(whenKind),
              ),
          ],
        ),
      ],
    );
  }
}

class AnnouncementsNewScreen extends StatelessWidget {
  const AnnouncementsNewScreen({super.key});

  List<String> get _types => [
        LocaleKeys.announcementsNewAlert.tr(),
        LocaleKeys.announcementsNewEvent.tr(),
        LocaleKeys.announcementsNewMaintenance.tr(),
      ];

  List<AppChoiceData> get _audiences => [
        AppChoiceData(
          icon: AppIcons.users,
          title: LocaleKeys.announcementsNewAllResidents.tr(),
          line: LocaleKeys.announcementsAudienceResidentsCount
              .tr(namedArgs: {'count': '1240'}),
        ),
        AppChoiceData(
          icon: AppIcons.map,
          title: LocaleKeys.announcementsAudienceArea.tr(),
          line: LocaleKeys.announcementsAudienceAreaLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.building,
          title: LocaleKeys.announcementsAudienceBuilding.tr(),
          line: LocaleKeys.announcementsAudienceBuildingLine.tr(),
        ),
        AppChoiceData(
          icon: AppIcons.keyRound,
          title: LocaleKeys.announcementsAudienceOwners.tr(),
          line: LocaleKeys.announcementsAudienceOwnersLine
              .tr(namedArgs: {'count': '820'}),
        ),
        AppChoiceData(
          icon: AppIcons.user,
          title: LocaleKeys.announcementsAudienceTenants.tr(),
          line: LocaleKeys.announcementsAudienceTenantsLine
              .tr(namedArgs: {'count': '420'}),
        ),
      ];

  void _pickAudience(BuildContext context) {
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => AnnouncementsAudienceSheetWidget(
        audiences: _audiences,
        onConfirmPressed: () => Navigator.pop(sheetContext),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.announcementsHomeNew.tr()),
      body: AnnouncementsNewBody(
        types: _types,
        initialTitle: LocaleKeys.announcementsSampleWaterCut.tr(),
        initialText: LocaleKeys.announcementsSampleWaterCutText.tr(),
        audience: LocaleKeys.announcementsNewAllResidents.tr(),
        when: LocaleKeys.announcementsNewNow.tr(),
        onAudiencePressed: () => _pickAudience(context),
      ),
      pinned: AppPinnedActions(
        explanation:
            LocaleKeys.announcementsNewHint.tr(namedArgs: {'count': '1240'}),
        secondary: AppSecondaryButton(
            label: LocaleKeys.announcementsNewPreview.tr(),
            icon: AppIcons.eye,
            onPressed: () {}),
        primary: AppPrimaryButton(
          label: LocaleKeys.announcementsNewPublish.tr(),
          icon: AppIcons.send,
          onPressed: () => context.go(AnnouncementsRoutes.posts),
        ),
      ),
    );
  }
}

class AnnouncementsReadRatePage extends StatelessWidget {
  const AnnouncementsReadRatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AnnouncementsReadRateCubit(serviceLocator<GetAnnouncements>())
        ..getPublishedAnnouncements(),
      child: const AnnouncementsReadRateScreen(),
    );
  }
}

class AnnouncementsReadRateScreen extends StatelessWidget {
  const AnnouncementsReadRateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.announcementsReadRateTitle.tr()),
      body: const AnnouncementsReadRateViewBody(),
    );
  }
}

class AnnouncementsReadRateBarWidget extends StatelessWidget {
  const AnnouncementsReadRateBarWidget({super.key, required this.share});

  final double share;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ClipRRect(
      borderRadius: AppRadii.pillAll,
      child: SizedBox(
        height: AppSpace.s8,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: palette.circle)),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: share,
              child: ColoredBox(color: palette.selected),
            ),
          ],
        ),
      ),
    );
  }
}

class AnnouncementsReadRateRowWidget extends StatelessWidget {
  const AnnouncementsReadRateRowWidget({
    super.key,
    required this.row,
    required this.onPressed,
  });

  final AnnouncementRowEntity row;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppPressable(
      onTap: onPressed,
      semanticLabel: row.subject,
      builder: (context, pressed) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppIconCircle(
                    icon: getAnnouncementTypeIcon(row.typeCode), isOnCard: true),
                Gap.w12,
                Expanded(
                  child: Text(row.subject,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelStrong.tint(palette.text)),
                ),
                Gap.w8,
                AppLtrText(
                  getReadPercentText(
                      reads: row.readCount, recipients: row.recipientCount),
                  style: AppTextStyles.labelStrong.tint(palette.text),
                ),
              ],
            ),
            Gap.h12,
            AnnouncementsReadRateBarWidget(
                share: getReadShare(
                    reads: row.readCount, recipients: row.recipientCount)),
            Gap.h8,
            Text(
              getReadsOfTotalText(
                  reads: row.readCount, recipients: row.recipientCount),
              style: AppTextStyles.secondary.tint(palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class AnnouncementsReadRateSummaryWidget extends StatelessWidget {
  const AnnouncementsReadRateSummaryWidget({
    super.key,
    required this.reads,
    required this.recipients,
  });

  final int reads;
  final int recipients;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppLtrText(
            getReadPercentText(reads: reads, recipients: recipients),
            style: AppTextStyles.display.tint(palette.text),
          ),
          Text(
            LocaleKeys.announcementsReadRateSummary.tr(namedArgs: {
              'read': ltrIsolate('$reads'),
              'total': ltrIsolate('$recipients'),
            }),
            style: AppTextStyles.body.tint(palette.textSecondary),
          ),
          Gap.h12,
          AnnouncementsReadRateBarWidget(
              share: getReadShare(reads: reads, recipients: recipients)),
          Gap.h8,
          Text(LocaleKeys.announcementsReadRateLine.tr(),
              style: AppTextStyles.secondary.tint(palette.textSecondary)),
        ],
      ),
    );
  }
}

class AnnouncementsReadRateViewBody extends StatelessWidget {
  const AnnouncementsReadRateViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AnnouncementsReadRateCubit>();
    return BlocBuilder<AnnouncementsReadRateCubit, AnnouncementsReadRateState>(
      builder: (context, state) => switch (state) {
        AnnouncementsReadRateInitialState() ||
        AnnouncementsReadRateLoadingState() =>
          const AppStatusBody.loading(),
        AnnouncementsReadRateEmptyState() => AppStatusBody.message(
            icon: AppIcons.megaphone,
            title: LocaleKeys.announcementsReadRateEmpty.tr(),
            line: LocaleKeys.announcementsReadRateLine.tr(),
          ),
        AnnouncementsReadRateFailureState(:final message) =>
          AppStatusBody.message(
            icon: AppIcons.circleAlert,
            title: LocaleKeys.announcementsReadRateTitle.tr(),
            line: message,
          ),
        AnnouncementsReadRateSuccessState(:final rows) => Padding(
            padding: AppSpace.screenHorizontal,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnnouncementsReadRateSummaryWidget(
                  reads: getTotalReads(rows),
                  recipients: getTotalRecipients(rows),
                ),
                AppSectionHeader(
                    title: LocaleKeys.announcementsReadRateByAnnouncement.tr()),
                AppSpacedColumn(
                  children: [
                    for (final row in rows)
                      AnnouncementsReadRateRowWidget(
                        row: row,
                        onPressed: () async {
                          await context
                              .push(AnnouncementsRoutes.homeDetail(row.id));
                          await cubit.getPublishedAnnouncements();
                        },
                      ),
                  ],
                ),
                Gap.h24,
              ],
            ),
          ),
      },
    );
  }
}

IconData _iconOfType(String type) => switch (type) {
      'alert' => AppIcons.triangleAlert,
      'event' => AppIcons.partyPopper,
      'maintenance' => AppIcons.wrench,
      _ => AppIcons.megaphone,
    };

class StaffAnnouncementsHomeScreen extends StatelessWidget {
  const StaffAnnouncementsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppLoadView<AnnouncementsHomeEntity>(
      load: () => StaffCompound.run(
          (compoundId) => serviceLocator<GetAnnouncementsHome>()(compoundId)),
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, home, reload) {
        final languageCode = context.locale.languageCode;
        return AppScaffold(
            surface: AppSurface.dark,
            hasTabBar: true,
            extendsBehindStatusBar: true,
            body: AnnouncementsHomeBody(
              staffName: StaffCompound.nameOr(
                LocaleKeys.announcementsHomeRoleTitle.tr(),
                languageCode: context.locale.languageCode,
              ),
              roleLine: LocaleKeys.announcementsHomeRoleTitle.tr(),
              scheduledCount: home.scheduledCount,
              readRate: ltrIsolate('${home.readRate}%'),
              posts: [
                for (final row in home.recentPublished)
                  AnnouncementsPostEntity(
                    id: '${row.id}',
                    icon: _iconOfType(row.typeCode),
                    title: row.subject,
                    line: StaffAnnouncementsListScreen._lineOf(
                        row, AnnouncementsFilter.published, languageCode),
                  ),
              ],
              onScheduledPressed: () =>
                  context.go(AnnouncementsRoutes.scheduledPosts),
              onReadRatePressed: () async {
                await context.push(AnnouncementsRoutes.readRate);
                await reload();
              },
              onSeeAllPressed: () => context.go(AnnouncementsRoutes.posts),
              onNotificationsPressed: () =>
                  context.push(AnnouncementsRoutes.notifications),
              onPostPressed: (post) async {
                await context.push(
                    AnnouncementsRoutes.homeDetail(int.parse(post.id)));
                await reload();
              },
              onNewPressed: () async {
                await context.push(AnnouncementsRoutes.newAnnouncement);
                await reload();
              },
            ),
        );
      },
    );
  }
}

class StaffAnnouncementsListScreen extends StatelessWidget {
  const StaffAnnouncementsListScreen(
      {super.key, this.initialFilterIndex = 0});

  final int initialFilterIndex;

  static ResultFuture<Map<AnnouncementsFilter, List<AnnouncementRowEntity>>>
      _loadAll() => StaffCompound.run((compoundId) async {
            final results = await Future.wait([
              for (final filter in AnnouncementsFilter.values)
                serviceLocator<GetAnnouncements>()(
                  GetAnnouncementsParams(
                      compoundId: compoundId, filter: filter),
                ),
            ]);
            final lists =
                <AnnouncementsFilter, List<AnnouncementRowEntity>>{};
            for (var i = 0; i < results.length; i++) {
              final failure = results[i].getLeft().toNullable();
              if (failure != null) return Left(failure);
              lists[AnnouncementsFilter.values[i]] =
                  results[i].getOrElse((_) => const []);
            }
            return Right(lists);
          });

  static String _lineOf(
    AnnouncementRowEntity row,
    AnnouncementsFilter filter,
    String languageCode,
  ) {
    final sendAt = row.sendAt;
    return switch (filter) {
      AnnouncementsFilter.published =>
        LocaleKeys.announcementsBackendLine.tr(namedArgs: {
          'audience': LocaleKeys.announcementsBackendPeople
              .tr(namedArgs: {'count': ltrIsolate('${row.recipientCount}')}),
          'rate': ltrIsolate('${row.readRate}%'),
        }),
      AnnouncementsFilter.scheduled => sendAt == null
          ? ''
          : LocaleKeys.announcementsBackendScheduledAt.tr(namedArgs: {
              'time': '${dayAndDateOf(sendAt, languageCode)} '
                  '${formatClock(clockOf(sendAt))}',
            }),
      AnnouncementsFilter.drafts => LocaleKeys.announcementsListDrafts.tr(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return AppLoadView<Map<AnnouncementsFilter, List<AnnouncementRowEntity>>>(
      load: _loadAll,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(initialFilterIndex),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final filter = AnnouncementsFilter.values[filterIndex];
            final rows = lists[filter] ?? const <AnnouncementRowEntity>[];
            String labelOf(String text, AnnouncementsFilter of) =>
                '$text ${ltrIsolate('${(lists[of] ?? const []).length}')}';
            return AppBackendAction(
              builder: (context, isBusy, send) => AppScaffold(
                hasTabBar: true,
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnnouncementsListBody(
                      filters: [
                        labelOf(LocaleKeys.announcementsListPublished.tr(),
                            AnnouncementsFilter.published),
                        labelOf(LocaleKeys.announcementsListScheduled.tr(),
                            AnnouncementsFilter.scheduled),
                        labelOf(LocaleKeys.announcementsListDrafts.tr(),
                            AnnouncementsFilter.drafts),
                      ],
                      initialFilterIndex: filterIndex,
                      onFilterSelected: context.read<SelectionCubit>().select,
                      posts: [
                        for (final row in rows)
                          AnnouncementsPostEntity(
                            id: '${row.id}',
                            icon: _iconOfType(row.typeCode),
                            title: row.subject,
                            line: _lineOf(row, filter, languageCode),
                          ),
                      ],
                      onPostPressed: (post) async {
                        await context.push(AnnouncementsRoutes.postDetail(
                            int.parse(post.id)));
                        await reload();
                      },
                    ),
                    if (rows.isEmpty)
                      AppStatusBody.message(
                        icon: AppIcons.megaphone,
                        title: LocaleKeys.announcementsBackendNone.tr(),
                        line: LocaleKeys.announcementsBackendNoneLine.tr(),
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

class AnnouncementsHomeBody extends StatelessWidget {
  const AnnouncementsHomeBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.scheduledCount,
    required this.readRate,
    required this.posts,
    this.onScheduledPressed,
    this.onReadRatePressed,
    this.onPostPressed,
    this.onSeeAllPressed,
    this.onNotificationsPressed,
    this.onNewPressed,
  });

  final String staffName;
  final String roleLine;
  final int scheduledCount;
  final String readRate;
  final List<AnnouncementsPostEntity> posts;
  final VoidCallback? onScheduledPressed;
  final VoidCallback? onReadRatePressed;
  final ValueChanged<AnnouncementsPostEntity>? onPostPressed;
  final VoidCallback? onSeeAllPressed;
  final VoidCallback? onNotificationsPressed;
  final VoidCallback? onNewPressed;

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
                onNotificationsPressed: onNotificationsPressed,
              ),
              Gap.h24,
              AppLimeTilePair(
                startTile: AppLimeTile(
                  number: '$scheduledCount',
                  label: LocaleKeys.announcementsHomeScheduled.tr(),
                  onTap: onScheduledPressed,
                ),
                endTile: AppLimeTile(
                    number: readRate,
                    label: LocaleKeys.announcementsHomeReadRate.tr(),
                    onTap: onReadRatePressed),
              ),
            ],
          ),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Gap.h20,
              AppPrimaryButton(
                  label: LocaleKeys.announcementsHomeNew.tr(),
                  icon: AppIcons.plus,
                  onPressed: onNewPressed),
              AppSectionHeader(
                title: LocaleKeys.announcementsHomeLatestPublished.tr(),
                linkLabel: LocaleKeys.commonViewAll.tr(),
                onLinkPressed: onSeeAllPressed,
              ),
              if (posts.isEmpty)
                AppListRowCard(
                  icon: AppIcons.megaphone,
                  title: LocaleKeys.announcementsHomeNoPublished.tr(),
                  showsChevron: false,
                )
              else
                AppSpacedColumn(
                  children: [
                    for (final post in posts)
                      AppListRowCard(
                        icon: post.icon,
                        title: post.title,
                        subtitle: post.line,
                        onTap: onPostPressed == null
                            ? null
                            : () => onPostPressed!(post),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class AnnouncementsListBody extends StatelessWidget {
  const AnnouncementsListBody(
      {super.key,
      required this.filters,
      required this.posts,
      this.onPostPressed,
      this.initialFilterIndex = 0,
      this.onFilterSelected});

  final List<String> filters;
  final List<AnnouncementsPostEntity> posts;
  final ValueChanged<AnnouncementsPostEntity>? onPostPressed;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.announcementsListTitle.tr(),
            subtitle: LocaleKeys.announcementsListSubtitle.tr()),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final post in posts)
                AppListRowCard(
                  icon: post.icon,
                  title: post.title,
                  subtitle: post.line,
                  onTap:
                      onPostPressed == null ? null : () => onPostPressed!(post),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class AnnouncementsMoreBody extends StatelessWidget {
  const AnnouncementsMoreBody({super.key, this.onSignOutPressed});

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

class AnnouncementsAudienceSheetWidget extends StatelessWidget {
  const AnnouncementsAudienceSheetWidget(
      {super.key,
      required this.audiences,
      this.onConfirmPressed,
      this.onAudienceChanged,
      this.initialIndex = 0});

  final List<AppChoiceData> audiences;
  final VoidCallback? onConfirmPressed;
  final ValueChanged<int>? onAudienceChanged;
  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(LocaleKeys.announcementsAudienceTitle.tr(),
            style: AppTextStyles.section.tint(context.palette.text)),
        Gap.h16,
        AppSelectableSelectionCardList(
            options: audiences,
            isOnCard: true,
            initialIndex: initialIndex,
            onSelected: onAudienceChanged),
        Gap.h20,
        AppPrimaryButton(
          label: LocaleKeys.announcementsAudienceConfirm.tr(),
          icon: AppIcons.check,
          onPressed: onConfirmPressed,
        ),
      ],
    );
  }
}

class AnnouncementsNewBody extends StatelessWidget {
  const AnnouncementsNewBody({
    super.key,
    required this.types,
    required this.initialTitle,
    required this.initialText,
    required this.audience,
    required this.when,
    this.onAudiencePressed,
    this.onWhenPressed,
    this.onTypeChanged,
    this.titleController,
    this.textController,
    this.audienceController,
    this.whenController,
  });

  final List<String> types;
  final String initialTitle;
  final String initialText;
  final String audience;
  final String when;
  final VoidCallback? onAudiencePressed;
  final VoidCallback? onWhenPressed;
  final ValueChanged<int>? onTypeChanged;

  /// Given by the screen when it saves the announcement.
  final TextEditingController? titleController;
  final TextEditingController? textController;
  final TextEditingController? audienceController;
  final TextEditingController? whenController;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(LocaleKeys.announcementsNewType.tr(),
                    style: AppTextStyles.label
                        .tint(context.palette.textSecondary)),
                Gap.h8,
                AppSelectableChipWrap(
                    labels: types, isOnCard: true, onSelected: onTypeChanged),
                Gap.h16,
                AppTextField(
                  label: LocaleKeys.announcementsNewTitleField.tr(),
                  icon: AppIcons.typeIcon,
                  controller: titleController,
                  initialValue: initialTitle,
                ),
                Gap.h16,
                AppNoteField(
                    label: LocaleKeys.announcementsNewText.tr(),
                    controller: textController,
                    initialValue: initialText,
                    isOnCard: true),
              ],
            ),
          ),
          Gap.h12,
          AppCard(
            child: Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: LocaleKeys.announcementsNewAudience.tr(),
                    icon: AppIcons.users,
                    controller: audienceController,
                    initialValue: audience,
                    isReadOnly: true,
                    onTap: onAudiencePressed,
                  ),
                ),
                Gap.w8,
                Expanded(
                  child: AppTextField(
                    label: LocaleKeys.announcementsNewWhen.tr(),
                    icon: AppIcons.clock,
                    controller: whenController,
                    initialValue: when,
                    isReadOnly: true,
                    onTap: onWhenPressed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
