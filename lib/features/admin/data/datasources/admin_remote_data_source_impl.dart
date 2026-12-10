import '../../../../core/network/rpc_client.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/admin_backend_entities.dart';
import '../../domain/entities/staff_directory_entity.dart';
import 'admin_remote_data_source.dart';

class AdminRemoteDataSourceImpl implements AdminRemoteDataSource {
  AdminRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  @override
  Future<List<StaffDirectoryEntity>> getStaff({
    required int compoundId,
    String? group,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('staff_list', {
      'p_compound_id': compoundId,
      'p_group': group,
    });
    return [
      for (final row in rows)
        StaffDirectoryEntity(
          staffMemberId: row.readStringOrDefault('staff_member_id'),
          profileId: row.readIntOrNull('profile_id'),
          name: row.readStringOrDefault('name'),
          roles: row.readListOfStrings('roles'),
          status: row.readStringOrNull('status'),
          postArabic: row.readStringOrNull('post_a'),
          postEnglish: row.readStringOrNull('post_e'),
          isOnDuty: row.readBoolOrDefault('on_duty'),
        ),
    ];
  }

  @override
  Future<AdminOverviewEntity> getOverview(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'admin_overview',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    return AdminOverviewEntity(
      today: json.readStringOrNull('today'),
      entriesToday: json.readIntOrNull('entries_today') ?? 0,
      openTasks: json.readIntOrNull('open_tasks') ?? 0,
      openIncidents: json.readIntOrNull('open_incidents') ?? 0,
      guardsOnDuty: json.readIntOrNull('guards_on_duty') ?? 0,
      collectionPercent: json.readIntOrNull('collection_percent') ?? 0,
      needsDecision: [
        for (final item in json.readListOfMaps('needs_decision'))
          AdminOverviewDecisionEntity(
            id: item.readStringOrNull('schedule_id') ??
                item.readStringOrNull('id') ??
                '',
            kind: item.readStringOrNull('kind') ??
                item.readStringOrNull('type') ??
                'absence',
            title: item.readStringOrNull('title') ??
                item.readStringOrNull('name_a') ??
                item.readStringOrNull('name_e') ??
                item.readStringOrNull('name') ??
                '',
            line: item.readStringOrNull('line') ??
                item.readStringOrNull('period') ??
                item.readStringOrNull('detail') ??
                '',
          ),
      ],
    );
  }

  @override
  Future<AdminRolesDirectoryEntity> getRoles(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'admin_roles',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    return AdminRolesDirectoryEntity(
      roles: [
        for (final row in json.readListOfMaps('roles'))
          AdminRoleInfoEntity(
            key: row.readStringOrDefault('key'),
            groupKey: row.readStringOrNull('group_key'),
            titleAr: row.readStringOrDefault('title_a'),
            titleEn: row.readStringOrDefault('title_e'),
            requiresShiftStart: row.readBoolOrDefault('requires_shift_start'),
            staffCount: row.readIntOrNull('staff_count') ?? 0,
            permissionCodes: row.readListOfStrings('permission_codes'),
          ),
      ],
      permissions: [
        for (final row in json.readListOfMaps('permissions'))
          AdminPermissionInfoEntity(
            code: row.readStringOrDefault('code'),
            titleAr: row.readStringOrDefault('title_a'),
            titleEn: row.readStringOrDefault('title_e'),
            description: row.readStringOrNull('description'),
          ),
      ],
    );
  }

  @override
  Future<AdminSettingsEntity> getSettings(int compoundId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'admin_settings',
          {'p_compound_id': compoundId},
        ) ??
        const <String, dynamic>{};
    final settings =
        json.readMapOrNull('settings') ?? const <String, dynamic>{};
    return AdminSettingsEntity(
      bookingHorizonDays: settings.readIntOrNull('booking_horizon_days') ?? 0,
      bookingsPerUnitWeek:
          settings.readIntOrNull('bookings_per_unit_week') ?? 0,
      bookingReminderMinutes:
          settings.readIntOrNull('booking_reminder_minutes') ?? 0,
      bookingCheckinGraceMinutes:
          settings.readIntOrNull('booking_checkin_grace_minutes') ?? 0,
      cancellationFreeWindowHours:
          settings.readIntOrNull('cancellation_free_window_hours') ?? 0,
      allowRefundExceptionAfterWindow:
          settings.readBoolOrDefault('allow_refund_exception_after_window'),
      feeRates: [
        for (final rate in json.readListOfMaps('fee_rates'))
          AdminFeeRateEntity(
            id: rate.readStringOrDefault('id'),
            billType: rate.readStringOrDefault('bill_type'),
            period: rate.readStringOrDefault('period'),
            unitType: rate.readStringOrNull('unit_type'),
            amountPiastres: rate.readIntOrNull('amount_piastres') ?? 0,
            perSqm: rate.readBoolOrDefault('per_sqm'),
            payer: rate.readStringOrNull('payer'),
          ),
      ],
    );
  }

