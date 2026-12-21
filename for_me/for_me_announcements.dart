import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/extensions/context_extensions.dart';
import 'package:kmpndi_staff/core/helpers/helper_functions.dart';
import 'package:kmpndi_staff/core/localization/locale_keys.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/presentation/selection_cubit.dart';
import 'package:kmpndi_staff/core/result/result.dart';
import 'package:kmpndi_staff/core/theme/app_dimensions.dart';
import 'package:kmpndi_staff/core/theme/app_icons.dart';
import 'package:kmpndi_staff/core/theme/app_text_styles.dart';
import 'package:kmpndi_staff/core/usecase/usecase.dart';
import 'package:kmpndi_staff/core/utils/json_search.dart';
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/widgets/app_action_card.dart';
import 'package:kmpndi_staff/core/widgets/app_back_row.dart';
import 'package:kmpndi_staff/core/widgets/app_backend_action.dart';
import 'package:kmpndi_staff/core/widgets/app_card.dart';
import 'package:kmpndi_staff/core/widgets/app_choice_data.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_note_field.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_chip_wrap.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_selection_card_list.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';

/// Everything the Announcements feature needs, created on first use.
void registerAnnouncementsFeature() {
  serviceLocator
    ..registerLazySingleton<AnnouncementsRemoteDataSource>(
      () => AnnouncementsRemoteDataSourceImpl(serviceLocator<RpcClient>()),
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
        () => GetAnnouncementZones(serviceLocator<AnnouncementsRepository>()));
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
  });

  final int scheduledCount;

  /// Percent.
  final int readRate;
  final int? nextId;
  final String? nextSubject;
  final DateTime? nextSendAt;
  final int? nextRecipients;

  @override
  List<Object?> get props => [scheduledCount, readRate, nextId];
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
}

/// Section W4-06 of the API guide (announcements).
class AnnouncementsRemoteDataSourceImpl
    implements AnnouncementsRemoteDataSource {
  AnnouncementsRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  @override
  Future<AnnouncementsHomeEntity> getHome(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'announcements_home',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    final next = json.readMapOrNull('next_scheduled');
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
      _rpc.callRpcFunction('publish_now', {'p_id': id});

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
}

abstract final class AnnouncementsRoutes {
  static const String home = '/announcements/home';
  static const String posts = '/announcements/posts';
  static const String newSegment = 'new';
  static const String newAnnouncement = '$home/$newSegment';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'home':
        return AppEnv.hasBackend
            ? const StaffAnnouncementsHomeScreen()
            : const AnnouncementsHomeScreen();
      case 'posts':
        return AppEnv.hasBackend
            ? const StaffAnnouncementsListScreen()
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
                ? const StaffAnnouncementsNewScreen()
                : const AnnouncementsNewScreen(),
          ),
        ],
      _ => const [],
    };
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
        nextTime: LocaleKeys.announcementsSampleTodayAt
            .tr(namedArgs: {'time': formatClock('18:00')}),
        nextTitle: LocaleKeys.announcementsSampleWaterCut.tr(),
        nextLine: LocaleKeys.announcementsSampleAllResidentsLine
            .tr(namedArgs: {'count': '1240'}),
        onScheduledPressed: () => context.go(AnnouncementsRoutes.posts),
        onPublishNowPressed: () {},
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
      builder: (context, home, reload) {
        final nextAt = home.nextSendAt;
        final nextId = home.nextId;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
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
              nextTime: nextAt == null
                  ? ''
                  : '${dayAndDateOf(nextAt, context.locale.languageCode)} '
                      '${formatClock(clockOf(nextAt))}',
              nextTitle: home.nextSubject ??
                  LocaleKeys.announcementsBackendNoneScheduled.tr(),
              nextLine: home.nextRecipients == null
                  ? ''
                  : LocaleKeys.announcementsBackendPeople.tr(namedArgs: {
                      'count': ltrIsolate('${home.nextRecipients}'),
                    }),
              onScheduledPressed: () => context.go(AnnouncementsRoutes.posts),
              onPublishNowPressed: nextId == null || isBusy
                  ? null
                  : () => send(
                        () => serviceLocator<PublishAnnouncementNow>()(nextId),
                        onSuccess: (_) {
                          context.showAppMessage(
                              LocaleKeys.announcementsBackendPublished.tr());
                          reload();
                        },
                      ),
              onNewPressed: () async {
                await context.push(AnnouncementsRoutes.newAnnouncement);
                await reload();
              },
            ),
          ),
        );
      },
    );
  }
}

