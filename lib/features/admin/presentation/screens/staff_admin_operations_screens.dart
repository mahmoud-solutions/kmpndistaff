import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/helpers/helper_functions.dart';
import '../../../../core/helpers/load_all.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/roles/staff_role.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/widgets/app_back_row.dart';
import '../../../../core/widgets/app_backend_action.dart';
import '../../../../core/widgets/app_choice_data.dart';
import '../../../../core/widgets/app_fact_data.dart';
import '../../../../core/widgets/app_info_line_data.dart';
import '../../../../core/widgets/app_load_view.dart';
import '../../../../core/widgets/app_messages.dart';
import '../../../../core/widgets/app_pinned_actions.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_secondary_button.dart';
import '../../../../core/widgets/app_selectable_toggle_row.dart';
import '../../../../core/widgets/app_status_body.dart';
import '../../../auth/presentation/staff_compound.dart';
import '../../../shift/presentation/helpers/shift_time_formatting.dart';
import '../../domain/entities/admin_attendance_entity.dart';
import '../../domain/entities/admin_backend_entities.dart';
import '../../domain/entities/admin_gate_shifts_entity.dart';
import '../../domain/entities/admin_log_entry_entity.dart';
import '../../domain/usecases/assign_admin_cover.dart';
import '../../domain/usecases/get_admin_attendance.dart';
import '../../domain/usecases/get_admin_audit_log.dart';
import '../../domain/usecases/get_admin_cover_candidates.dart';
import '../../domain/usecases/get_admin_shift_board.dart';
import '../../domain/usecases/get_admin_staff_profile.dart';
import '../../domain/usecases/get_staff_directory.dart';
import '../../domain/usecases/schedule_admin_shift.dart';
import '../../domain/usecases/set_admin_staff_status.dart';
import '../../domain/usecases/update_admin_staff_member.dart';
import '../admin_routes.dart';
import '../cubit/admin_audit_cubit.dart';
import '../widgets/admin_attendance/admin_attendance_body.dart';
import '../widgets/admin_audit/admin_audit_body.dart';
import '../widgets/admin_cover/admin_cover_body.dart';
import '../widgets/admin_profile/admin_profile_body.dart';
import '../widgets/admin_shifts/admin_shifts_body.dart';

