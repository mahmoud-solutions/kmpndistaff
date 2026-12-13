import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/presentation/selection_cubit.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../../core/widgets/app_surface_scope.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/announcement_backend_entities.dart';
import '../../domain/entities/announcements_post_entity.dart';
import '../../domain/usecases/get_announcement_zones.dart';
import '../../domain/usecases/get_announcements.dart';
import '../../domain/usecases/get_announcements_home.dart';
import '../../domain/usecases/publish_announcement_now.dart';
import '../../domain/usecases/publish_new_announcement.dart';
import '../announcements_routes.dart';
import '../widgets/announcements_home/announcements_home_body.dart';
import '../widgets/announcements_list/announcements_list_body.dart';
import '../widgets/announcements_new/announcements_audience_sheet_widget.dart';
import '../widgets/announcements_new/announcements_new_body.dart';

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