class StaffAnnouncementsListScreen extends StatelessWidget {
  const StaffAnnouncementsListScreen({super.key});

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
        create: (_) => SelectionCubit(),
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
                      onPostPressed: filter != AnnouncementsFilter.scheduled ||
                              isBusy
                          ? null
                          : (post) async {
                              final isConfirmed = await showAppConfirmSheet(
                                context,
                                icon: AppIcons.send,
                                title: post.title,
                                message: LocaleKeys
                                    .announcementsBackendPublishNowQuestion
                                    .tr(),
                                confirmLabel: LocaleKeys
                                    .announcementsBackendPublishNow
                                    .tr(),
                                confirmIcon: AppIcons.send,
                              );
                              if (!isConfirmed || !context.mounted) return;
                              send(
                                () => serviceLocator<PublishAnnouncementNow>()(
                                    int.parse(post.id)),
                                onSuccess: (_) {
                                  context.showAppMessage(LocaleKeys
                                      .announcementsBackendPublished
                                      .tr());
                                  reload();
                                },
                              );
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

/// «إعلان جديد» with a backend: saved as a draft (`save_announcement`) and
/// published at once (`publish_announcement`) to all residents, owners or
/// tenants.
class StaffAnnouncementsNewScreen extends StatefulWidget {
  const StaffAnnouncementsNewScreen({super.key});

  @override
  State<StaffAnnouncementsNewScreen> createState() =>
      _StaffAnnouncementsNewScreenState();
}

class _StaffAnnouncementsNewScreenState
    extends State<StaffAnnouncementsNewScreen> {
  static const List<String> _typeCodes = ['alert', 'event', 'maintenance'];

  static const List<String> _audienceKinds = [
    'all',
    'zone',
    'all',
    'owners',
    'tenants',
  ];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _textController = TextEditingController();
  late final TextEditingController _audienceController =
      TextEditingController(text: LocaleKeys.announcementsNewAllResidents.tr());
  late final TextEditingController _whenController =
      TextEditingController(text: LocaleKeys.announcementsNewNow.tr());
  int _typeIndex = 0;
  int _audienceIndex = 0;
  int? _selectedZoneId;
  int _whenIndex = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    _audienceController.dispose();
    _whenController.dispose();
    super.dispose();
  }

  List<AppChoiceData> get _audiences => [
        AppChoiceData(
          icon: AppIcons.users,
          title: LocaleKeys.announcementsNewAllResidents.tr(),
          line: '',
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
          line: '',
        ),
        AppChoiceData(
          icon: AppIcons.user,
          title: LocaleKeys.announcementsAudienceTenants.tr(),
          line: '',
        ),
      ];

  Future<void> _pickZone() async {
    final result = await StaffCompound.run(
      (compoundId) => serviceLocator<GetAnnouncementZones>()(compoundId),
    );
    if (!mounted) return;
    result.match(
      context.showFailureMessage,
      (zones) {
        if (zones.isEmpty) {
          context.showAppMessage(LocaleKeys.announcementsBackendNoZones.tr());
          return;
        }
        final lang = context.locale.languageCode;
        var picked = 0;
        final options = [
          for (final zone in zones)
            AppChoiceData(
              icon: AppIcons.map,
              title: zone.displayName(lang),
              line: '',
            ),
        ];
        showAppFloatingSheet<void>(
          context,
          builder: (sheetContext) => AnnouncementsAudienceSheetWidget(
            audiences: options,
            initialIndex: 0,
            onAudienceChanged: (index) => picked = index,
            onConfirmPressed: () {
              Navigator.pop(sheetContext);
              final zone = zones[picked];
              setState(() {
                _audienceIndex = 1;
                _selectedZoneId = zone.id;
                _audienceController.text = zone.displayName(lang);
              });
            },
          ),
        );
      },
    );
  }

  void _pickAudience() {
    final audiences = _audiences;
    var picked = _audienceIndex;
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => AnnouncementsAudienceSheetWidget(
        audiences: audiences,
        initialIndex: _audienceIndex,
        onAudienceChanged: (index) => picked = index,
        onConfirmPressed: () {
          Navigator.pop(sheetContext);
          if (picked == 1) {
            _pickZone();
            return;
          }
          if (picked == 2) {
            context.showAppMessage(
                LocaleKeys.announcementsBackendBuildingsUnavailable.tr());
          }
          setState(() {
            _audienceIndex = picked;
            _selectedZoneId = null;
            _audienceController.text = audiences[picked].title;
          });
        },
      ),
    );
  }