String _isoDateOf(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

class StaffAdminShiftsScreen extends StatefulWidget {
  const StaffAdminShiftsScreen({super.key});

  @override
  State<StaffAdminShiftsScreen> createState() => _StaffAdminShiftsScreenState();
}

class _StaffAdminShiftsScreenState extends State<StaffAdminShiftsScreen> {
  int _dayIndex = 0;

  List<DateTime> get _dates {
    final now = DateTime.now();
    return [for (var i = 0; i < 5; i++) now.add(Duration(days: i))];
  }

  static String? _nameForPeriod(
    AdminShiftPostEntity post,
    String period,
    bool isArabic,
  ) {
    for (final slot in post.shifts) {
      if (slot.period == period) {
        final name = isArabic
            ? (slot.nameAr ?? slot.nameEn)
            : (slot.nameEn ?? slot.nameAr);
        if (name != null && name.isNotEmpty) return name;
      }
    }
    return null;
  }

  Future<void> _scheduleFirstAvailable(
    BuildContext context,
    AdminShiftBoardEntity board,
    String workDate,
    VoidCallback reload,
  ) async {
    final staffResult = await StaffCompound.run(
      (compoundId) => serviceLocator<GetStaffDirectory>()(
        GetStaffDirectoryParams(compoundId: compoundId, group: 'security'),
      ),
    );
    if (!context.mounted) return;
    final staff = staffResult.toNullable() ?? const [];
    if (staff.isEmpty || board.posts.isEmpty) {
      context.showAppMessage(LocaleKeys.adminBackendNoStaff.tr());
      return;
    }
    final member = staff.first;
    final post = board.posts.first;
    final roleKey = member.roles.isNotEmpty ? member.roles.first : 'gate';
    final res = await serviceLocator<ScheduleAdminShift>()(
      ScheduleAdminShiftParams(
        staffMemberId: member.staffMemberId,
        roleKey: roleKey,
        postId: post.id,
        workDate: workDate,
        period: 'morning',
        isStandby: false,
      ),
    );
    if (!context.mounted) return;
    res.fold(
      context.showFailureMessage,
      (_) {
        context.showAppMessage(LocaleKeys.adminBackendShiftScheduled.tr());
        reload();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.adminMoreShifts.tr());
    final languageCode = context.locale.languageCode;
    final isArabic = languageCode == 'ar';
    final dates = _dates;
    final selectedDate = _isoDateOf(dates[_dayIndex]);
    return AppLoadView<AdminShiftBoardEntity>(
      key: ValueKey(selectedDate),
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminShiftBoard>()(
          GetAdminShiftBoardParams(
            compoundId: compoundId,
            date: selectedDate,
          ),
        ),
      ),
      backRow: backRow,
      builder: (context, board, reload) {
        final unguardedByPost = <int, String>{
          for (final u in board.unguarded) u.postId: u.scheduleId,
        };
        return AppScaffold(
          backRow: backRow,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminShiftsBody(
                days: [
                  for (final d in dates) dayAndDateOf(d, languageCode),
                ],
                initialDayIndex: _dayIndex,
                onDaySelected: (index) => setState(() => _dayIndex = index),
                gates: [
                  for (final post in board.posts)
                    AdminGateShiftsEntity(
                      id: unguardedByPost[post.id] ?? '${post.id}',
                      gateName: isArabic
                          ? (post.nameAr.isEmpty ? post.nameEn : post.nameAr)
                          : (post.nameEn.isEmpty ? post.nameAr : post.nameEn),
                      morning: _nameForPeriod(post, 'morning', isArabic) ??
                          LocaleKeys.adminShiftsUnguarded.tr(),
                      evening: _nameForPeriod(post, 'evening', isArabic) ??
                          LocaleKeys.adminShiftsUnguarded.tr(),
                      night: _nameForPeriod(post, 'night', isArabic),
                    ),
                ],
                onCoverPressed: (gate) async {
                  await context.push(AdminRoutes.cover(gate.id));
                  reload();
                },
              ),
              if (board.posts.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.calendar,
                  title: LocaleKeys.adminBackendNoShifts.tr(),
                  line: '',
                ),
            ],
          ),
          pinned: board.posts.isEmpty
              ? null
              : AppPinnedActions(
                  primary: AppPrimaryButton(
                    label: LocaleKeys.adminBackendScheduleShift.tr(),
                    icon: AppIcons.plus,
                    onPressed: () => _scheduleFirstAvailable(
                      context,
                      board,
                      selectedDate,
                      reload,
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class StaffAdminCoverScreen extends StatefulWidget {
  const StaffAdminCoverScreen({super.key, required this.shiftId});

  final String shiftId;

  @override
  State<StaffAdminCoverScreen> createState() => _StaffAdminCoverScreenState();
}

class _StaffAdminCoverScreenState extends State<StaffAdminCoverScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.adminCoverTitle.tr());
    return AppLoadView<List<AdminCoverCandidateEntity>>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminCoverCandidates>()(
          GetAdminCoverCandidatesParams(
            compoundId: compoundId,
            scheduleId: widget.shiftId,
          ),
        ),
      ),
      backRow: backRow,
      builder: (context, candidates, reload) {
        if (candidates.isEmpty) {
          return AppScaffold(
            backRow: backRow,
            body: AppStatusBody.message(
              icon: AppIcons.users,
              title: LocaleKeys.adminBackendNoCandidates.tr(),
              line: '',
            ),
          );
        }
        final safeIndex = _selectedIndex.clamp(0, candidates.length - 1);
        final selected = candidates[safeIndex];
        final selectedName = selected.name ??
            LocaleKeys.adminBackendStaffNumber
                .tr(namedArgs: {'id': '${selected.profileId}'});
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: AdminCoverBody(
              gateName: LocaleKeys.adminCoverTitle.tr(),
              when: widget.shiftId,
              initialPersonIndex: safeIndex,
              onPersonSelected: (index) =>
                  setState(() => _selectedIndex = index),
              people: [
                for (final c in candidates)
                  AppChoiceData(
                    icon: AppIcons.user,
                    title: c.name ??
                        LocaleKeys.adminBackendStaffNumber
                            .tr(namedArgs: {'id': '${c.profileId}'}),
                    line: c.isStandby
                        ? LocaleKeys.adminBackendStandby.tr()
                        : LocaleKeys.adminBackendRegular.tr(),
                  ),
              ],
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.adminCoverHint
                  .tr(namedArgs: {'name': selectedName}),
              primary: AppPrimaryButton(
                label: LocaleKeys.adminCoverSave.tr(),
                icon: AppIcons.check,
                isLoading: isBusy,
                onPressed: () => send(
                  () => serviceLocator<AssignAdminCover>()(
                    AssignAdminCoverParams(
                      scheduleId: widget.shiftId,
                      staffMemberId: selected.staffMemberId,
                    ),
                  ),
                  onSuccess: (_) {
                    context.showAppMessage(
                      LocaleKeys.adminBackendCoverAssigned.tr(),
                    );
                    context.pop();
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

class StaffAdminAttendanceScreen extends StatefulWidget {
  const StaffAdminAttendanceScreen({super.key});

  @override
  State<StaffAdminAttendanceScreen> createState() =>
      _StaffAdminAttendanceScreenState();
}

class _StaffAdminAttendanceScreenState
    extends State<StaffAdminAttendanceScreen> {
  int _filterIndex = 0;

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.adminMoreAttendance.tr());
    final today = _isoDateOf(DateTime.now());
    return AppLoadView<List<AdminAttendanceRowEntity>>(
      load: () => StaffCompound.run(
        (compoundId) => serviceLocator<GetAdminAttendance>()(
          GetAdminAttendanceParams(compoundId: compoundId, date: today),
        ),
      ),
      backRow: backRow,
      builder: (context, rows, reload) {
        final onTimeCount = rows
            .where((r) => r.state == 'on_time' || r.state == 'present')
            .length;
        final lateCount = rows.where((r) => r.state == 'late').length;
        final absentCount = rows
            .where((r) => r.state == 'absent' || r.state == 'no_show')
            .length;
        final filtered = switch (_filterIndex) {
          1 => rows.where((r) => r.state == 'late').toList(),
          2 => rows
              .where((r) => r.state == 'absent' || r.state == 'no_show')
              .toList(),
          _ => rows,
        };
        return AppScaffold(
          backRow: backRow,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminAttendanceBody(
                filters: [
                  LocaleKeys.commonAll.tr(),
                  LocaleKeys.adminAttendanceLate.tr(),
                  LocaleKeys.adminAttendanceAbsent.tr(),
                ],
                initialFilterIndex: _filterIndex,
                onFilterSelected: (index) =>
                    setState(() => _filterIndex = index),
                facts: [
                  AppFactData(
                    number: ltrIsolate('$onTimeCount'),
                    words: LocaleKeys.adminAttendanceOnTime.tr(),
                  ),
                  AppFactData(
                    number: ltrIsolate('$lateCount'),
                    words: LocaleKeys.adminAttendanceLateWords.tr(),
                  ),
                  AppFactData(
                    number: ltrIsolate('$absentCount'),
                    words: LocaleKeys.adminAttendanceAbsentWords.tr(),
                  ),
                ],
                people: [
                  for (final row in filtered)
                    () {
                      final name = row.name ??
                          LocaleKeys.adminBackendStaffNumber
                              .tr(namedArgs: {'id': '${row.profileId}'});
                      final expectedText = row.expectedAt != null
                          ? formatClock(clockOf(row.expectedAt!))
                          : '';
                      final line = row.startedAt != null
                          ? LocaleKeys.adminAttendanceExpectedArrived.tr(
                              namedArgs: {
                                'time': expectedText,
                                'arrived': formatClock(clockOf(row.startedAt!)),
                              },
                            )
                          : LocaleKeys.adminAttendanceExpectedNoClockIn.tr(
                              namedArgs: {'time': expectedText},
                            );
                      return AdminAttendanceEntity(
                        id: row.staffMemberId,
                        letter: firstLetter(name),
                        name: name,
                        line: line,
                        isLate:
                            row.state != 'on_time' && row.state != 'present',
                      );
                    }(),
                ],
              ),
              if (filtered.isEmpty)
                AppStatusBody.message(
                  icon: AppIcons.calendarCheck,
                  title: LocaleKeys.adminBackendNoAttendance.tr(),
                  line: '',
                ),
            ],
          ),
        );
      },
    );
  }
}

class StaffAdminAuditScreen extends StatelessWidget {
  const StaffAdminAuditScreen({super.key});

  static const int _pageSize = 30;
  static const List<String?> _sections = [
    null,
    'gates',
    'security',
    'emergency',
    'maintenance',
    'residents',
    'facilities',
    'desk',
    'announcements',
    'finance',
    'admin',
    'market',
    'account',
  ];

  static List<String> _sectionLabels() => [
        LocaleKeys.commonAll.tr(),
        LocaleKeys.adminAuditGates.tr(),
        LocaleKeys.adminBackendSecuritySection.tr(),
        LocaleKeys.adminBackendEmergencySection.tr(),
        LocaleKeys.adminAuditMaintenance.tr(),
        LocaleKeys.adminAuditResidents.tr(),
        LocaleKeys.adminBackendFacilitiesSection.tr(),
        LocaleKeys.adminBackendDeskSection.tr(),
        LocaleKeys.adminBackendAnnouncementsSection.tr(),
        LocaleKeys.adminAuditFinance.tr(),
        LocaleKeys.adminBackendAdminSection.tr(),
        LocaleKeys.adminBackendMarketSection.tr(),
        LocaleKeys.adminBackendAccountSection.tr(),
      ];

  static IconData _iconForSection(String section) => switch (section) {
        'gates' => AppIcons.logIn,
        'security' => AppIcons.shield,
        'emergency' => AppIcons.heartPulse,
        'maintenance' => AppIcons.wrench,
        'residents' => AppIcons.userCheck,
        'facilities' => AppIcons.building2,
        'desk' => AppIcons.inbox,
        'announcements' => AppIcons.megaphone,
        'finance' => AppIcons.wallet,
        _ => AppIcons.fileText,
      };

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.adminMoreAudit.tr());
    final isArabic = context.locale.languageCode == 'ar';
    final labels = _sectionLabels();
    return AppLoadView<List<List<AdminAuditEntryEntity>>>(
      load: () => StaffCompound.run(
        (compoundId) => loadAll([
          for (final section in _sections)
            serviceLocator<GetAdminAuditLog>()(
              GetAdminAuditLogParams(
                compoundId: compoundId,
                section: section,
                limit: _pageSize,
              ),
            ),
        ]),
      ),
      backRow: backRow,
      builder: (context, firstPages, reload) => BlocProvider(
        create: (_) => AdminAuditCubit(),
        child: BlocBuilder<AdminAuditCubit, AdminAuditState>(
          builder: (context, audit) {
            final index = audit.sectionIndex;
            final entries = [...firstPages[index], ...audit.extraOf(index)];
            final canLoadMore = !audit.finishedSections.contains(index) &&
                entries.length >= _pageSize;
            return AppBackendAction(
              builder: (context, isBusy, send) => AppScaffold(
                backRow: backRow,
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AdminAuditBody(
                      filters: [
                        for (var i = 0; i < labels.length; i++)
                          firstPages[i].length >= _pageSize
                              ? '${labels[i]} ${ltrIsolate('$_pageSize+')}'
                              : '${labels[i]} ${ltrIsolate('${firstPages[i].length}')}',
                      ],
                      initialFilterIndex: index,
                      onFilterSelected:
                          context.read<AdminAuditCubit>().selectSection,
                      entries: [
                        for (final e in entries)
                          AdminLogEntryEntity(
                            icon: _iconForSection(e.section),
                            sentence: [
                              isArabic
                                  ? (e.actorName ?? e.actorNameEn)
                                  : (e.actorNameEn ?? e.actorName),
                              e.action,
                              isArabic
                                  ? (e.subjectName ?? e.subjectNameEn)
                                  : (e.subjectNameEn ?? e.subjectName),
                            ]
                                .whereType<String>()
                                .where((part) => part.isNotEmpty)
                                .join(' · '),
                            area: _sectionLabelOf(e.section),
                            time: e.createdAt != null
                                ? formatClock(clockOf(e.createdAt!))
                                : '',
                          ),
                      ],
                    ),
                    if (entries.isEmpty)
                      AppStatusBody.message(
                        icon: AppIcons.fileText,
                        title: LocaleKeys.adminBackendNoAudit.tr(),
                        line: '',
                      ),
                  ],
                ),
                pinned: canLoadMore
                    ? AppPinnedActions(
                        primary: AppPrimaryButton(
                          label: LocaleKeys.adminBackendLoadMore.tr(),
                          icon: AppIcons.chevronDown,
                          isLoading: isBusy,
                          onPressed: () => send<List<AdminAuditEntryEntity>>(
                            () => StaffCompound.run(
                              (compoundId) =>
                                  serviceLocator<GetAdminAuditLog>()(
                                GetAdminAuditLogParams(
                                  compoundId: compoundId,
                                  section: _sections[index],
                                  before: entries.last.id,
                                  limit: _pageSize,
                                ),
                              ),
                            ),
                            onSuccess: (nextPage) => context
                                .read<AdminAuditCubit>()
                                .addPage(index, nextPage, _pageSize),
                          ),
                        ),
                      )
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }

  static String _sectionLabelOf(String section) {
    final index = _sections.indexOf(section);
    return index <= 0 ? section : _sectionLabels()[index];
  }
}

class StaffAdminProfileScreen extends StatelessWidget {
  const StaffAdminProfileScreen({super.key, required this.memberId});

  final String memberId;

  static String _rolesLabel(List<String> keys) => [
        for (final key in keys)
          for (final role in StaffRole.values)
            if (role.path == key) role.titleKey.tr(),
      ].join('، ');

  Future<void> _editRoles(
    BuildContext context,
    AdminStaffProfileEntity profile,
    VoidCallback reload,
  ) async {
    final selected = {...profile.roles};
    final saved = await showAppFloatingSheet<bool>(
      context,
      builder: (sheetContext) => _AdminEditRolesSheetWidget(
        initialRoles: selected,
        onSave: (roles) async {
          final result = await serviceLocator<UpdateAdminStaffMember>()(
            UpdateAdminStaffMemberParams(
              staffMemberId: profile.staffMemberId,
              roleKeys: roles.toList(growable: false),
              trade: profile.trade,
              postEn: profile.postEnglish,
              postAr: profile.postArabic,
            ),
          );
          if (!sheetContext.mounted) return;
          result.fold(
            sheetContext.showFailureMessage,
            (_) {
              sheetContext
                  .showAppMessage(LocaleKeys.adminBackendStaffUpdated.tr());
              Navigator.of(sheetContext).pop(true);
            },
          );
        },
      ),
    );
    if (saved == true) reload();
  }

  @override
  Widget build(BuildContext context) {
    final backRow = AppBackRow(title: LocaleKeys.adminProfileTitle.tr());
    final isArabic = context.locale.languageCode == 'ar';
    return AppLoadView<AdminStaffProfileEntity>(
      load: () => serviceLocator<GetAdminStaffProfile>()(memberId),
      backRow: backRow,
      builder: (context, profile, reload) {
        final post = isArabic
            ? (profile.postArabic ?? profile.postEnglish)
            : (profile.postEnglish ?? profile.postArabic);
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: AdminProfileBody(
              letter: firstLetter(profile.name),
              name: profile.name,
              role: _rolesLabel(profile.roles),
              isOnShift: profile.status == 'active',
              facts: [
                if (profile.status != null)
                  AppInfoLineData(
                    icon: AppIcons.shield,
                    label: LocaleKeys.adminBackendStatusLabel.tr(),
                    value: profile.status!,
                  ),
                if (post != null)
                  AppInfoLineData(
                    icon: AppIcons.mapPin,
                    label: LocaleKeys.adminBackendPostLabel.tr(),
                    value: post,
                  ),
                if (profile.trade != null)
                  AppInfoLineData(
                    icon: AppIcons.wrench,
                    label: LocaleKeys.adminBackendTradeLabel.tr(),
                    value: profile.trade!,
                  ),
                if (profile.shiftsThisWeek.isNotEmpty)
                  AppInfoLineData(
                    icon: AppIcons.clock,
                    label: LocaleKeys.adminProfileShift.tr(),
                    value: [
                      for (final s in profile.shiftsThisWeek.take(3))
                        '${s.workDate} (${s.period})',
                    ].join(' · '),
                  ),
                if (profile.maskedNationalId != null)
                  AppInfoLineData(
                    icon: AppIcons.idCard,
                    label: LocaleKeys.adminProfileNationalId.tr(),
                    value: ltrIsolate(profile.maskedNationalId!),
                  ),
                if (profile.phone != null)
                  AppInfoLineData(
                    icon: AppIcons.phone,
                    label: LocaleKeys.adminProfilePhone.tr(),
                    value: formatPhone(profile.phone!),
                  ),
              ],
            ),
            pinned: AppPinnedActions(
              secondary: AppSecondaryButton(
                label: LocaleKeys.adminProfileStop.tr(),
                icon: AppIcons.ban,
                onPressed: isBusy
                    ? null
                    : () async {
                        final confirmed = await showAppConfirmSheet(
                          context,
                          icon: AppIcons.ban,
                          title: LocaleKeys.adminProfileStopTitle
                              .tr(namedArgs: {'name': profile.name}),
                          message: LocaleKeys.adminProfileStopLine.tr(),
                          confirmLabel: LocaleKeys.adminProfileStop.tr(),
                          confirmIcon: AppIcons.ban,
                          cancelLabel: LocaleKeys.commonBack.tr(),
                        );
                        if (!confirmed || !context.mounted) return;
                        await send(
                          () => serviceLocator<SetAdminStaffStatus>()(
                            SetAdminStaffStatusParams(
                              staffMemberId: profile.staffMemberId,
                              status: 'suspended',
                            ),
                          ),
                          onSuccess: (_) {
                            context.showAppMessage(
                              LocaleKeys.adminBackendStaffSuspended.tr(),
                            );
                            context.go(AdminRoutes.staff);
                          },
                        );
                      },
              ),
              primary: AppPrimaryButton(
                label: LocaleKeys.adminProfileEditRole.tr(),
                icon: AppIcons.userCog,
                isLoading: isBusy,
                onPressed: () => _editRoles(context, profile, reload),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AdminEditRolesSheetWidget extends StatefulWidget {
  const _AdminEditRolesSheetWidget({
    required this.initialRoles,
    required this.onSave,
  });

  final Set<String> initialRoles;
  final Future<void> Function(Set<String> roles) onSave;

  @override
  State<_AdminEditRolesSheetWidget> createState() =>
      _AdminEditRolesSheetWidgetState();
}

class _AdminEditRolesSheetWidgetState
    extends State<_AdminEditRolesSheetWidget> {
  late final Set<String> _roles = {...widget.initialRoles};
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final role in StaffRole.values) ...[
          AppSelectableToggleRow(
            title: role.titleKey.tr(),
            initialValue: _roles.contains(role.path),
            onChanged: (enabled) => setState(() {
              if (enabled) {
                _roles.add(role.path);
              } else {
                _roles.remove(role.path);
              }
            }),
          ),
          Gap.h8,
        ],
        Gap.h12,
        AppPrimaryButton(
          label: LocaleKeys.adminBackendSaveRoles.tr(),
          icon: AppIcons.check,
          isLoading: _saving,
          onPressed: _roles.isEmpty
              ? null
              : () async {
                  setState(() => _saving = true);
                  await widget.onSave(_roles);
                  if (mounted) setState(() => _saving = false);
                },
        ),
      ],
    );
  }
}