  @override
  Future<AdminShiftBoardEntity> getShiftBoard({
    required int compoundId,
    required String date,
  }) async {
    final params = {'p_compound_id': compoundId, 'p_date': date};
    final boardFuture =
        _rpc.callRpcFunctionReturningObject('admin_shift_board', params);
    final unguardedFuture =
        _rpc.callRpcFunctionReturningList('unguarded_shifts', params);
    final board = await boardFuture ?? const <String, dynamic>{};
    final unguardedRows = await unguardedFuture;
    return AdminShiftBoardEntity(
      date: board.readStringOrNull('date') ?? date,
      periods: board.readListOfStrings('periods'),
      posts: [
        for (final post in board.readListOfMaps('posts'))
          AdminShiftPostEntity(
            id: post.readIntOrNull('id') ?? 0,
            nameAr: post.readStringOrDefault('name_a'),
            nameEn: post.readStringOrDefault('name_e'),
            gateId: post.readIntOrNull('gate_id'),
            shifts: [
              for (final slot in post.readListOfMaps('shifts'))
                AdminShiftSlotEntity(
                  scheduleId: slot.readStringOrDefault('schedule_id'),
                  period: slot.readStringOrDefault('period'),
                  staffMemberId: slot.readStringOrNull('staff_member_id'),
                  profileId: slot.readIntOrNull('profile_id'),
                  nameAr: slot.readStringOrNull('name_a'),
                  nameEn: slot.readStringOrNull('name_e'),
                  status: slot.readStringOrNull('status'),
                  isStandby: slot.readBoolOrDefault('is_standby'),
                ),
            ],
          ),
      ],
      unguarded: [
        for (final row in unguardedRows)
          AdminUnguardedShiftEntity(
            postId: row.readIntOrNull('post_id') ?? 0,
            period: row.readStringOrDefault('period'),
            scheduleId: row.readStringOrDefault('schedule_id'),
          ),
      ],
    );
  }

  @override
  Future<void> scheduleShift({
    required String staffMemberId,
    required String roleKey,
    int? postId,
    required String workDate,
    required String period,
    required bool isStandby,
  }) =>
      _rpc.callRpcFunction('schedule_shift', {
        'p_staff_member_id': staffMemberId,
        'p_role_key': roleKey,
        'p_post_id': postId,
        'p_work_date': workDate,
        'p_period': period,
        'p_is_standby': isStandby,
      });

  @override
  Future<List<AdminCoverCandidateEntity>> getCoverCandidates({
    required int compoundId,
    required String scheduleId,
  }) async {
    final candidatesFuture = _rpc.callRpcFunctionReturningList(
      'cover_candidates',
      {'p_schedule_id': scheduleId},
    );
    final staffFuture = getStaff(compoundId: compoundId);
    final candidates = await candidatesFuture;
    final staff = await staffFuture;
    final nameByMember = {
      for (final s in staff) s.staffMemberId: s.name,
    };
    final nameByProfile = {
      for (final s in staff)
        if (s.profileId != null) s.profileId!: s.name,
    };
    return [
      for (final row in candidates)
        () {
          final memberId = row.readStringOrDefault('staff_member_id');
          final profileId = row.readIntOrNull('profile_id') ?? 0;
          return AdminCoverCandidateEntity(
            staffMemberId: memberId,
            profileId: profileId,
            isStandby: row.readBoolOrDefault('is_standby'),
            name: nameByMember[memberId] ?? nameByProfile[profileId],
          );
        }(),
    ];
  }

  @override
  Future<void> assignCover({
    required String scheduleId,
    required String staffMemberId,
  }) =>
      _rpc.callRpcFunction('assign_cover', {
        'p_schedule_id': scheduleId,
        'p_staff_member_id': staffMemberId,
      });