  void _pickWhen() {
    final options = [
      AppChoiceData(
        icon: AppIcons.send,
        title: LocaleKeys.announcementsNewNow.tr(),
        line: '',
      ),
      AppChoiceData(
        icon: AppIcons.clock,
        title: LocaleKeys.announcementsBackendScheduleInOneHour.tr(),
        line: '',
      ),
      AppChoiceData(
        icon: AppIcons.calendar,
        title: LocaleKeys.announcementsBackendScheduleTomorrowMorning.tr(),
        line: '',
      ),
    ];
    var picked = _whenIndex;
    showAppFloatingSheet<void>(
      context,
      builder: (sheetContext) => AnnouncementsAudienceSheetWidget(
        audiences: options,
        initialIndex: _whenIndex,
        onAudienceChanged: (index) => picked = index,
        onConfirmPressed: () {
          Navigator.pop(sheetContext);
          setState(() {
            _whenIndex = picked;
            _whenController.text = options[picked].title;
          });
        },
      ),
    );
  }

  DateTime? get _selectedSendAt {
    final now = DateTime.now();
    return switch (_whenIndex) {
      1 => now.add(const Duration(hours: 1)),
      2 => DateTime(now.year, now.month, now.day + 1, 9),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.announcementsHomeNew.tr()),
        body: AnnouncementsNewBody(
          types: [
            LocaleKeys.announcementsNewAlert.tr(),
            LocaleKeys.announcementsNewEvent.tr(),
            LocaleKeys.announcementsNewMaintenance.tr(),
          ],
          initialTitle: '',
          initialText: '',
          audience: _audienceController.text,
          when: _whenController.text,
          onTypeChanged: (index) => _typeIndex = index,
          titleController: _titleController,
          textController: _textController,
          audienceController: _audienceController,
          whenController: _whenController,
          onAudiencePressed: _pickAudience,
          onWhenPressed: _pickWhen,
        ),
        pinned: AppPinnedActions(
          primary: AppPrimaryButton(
            label: LocaleKeys.announcementsNewPublish.tr(),
            icon: AppIcons.send,
            isLoading: isBusy,
            onPressed: () {
              final title = _titleController.text.trim();
              final text = _textController.text.trim();
              if (title.isEmpty || text.isEmpty) {
                context.showAppMessage(
                    LocaleKeys.announcementsBackendTypeTitleAndText.tr());
                return;
              }
              final sendAt = _selectedSendAt;
              final audienceKind =
                  _audienceIndex == 1 && _selectedZoneId != null
                      ? 'zone'
                      : _audienceKinds[_audienceIndex] == 'zone'
                          ? 'all'
                          : _audienceKinds[_audienceIndex];
              send(
                () => StaffCompound.run(
                  (compoundId) => serviceLocator<PublishNewAnnouncement>()(
                    PublishNewAnnouncementParams(
                      compoundId: compoundId,
                      typeCode: _typeCodes[_typeIndex],
                      subject: title,
                      body: text,
                      audienceKind: audienceKind,
                      audienceId:
                          audienceKind == 'zone' ? _selectedZoneId : null,
                      sendAt: sendAt,
                    ),
                  ),
                ),
                onSuccess: (_) {
                  context.showAppMessage(sendAt != null
                      ? LocaleKeys.announcementsBackendScheduled.tr()
                      : LocaleKeys.announcementsBackendPublished.tr());
                  context.go(AnnouncementsRoutes.posts);
                },
              );
            },
          ),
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
    required this.nextTime,
    required this.nextTitle,
    required this.nextLine,
    this.onScheduledPressed,
    this.onPublishNowPressed,
    this.onNewPressed,
  });

  final String staffName;
  final String roleLine;
  final int scheduledCount;
  final String readRate;
  final String nextTime;
  final String nextTitle;
  final String nextLine;
  final VoidCallback? onScheduledPressed;
  final VoidCallback? onPublishNowPressed;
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
                onNotificationsPressed: () {},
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
                    label: LocaleKeys.announcementsHomeReadRate.tr()),
              ),
            ],
          ),
        ),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(
                  title: LocaleKeys.announcementsHomePublishingSoon.tr()),
              AppActionCard(
                chipIcon: AppIcons.clock,
                chipLabel: nextTime,
                title: nextTitle,
                line: nextLine,
                buttonLabel: LocaleKeys.announcementsHomePublishNow.tr(),
                onPressed: onPublishNowPressed,
              ),
              Gap.h12,
              AppPrimaryButton(
                  label: LocaleKeys.announcementsHomeNew.tr(),
                  icon: AppIcons.plus,
                  onPressed: onNewPressed),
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