  @override
  Future<List<AdminAttendanceRowEntity>> getAttendance({
    required int compoundId,
    required String date,
  }) async {
    final rowsFuture = _rpc.callRpcFunctionReturningList('attendance', {
      'p_compound_id': compoundId,
      'p_date': date,
    });
    final staffFuture = getStaff(compoundId: compoundId);
    final rows = await rowsFuture;
    final staff = await staffFuture;
    final nameByMember = {
      for (final s in staff) s.staffMemberId: s.name,
    };
    final nameByProfile = {
      for (final s in staff)
        if (s.profileId != null) s.profileId!: s.name,
    };
    return [
      for (final row in rows)
        () {
          final memberId = row.readStringOrDefault('staff_member_id');
          final profileId = row.readIntOrNull('profile_id') ?? 0;
          return AdminAttendanceRowEntity(
            staffMemberId: memberId,
            profileId: profileId,
            name: nameByProfile[profileId] ?? nameByMember[memberId],
            expectedAt: row.readLocalDateTimeOrNull('expected_at'),
            startedAt: row.readLocalDateTimeOrNull('started_at'),
            state: row.readStringOrDefault('state'),
          );
        }(),
    ];
  }

  @override
  Future<List<AdminAuditEntryEntity>> getAuditLog({
    required int compoundId,
    String? section,
    String? from,
    String? to,
    String? before,
    required int limit,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('audit_log', {
      'p_compound_id': compoundId,
      'p_section': section,
      'p_from': from,
      'p_to': to,
      'p_before': before,
      'p_limit': limit,
    });
    return [
      for (final row in rows)
        AdminAuditEntryEntity(
          id: row.readStringOrDefault('id'),
          section: row.readStringOrDefault('section'),
          action: row.readStringOrDefault('action'),
          subjectType: row.readStringOrNull('subject_type'),
          subjectId: row.readStringOrNull('subject_id'),
          createdAt: row.readLocalDateTimeOrNull('created_at'),
          actorProfileId: row.readIntOrNull('actor_profile_id'),
          actorName: row.readStringOrNull('actor_name'),
          actorNameEn: row.readStringOrNull('actor_name_e'),
          subjectName: row.readStringOrNull('subject_name'),
          subjectNameEn: row.readStringOrNull('subject_name_e'),
        ),
    ];
  }

  @override
  Future<AdminStaffProfileEntity> getStaffProfile(String staffMemberId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
          'staff_profile',
          {'p_staff_member_id': staffMemberId},
        ) ??
        const <String, dynamic>{};
    final post = json.readMapOrNull('post');
    return AdminStaffProfileEntity(
      staffMemberId: json.readStringOrNull('staff_member_id') ?? staffMemberId,
      profileId: json.readIntOrNull('profile_id'),
      status: json.readStringOrNull('status'),
      trade: json.readStringOrNull('trade'),
      postArabic: post?.readStringOrNull('name_a'),
      postEnglish: post?.readStringOrNull('name_e'),
      name: json.readStringOrDefault('name'),
      roles: json.readListOfStrings('roles'),
      maskedNationalId: json.readStringOrNull('masked_national_id'),
      phone: json.readStringOrNull('phone'),
      shiftsThisWeek: [
        for (final shift in json.readListOfMaps('shifts_this_week'))
          AdminStaffShiftItemEntity(
            workDate: shift.readStringOrDefault('work_date'),
            period: shift.readStringOrDefault('period'),
            roleKey: shift.readStringOrNull('role_key'),
            isStandby: shift.readBoolOrDefault('is_standby'),
          ),
      ],
    );
  }

  @override
  Future<void> updateStaffMember({
    required String staffMemberId,
    required List<String> roleKeys,
    String? trade,
    int? postId,
    String? postEn,
    String? postAr,
  }) =>
      _rpc.callRpcFunction('update_staff_member', {
        'p_staff_member_id': staffMemberId,
        'p_role_keys': roleKeys,
        'p_trade': trade,
        'p_post_id': postId,
        'p_post_e': postEn,
        'p_post_a': postAr,
      });

  @override
  Future<void> setStaffStatus({
    required String staffMemberId,
    required String status,
  }) async {
    final actorProfileId =
        await _rpc.callRpcFunctionReturningScalar<int>('auth_profile_id');
    await _rpc.callRpcFunction('set_staff_status', {
      'p_actor_profile_id': actorProfileId,
      'p_staff_member_id': staffMemberId,
      'p_status': status,
    });
  }
}
