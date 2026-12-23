import 'package:flutter_test/flutter_test.dart';
import 'package:kmpndi_staff/core/network/edge_function_client.dart';
import 'package:kmpndi_staff/core/network/rpc_client.dart';
import 'package:kmpndi_staff/core/network/storage_files.dart'; //
import 'package:kmpndi_staff/core/utils/json_x.dart';
import 'package:kmpndi_staff/core/utils/pg_interval.dart';
import 'package:kmpndi_staff/features/admin/data/datasources/admin_remote_data_source_impl.dart';
import 'package:kmpndi_staff/features/announcements/data/datasources/announcements_remote_data_source_impl.dart';
import 'package:kmpndi_staff/features/desk/data/datasources/desk_remote_data_source_impl.dart';
import 'package:kmpndi_staff/features/desk/domain/entities/desk_backend_entities.dart';
import 'package:kmpndi_staff/features/finance/data/datasources/finance_remote_data_source_impl.dart';
import 'package:kmpndi_staff/features/notifications/data/datasources/notifications_remote_data_source_impl.dart';
import 'package:kmpndi_staff/features/planner/data/datasources/planner_remote_data_source_impl.dart';
import 'package:kmpndi_staff/features/emergency/data/datasources/emergency_remote_data_source_impl.dart';
import 'package:kmpndi_staff/features/gate/data/datasources/gate_remote_data_source_impl.dart';
import 'package:kmpndi_staff/features/gate/domain/entities/gate_incident_type.dart';
import 'package:kmpndi_staff/features/gate/domain/entities/gate_patrol_result.dart';
import 'package:kmpndi_staff/features/gate/domain/entities/gate_scan_decision.dart';
import 'package:kmpndi_staff/features/residents/data/datasources/residents_remote_data_source_impl.dart';
import 'package:kmpndi_staff/features/security/data/datasources/security_remote_data_source_impl.dart';
import 'package:kmpndi_staff/features/tech/data/datasources/tech_remote_data_source_impl.dart';

/// Answers each RPC with the shape the dev database returns (read from the
/// function definitions on 2026-12-09) and remembers the calls.
class _FakeStorageFiles extends Fake implements StorageFiles {} //

class _FakeRpcClient implements RpcClient {
  _FakeRpcClient(this.answers);

  final Map<String, Object?> answers;
  final List<(String, DataMap?)> calls = [];

  @override
  Future<Object?> callRpcFunction(String function, [DataMap? params]) async {
    calls.add((function, params));
    return answers[function];
  }

  @override
  Future<Object?> callRpcFunctionKeepingNulls(
    String function,
    DataMap params,
  ) =>
      callRpcFunction(function, params);

  @override
  Future<DataList> callRpcFunctionReturningList(
    String function, [
    DataMap? params,
  ]) async {
    final result = await callRpcFunction(function, params);
    return [
      if (result is List)
        for (final row in result)
          if (row is Map) Map<String, dynamic>.from(row),
    ];
  }

  @override
  Future<DataMap?> callRpcFunctionReturningObject(
    String function, [
    DataMap? params,
  ]) async {
    final result = await callRpcFunction(function, params);
    // Like RpcClient: a table's first row stands for the object.
    final first = result is List && result.isNotEmpty ? result.first : result;
    return first is Map ? Map<String, dynamic>.from(first) : null;
  }

  @override
  Future<T> callRpcFunctionReturningScalar<T>(
    String function, [
    DataMap? params,
  ]) async =>
      await callRpcFunction(function, params) as T;
}

class _UnusedEdgeFunctionClient implements EdgeFunctionClient {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('no edge function in this test');
}

void main() {
  test('gates_status: a list of gates', () async {
    final rpc = _FakeRpcClient({
      'gates_status': [
        {
          'gate_id': 1,
          'name': 'Main Gate',
          'entries_last_hour': 12,
          'scanner_last_bundle_at': '2026-12-09T18:00:00+00:00',
        },
      ],
    });

    final gates = await SecurityRemoteDataSourceImpl(rpc).getGatesStatus(1);

    expect(gates.single.name, 'Main Gate');
    expect(gates.single.entriesLastHour, 12);
    expect(gates.single.lastBundleAt, isNotNull);
  });

  test('active emergency with the gates that did not acknowledge', () async {
    final rpc = _FakeRpcClient({
      'active_emergency_info': {
        'emergency_id': 'em-1',
        'kind': 'fire',
        'place': 'B',
        'declared_at': '2026-12-09T19:00:00+00:00',
        'declared_by_name': 'مدير الأمن',
      },
      'emergency_status': {
        'acknowledged': 1,
        'total': 2,
        'missing': [
          {
            'gate_id': 2,
            'gate_name': 'Back Gate',
            'gate_name_a': 'البوابة الخلفية'
          },
        ],
      },
    });

    final emergency =
        await EmergencyRemoteDataSourceImpl(rpc).getActiveEmergency(1);

    expect(emergency!.emergencyId, 'em-1');
    expect(emergency.kind, 'fire');
    expect(emergency.acknowledgedGates, 1);
    expect(emergency.totalGates, 2);
    expect(emergency.missingGateNames, ['البوابة الخلفية']);
  });

  test('no active emergency', () async {
    final rpc = _FakeRpcClient({'active_emergency_info': null});

    expect(
        await EmergencyRemoteDataSourceImpl(rpc).getActiveEmergency(1), isNull);
    expect(rpc.calls.length, 1);
  });

  test('registration_review_data', () async {
    final rpc = _FakeRpcClient({
      'registration_review_data': {
        'registration_id': 'reg-1',
        'name_ar': 'سارة أحمد',
        'name_en': 'Sara Ahmed',
        'version': 3,
        'masked_national_id': '•••• 1234',
        'developer_record': 'matched',
        'same_id_other_profiles': 2,
        'phone': '•••• 3437',
      },
    });

    final review =
        await ResidentsRemoteDataSourceImpl(rpc).getRegistrationReview('reg-1');

    expect(review.version, 3);
    expect(review.name, 'سارة أحمد');
    expect(review.developerMatch, 'matched');
    expect(review.otherProfilesCount, 2);
  });

  test('residents_inbox: titles from listings and complaints only', () async {
    final rpc = _FakeRpcClient({
      'residents_inbox': [
        {
          'kind': 'registration',
          'id': 'r-1',
          'created_at': '2026-12-09T10:00:00+00:00',
          'summary': {
            'profile_id': 4,
            'unit_id': 9,
            'relationship': 'owner',
            'status': 'submitted',
            'version': 2
          },
        },
        {
          'kind': 'listing',
          'id': 'l-1',
          'created_at': '2026-12-09T11:00:00+00:00',
          'summary': {
            'seller_profile_id': 5,
            'unit_id': 3,
            'category': 'furniture',
            'title': 'كنبة',
            'status': 'pending',
            'open_reports': 0
          },
        },
      ],
    });

    final rows = await ResidentsRemoteDataSourceImpl(rpc).getInbox(1);

    expect(rows[0].title, isNull);
    expect(rows[0].line, 'owner');
    expect(rows[0].version, 2);
    expect(rows[1].title, 'كنبة');
    expect(rows[1].line, 'furniture');
  });

  test('task_detail adds the resident and the entry permission', () async {
    final rpc = _FakeRpcClient({
      'my_tasks': <Object?>[],
      'task_detail': {
        'id': 'wo-1',
        'status': 'assigned',
        'version': 4,
        'description': 'تسريب',
        'place': 'المطبخ',
        'unit_name': 'A3',
        'allow_entry_when_away': true,
        'resident_first_name': 'محمود',
        'resident_phone': '201000000000',
      },
    });

    final task = await TechRemoteDataSourceImpl(rpc).getTask('wo-1');

    expect(task.version, 4);
    expect(task.residentName, 'محمود');
    expect(task.allowsEntryWhenAway, isTrue);
    expect(task.place, 'المطبخ');
  });

  test('a plate is checked with record_plate as the officer', () async {
    final rpc = _FakeRpcClient({
      'auth_profile_id': 2,
      'record_plate': {
        'decision': 'refused',
        'reason_code': 'unknown_plate',
        'advice': true,
      },
    });

    final outcome = await GateRemoteDataSourceImpl(
      rpc,
      _UnusedEdgeFunctionClient(),
    ).checkPlate(gateId: 1, letters: 'ب ت', digits: '123');

    expect(outcome.decision, GateScanDecision.refused);
    expect(outcome.reasonCode, 'unknown_plate');
    final (function, params) = rpc.calls.last;
    expect(function, 'record_plate');
    expect(params!['p_actor_profile_id'], 2);
    expect(params['p_gate_id'], 1);
    expect(params['p_scan_id'], isA<String>());
  });

  test('a patrol starts, then each scan moves to the next point', () async {
    final rpc = _FakeRpcClient({
      'start_patrol': {'id': 'run-1', 'route_key': 'night'},
      'my_patrol': {
        'done': 1,
        'total': 4,
        'next_point': {'name': 'النادي', 'what_to_check': 'الأبواب مقفولة'},
      },
      'scan_patrol_point': {'id': 'scan-1'},
    });
    final gate = GateRemoteDataSourceImpl(rpc, _UnusedEdgeFunctionClient());

    final started = await gate.startPatrol('night');
    final scanned = await gate.scanPatrolPoint(
      runId: started.runId,
      tagCode: 'TEST-PT-02',
      result: GatePatrolResult.ok,
    );

    expect(started.runId, 'run-1');
    expect(scanned.doneCount, 1);
    expect(scanned.totalCount, 4);
    expect(scanned.nextPointName, 'النادي');
    expect(scanned.isFinished, isFalse);
    expect(rpc.calls.map((call) => call.$1),
        ['start_patrol', 'my_patrol', 'scan_patrol_point', 'my_patrol']);
  });

  test('a report returns the incident id', () async {
    final rpc = _FakeRpcClient({
      'report_incident': {'incident_id': 41, 'similar_open_incident_id': null},
    });

    final id = await GateRemoteDataSourceImpl(rpc, _UnusedEdgeFunctionClient())
        .reportIncident(
      compoundId: 1,
      type: GateIncidentType.damage,
      place: 'البوابة الرئيسية',
    );

    expect(id, 41);
    expect(rpc.calls.single.$2!['p_type_code'], 'damage');
  });

  test('Postgres intervals', () {
    expect(parsePgInterval('03:04:05.12'),
        const Duration(hours: 3, minutes: 4, seconds: 5));
    expect(
        parsePgInterval('2 days 01:00:00'), const Duration(days: 2, hours: 1));
    expect(parsePgInterval('1 day'), const Duration(days: 1));
    expect(parsePgInterval('soon'), isNull);
  });

  test('desk_home and parcels_list', () async {
    final rpc = _FakeRpcClient({
      'desk_home': {
        'waiting': 3,
        'on_the_way': 1,
        'delivered': 9,
        'longest_waiting': 'p-1'
      },
      'parcels_list': [
        {
          'id': 'p-1',
          'unit_id': 4,
          'carrier': 'bosta',
          'delivery_way': 'pickup',
          'status': 'waiting',
          'waiting_time': '1 day 02:00:00',
          'call_attempts': 2
        },
      ],
    });
    final desk = DeskRemoteDataSourceImpl(rpc, _FakeStorageFiles()); //

    final home = await desk.getHome(1);
    final parcels =
        await desk.getParcels(compoundId: 1, status: DeskParcelStatus.waiting);

    expect(home.waitingCount, 3);
    expect(home.longestWaitingParcelId, 'p-1');
    expect(parcels.single.unitId, 4);
    expect(parcels.single.waitingFor, const Duration(days: 1, hours: 2));
    expect(rpc.calls.last.$2!['p_filter'], 'waiting');
  });

  test('security_home sums today\'s patrol runs', () async {
    final rpc = _FakeRpcClient({
      'security_home': {
        'open_incidents': 2,
        'night_round_progress': [
          {'run_id': 'r-1', 'done': 3, 'remaining': 1},
          {'run_id': 'r-2', 'done': 0, 'remaining': 4},
        ],
        'needs_decision': [
          {'profile_id': 7, 'schedule_id': 's-1'}
        ],
      },
    });

    final summary = await SecurityRemoteDataSourceImpl(rpc).getSummary(1);

    expect(summary.openIncidentsCount, 2);
    expect(summary.patrolDoneCount, 3);
    expect(summary.patrolTotalCount, 8);
    expect(summary.lateGuardProfileIds, [7]);
  });

  test('technicians on shift get their names from planner_staff', () async {
    final rpc = _FakeRpcClient({
      'technicians_on_shift': [
        {
          'profile_id': 5,
          'trade': 'plumbing',
          'open_tasks': 2,
          'status': 'break'
        },
      ],
      'planner_staff': [
        {'profile_id': 5, 'name_ar': 'تامر', 'name_en': 'Tamer'},
      ],
      'planner_home': [
        {
          'in_progress': 4,
          'waiting_for_part': 1,
          'decision_list': ['wo-1']
        },
      ],
    });
    final planner = PlannerRemoteDataSourceImpl(rpc);

    final technicians = await planner.getTechnicians(1);
    final summary = await planner.getSummary(1);

    expect(technicians.single.name, 'تامر');
    expect(technicians.single.status, 'break');
    expect(summary.inProgressCount, 4);
    expect(summary.decisionOrderIds, ['wo-1']);
  });

  test('refund_detail', () async {
    final rpc = _FakeRpcClient({
      'refund_detail': {
        'refund_id': 'rf-1',
        'status': 'pending',
        'amount_piastres': 150000,
        'customer_reason': 'تأجيل',
        'booking': {
          'starts_at': '2026-12-12T16:00:00+00:00',
          'facility': {'title_a': 'القاعة', 'title_e': 'Hall'},
        },
        'requested_by': {'profile_id': 2, 'name': 'محمود'},
      },
    });

    final refund = await FinanceRemoteDataSourceImpl(rpc).getRefund('rf-1');

    expect(refund.amountPiastres, 150000);
    expect(refund.facilityTitle, 'القاعة');
    expect(refund.requestedByName, 'محمود');
  });

  test('resident_profile parses profile, memberships, vehicles and passes',
      () async {
    final rpc = _FakeRpcClient({
      'resident_profile': {
        'profile_id': 42,
        'name_ar': 'عمر منصور',
        'name_en': 'Omar Mansour',
        'masked_national_id': '**********4417',
        'phone': '201012345627',
        'phone_masked': false, //
        'memberships': [
          {
            'membership_id': 'm-1',
            'compound_id': 1,
            'unit_id': 27,
            'unit_name': 'فيلا 27',
            'role': 'owner',
            'is_primary': true,
            'starts_on': '2025-01-01',
            'ends_on': null,
            'permissions': {
              'visitor_passes': true,
              'family_members': true,
              'facility_booking': false,
              'register_cars': true,
            },
            'household': [
              {'profile_id': 43, 'name': 'سارة', 'role': 'family'},
            ],
            'open_dues_piastres': 250000,
            'restrictions': [
              {
                'id': 'res-1',
                'reason': 'تأخر سداد',
                'services': ['facility_booking'],
                'created_at': '2026-12-01T10:00:00+00:00',
              },
            ],
            'suspensions': [
              {
                'id': 'sus-1',
                'kind': 'temporary',
                'starts_on': '2026-12-01',
                'ends_on': '2026-12-15',
              },
            ],
          },
        ],
        'vehicles': [
          {
            'id': 'v-1',
            'unit_id': 27,
            'plate': 'س ج د 1234',
            'make_model': 'Toyota Corolla',
            'status': 'active',
          },
        ],
        'active_passes': 3,
      },
    });

    final profile =
        await ResidentsRemoteDataSourceImpl(rpc).getResidentProfile(42);

    expect(rpc.calls.single.$1, 'resident_profile');
    expect(rpc.calls.single.$2, {'p_profile_id': 42});
    expect(profile.profileId, 42);
    expect(profile.displayName('ar'), 'عمر منصور');
    expect(profile.displayName('en'), 'Omar Mansour');
    expect(profile.maskedNationalId, '**********4417');
    expect(profile.activePasses, 3);
    expect(profile.totalHouseholdCount, 1);
    expect(profile.totalOpenDuesPiastres, 250000);
    expect(profile.totalRestrictionsCount, 1);
    expect(profile.totalSuspensionsCount, 1);
    expect(profile.primaryMembership?.unitName, 'فيلا 27');
    expect(profile.primaryMembership?.permissions.visitorPasses, isTrue);
    expect(profile.primaryMembership?.permissions.facilityBooking, isFalse);
    expect(profile.vehicles.single.plate, 'س ج د 1234');
  });

  test('complaints_list and registration_review_data expose profile ids',
      () async {
    final rpc = _FakeRpcClient({
      'complaints_list': [
        {
          'id': 'c-1',
          'subject': 'ضوضاء',
          'complainant_profile_id': 19,
          'complainant_name': 'أحمد',
          'unit_name': 'شقة 5ب',
          'status': 'open',
        },
      ],
      'registration_review_data': {
        'version': 2,
        'profile_id': 88,
        'name_ar': 'كريم',
        'masked_national_id': '**********1234',
      },
    });
    final residents = ResidentsRemoteDataSourceImpl(rpc);

    final complaints = await residents.getComplaints(
      compoundId: 1,
      status: 'open',
    );
    final review = await residents.getRegistrationReview('reg-1');

    expect(complaints.single.complainantProfileId, 19);
    expect(review.profileId, 88);
  });

  test('unread_notification_count and mark_notifications_read', () async {
    final rpc = _FakeRpcClient({
      'unread_notification_count': 5,
      'mark_notifications_read': null,
    });
    final notifications = NotificationsRemoteDataSourceImpl(rpc);

    final count = await notifications.getUnreadCount();
    await notifications.markRead(const ['n-1', 'n-2']);

    expect(count, 5);
    expect(rpc.calls[0].$1, 'unread_notification_count');
    expect(rpc.calls[1].$1, 'mark_notifications_read');
    expect(rpc.calls[1].$2, {
      'p_ids': ['n-1', 'n-2'],
    });
  });

  test('lost_reports_for_item reads the open reports, likely first', () async { //
    final rpc = _FakeRpcClient({ //
      'lost_reports_for_item': [ //
        { //
          'lost_report_id': 'lr-1', //
          'what': 'keys', //
          'description': 'سلسلة زرقاء', //
          'lost_on': '2026-12-13', //
          'lost_around': 'الجراج', //
          'reporter_profile_id': 7, //
          'reporter_name': 'أحمد عبدالله', //
          'reporter_phone': '+201000000000', //
          'unit_name': 'Villa 30', //
          'is_likely_match': true, //
        }, //
      ], //
    }); //

    final reports = await DeskRemoteDataSourceImpl(rpc, _FakeStorageFiles()) //
        .getLostReportsForItem('fi-1'); //

    expect(rpc.calls.single.$1, 'lost_reports_for_item'); //
    expect(rpc.calls.single.$2, {'p_found_item_id': 'fi-1'}); //
    expect(reports.single.id, 'lr-1'); //
    expect(reports.single.isLikelyMatch, isTrue); //
    expect(reports.single.reporterName, 'أحمد عبدالله'); //
    expect(reports.single.unitName, 'Villa 30'); //
  });

  test('close_incident sends incident id, outcome code and trimmed note',
      () async {
    final rpc = _FakeRpcClient({'close_incident': null});

    await SecurityRemoteDataSourceImpl(rpc).closeIncident(
      incidentId: 99,
      outcomeCode: 'resolved',
      note: '  تم التعامل  ',
    );

    expect(rpc.calls.single.$1, 'close_incident');
    expect(rpc.calls.single.$2, {
      'p_incident_id': 99,
      'p_outcome_code': 'resolved',
      'p_note': 'تم التعامل',
    });
  });

  test('mp_list_zones parses id, name_e, name_a and compound', () async {
    final rpc = _FakeRpcClient({
      'mp_list_zones': [
        {'id': 3, 'name_e': 'Zone A', 'name_a': 'المنطقة أ', 'compound': 1},
      ],
    });

    final zones = await AnnouncementsRemoteDataSourceImpl(rpc, _FakeStorageFiles()) //
        .getZones(1); //

    expect(rpc.calls.single.$1, 'mp_list_zones');
    expect(rpc.calls.single.$2, {'p_compound_id': 1});
    expect(zones.single.id, 3);
    expect(zones.single.displayName('ar'), 'المنطقة أ');
    expect(zones.single.displayName('en'), 'Zone A');
    expect(zones.single.compoundId, 1);
  });

  test('announcements audience_count with zone and schedule_announcement',
      () async {
    final rpc = _FakeRpcClient({
      'audience_count': 44,
      'save_announcement': {'id': 77},
      'schedule_announcement': null,
    });
    final ds = AnnouncementsRemoteDataSourceImpl(rpc, _FakeStorageFiles()); //

    final count = await ds.countAudience(
      compoundId: 1,
      audienceKind: 'zone',
      audienceId: 3,
    );
    await ds.publishNew(
      compoundId: 1,
      typeCode: 'notice',
      subject: 'تنبيه',
      body: 'صيانة',
      audienceKind: 'zone',
      audienceId: 3,
      sendAt: DateTime.utc(2026, 12, 15, 9, 0),
    );

    expect(count, 44);
    expect(rpc.calls[0].$2!['p_audience'], {'kind': 'zone', 'id': 3});
    expect(rpc.calls[1].$1, 'save_announcement');
    expect(rpc.calls[2].$1, 'schedule_announcement');
    expect(rpc.calls[2].$2!['p_id'], 77);
  });

  test('my_notifications sends cursor pagination params', () async {
    final rpc = _FakeRpcClient({
      'my_notifications': [
        {
          'id': 'n-9',
          'category': 'alerts',
          'kind': 'gate',
          'is_read': false,
          'created_at': '2026-12-10T10:00:00Z',
        },
      ],
    });

    final rows = await NotificationsRemoteDataSourceImpl(rpc)
        .getMyNotifications(category: 'alerts', before: 'n-10', limit: 20);

    expect(rows.single.id, 'n-9');
    expect(rpc.calls.single.$2, {
      'p_category': 'alerts',
      'p_before': 'n-10',
      'p_limit': 20,
    });
  });

  test('tech cleaning item, finish round, and parcel picked up', () async {
    final rpc = _FakeRpcClient({
      'set_cleaning_item': null,
      'finish_cleaning_round': null,
      'parcel_picked_up': null,
    });
    final tech = TechRemoteDataSourceImpl(rpc);

    await tech.setCleaningItem(
      workOrderId: 'wo-1',
      itemIndex: 2,
      state: 'done',
    );
    await tech.finishCleaningRound(id: 'wo-1', version: 3);
    await tech.parcelPickedUp('wo-2');

    expect(rpc.calls[0].$1, 'set_cleaning_item');
    expect(rpc.calls[0].$2, {
      'p_work_order_id': 'wo-1',
      'p_item_index': 2,
      'p_state': 'done',
    });
    expect(rpc.calls[1].$1, 'finish_cleaning_round');
    expect(rpc.calls[1].$2, {'p_id': 'wo-1', 'p_expected_version': 3});
    expect(rpc.calls[2].$1, 'parcel_picked_up');
    expect(rpc.calls[2].$2, {'p_parcel_id': 'wo-2'});
  });

  test('gate expected_couriers and record_courier_exit', () async {
    final rpc = _FakeRpcClient({
      'expected_couriers': [
        {
          'courier_id': 'c-1',
          'courier_name': 'أحمد',
          'shop_id': 9,
          'shop_name': 'سوبر ماركت',
          'deliveries': [
            {'unit_name': 'شقة 4أ'}
          ],
          'window_ends_at': '2026-12-10T18:00:00Z',
        },
      ],
      'auth_profile_id': 11,
      'record_courier_exit': {
        'gate_event_id': 'ge-1',
        'courier_id': 'c-1',
        'closed_permits': 2,
        'open_permits': 0,
        'duplicate': false,
      },
    });
    final gate = GateRemoteDataSourceImpl(rpc, _UnusedEdgeFunctionClient());

    final couriers = await gate.getExpectedCouriers(1);
    final exit = await gate.recordCourierExit(gateId: 3, courierId: 'c-1');

    expect(couriers.single.courierName, 'أحمد');
    expect(couriers.single.deliveriesCount, 1);
    expect(exit.closedPermits, 2);
    expect(exit.duplicate, isFalse);
    expect(rpc.calls.last.$2!['p_actor_profile_id'], 11);
    expect(rpc.calls.last.$2!['p_courier_id'], 'c-1');
  });

  test('security patrol_overview, my_patrol and report_incident', () async {
    final rpc = _FakeRpcClient({
      'patrol_overview': [
        {
          'run_id': 'r-1',
          'guard_profile_id': 7,
          'route_key': 'night',
          'done': 2,
          'remaining': 3,
        },
      ],
      'my_patrol': {
        'done': 2,
        'total': 5,
        'next_point': {'name': 'البوابة 2', 'what_to_check': 'القفل'},
      },
      'report_incident': {'incident_id': 55, 'similar_open_incident_id': 50},
    });
    final sec = SecurityRemoteDataSourceImpl(rpc);

    final overview = await sec.getPatrolOverview(1);
    final detail = await sec.getPatrolDetail('r-1');
    final reported = await sec.reportIncident(
      compoundId: 1,
      typeCode: 'parking',
      place: 'جراج ب',
      description: 'ركن مخالف',
    );

    expect(overview.single.runId, 'r-1');
    expect(overview.single.remaining, 3);
    expect(detail.total, 5);
    expect(detail.nextPointName, 'البوابة 2');
    expect(reported.incidentId, 55);
    expect(reported.similarOpenIncidentId, 50);
  });

  test('desk hand_over_found_item, deliver_parcel, and household', () async {
    final rpc = _FakeRpcClient({
      'hand_over_found_item': null,
      'deliver_parcel': null,
      'household': [
        {'profile_id': 20, 'name': 'ندى', 'role': 'owner', 'status': 'active'},
      ],
    });
    final desk = DeskRemoteDataSourceImpl(rpc, _FakeStorageFiles()); //

    await desk.putFoundItemHandedOver( //
      foundItemId: 'fi-1', //
      lostReportId: 'lr-1', //
    ); //
    await desk.deliverParcel(
      parcelId: 'p-1',
      toProfileId: 20,
    );
    final members = await desk.getUnitHousehold(4);

    expect(rpc.calls[0].$1, 'hand_over_found_item');
    expect(rpc.calls[0].$2, {'p_found_item_id': 'fi-1', 'p_lost_report_id': 'lr-1'}); //
    expect(rpc.calls[1].$1, 'deliver_parcel');
    expect(members.single.profileId, 20);
    expect(members.single.name, 'ندى');
  });

  test('residents search, cards, permissions, restrictions, rules and leases',
      () async {
    final rpc = _FakeRpcClient({
      'search_residents': [
        {
          'profile_id': 1,
          'name': 'عمر',
          'unit_name': 'فيلا 1',
          'role': 'owner'
        },
      ],
      'household': [
        {
          'membership_id': 'm-1',
          'profile_id': 1,
          'name': 'عمر',
          'role': 'owner',
          'is_primary': true
        },
      ],
      'cards_list': [
        {
          'credential_id': 'card-1',
          'holder_profile_id': 1,
          'holder_name': 'عمر',
          'kind': 'gate_card',
          'serial': '1001',
          'status': 'active'
        },
      ],
      'block_credential': null,
      'issue_credential': null,
      'set_member_permissions': null,
      'restrict_services': null,
      'lift_restriction': null,
      'suspend_unit': null,
      'lift_unit_suspension': null,
      'decide_household_member': null,
      'end_lease': null,
      'visitor_rules_impact': {'affected_passes': 6},
      'save_visitor_rules': null,
    });
    final res = ResidentsRemoteDataSourceImpl(rpc);

    expect(
      (await res.searchResidents(compoundId: 1, query: 'عمر')).single.nameAr,
      'عمر',
    );
    expect((await res.getUnitHousehold(10)).single.profileId, 1);
    expect(
      (await res.getCards(compoundId: 1, filter: 'active')).single.serial,
      '1001',
    );
    await res.blockCredential(
      credentialId: 'card-1',
      reason: 'lost',
      replacement: true,
    );
    await res.issueCredential(
      membershipId: 'm-1',
      kind: 'gate_card',
      serial: '1002',
    );
    await res.setMemberPermissions(
      membershipId: 'm-1',
      visitorPasses: true,
      familyMembers: true,
      facilityBooking: false,
      registerCars: true,
    );
    await res.restrictServices(
      unitId: 10,
      services: const ['facility_booking'],
      reason: 'overdue',
    );
    await res.liftRestriction('r-1');
    await res.suspendUnit(
      unitId: 10,
      kind: 'temporary',
      startsOn: '2026-12-10',
      endsOn: '2026-12-30',
    );
    await res.liftUnitSuspension('s-1');
    await res.decideHouseholdMember(
      invitationId: 'hm-1',
      approve: true,
    );
    await res.endLease(
      membershipId: 'm-2',
      endsOn: '2026-12-31',
      ownerMovesIn: true,
    );
    final impact = await res.previewVisitorRulesImpact(
      compoundId: 1,
      change: const {'kind': 'visitor', 'max_per_week': 5},
    );
    await res.saveVisitorRules(
      compoundId: 1,
      change: const {'kind': 'visitor', 'max_per_week': 5},
      expectedImpact: impact.affectedPasses,
    );

    expect(impact.affectedPasses, 6);
    expect(rpc.calls.last.$1, 'save_visitor_rules');
    expect(rpc.calls.last.$2!['p_expected_impact'], 6);
  });

  test('planner task_detail + task_technician and contractor RPCs', () async {
    final rpc = _FakeRpcClient({
      'task_detail': {
        'id': 'wo-9',
        'status': 'not_solved',
        'version': 3,
        'trade': 'electricity',
        'place': 'المدخل',
        'visit_window': '10:00-12:00',
      },
      'task_technician': {
        'profile_id': 8,
        'name_ar': 'حسن',
        'phone': '01000000000',
        'trade': 'electricity',
      },
      'plan_contractor': null,
      'plan_contractor_done': null,
    });
    final planner = PlannerRemoteDataSourceImpl(rpc);

    final detail = await planner.getTaskDetail('wo-9');
    await planner.assignContractor(
      orderId: 'wo-9',
      expectedOn: DateTime(2026, 12, 14),
      note: 'شركة خارجية',
      version: 3,
    );
    await planner.completeContractor(
      orderId: 'wo-9',
      note: 'تم الإصلاح',
      version: 4,
    );

    expect(detail.technicianName, 'حسن');
    expect(detail.visitWindow, '10:00-12:00');
    expect(rpc.calls[2].$1, 'plan_contractor');
    expect(rpc.calls[2].$2!['p_expected_on'], '2026-12-14');
    expect(rpc.calls[3].$1, 'plan_contractor_done');
  });

  test('finance disputes, overdue, reports, invoice run, registration, refunds',
      () async {
    final rpc = _FakeRpcClient({
      'accept_refund_exception': null,
      'reject_refund_exception': null,
      'disputes_list': [
        {
          'dispute_id': 'd-1',
          'bill_id': 'b-1',
          'bill_number': 'INV-1',
          'unit_name': 'شقة 6ب',
          'submitter_name': 'رامي',
          'reason': 'غرامة',
          'status': 'new',
          'balance_piastres': 20000,
        },
      ],
      'dispute_detail': {
        'dispute_id': 'd-1',
        'status': 'new',
        'reason': 'غرامة',
        'submitter_name': 'رامي',
        'bill': {
          'bill_id': 'b-1',
          'number': 'INV-1',
          'title_a': 'صيانة',
          'balance_piastres': 20000,
        },
      },
      'open_dispute': null,
      'decide_dispute': null,
      'overdue_units': [
        {
          'unit_id': 5,
          'unit_name': 'فيلا 9',
          'owner_name': 'كمال',
          'days_overdue': 45,
          'overdue_piastres': 960000,
          'unit_count': 3,
          'total_piastres': 1800000,
        },
      ],
      'finance_reports': {
        'range': '6m',
        'months': [
          {'month': '2026-10', 'collected_piastres': 124000000},
        ],
        'overdue_piastres': 18640000,
        'refunded_piastres': 1230000,
      },
      'preview_invoice_run': {'count': 312, 'total_piastres': 149760000},
      'issue_invoice_run': null,
      'registration_review_data': {
        'id': 'reg-9',
        'name_ar': 'يوسف',
        'unit_name': 'فيلا 31',
        'open_dues_piastres': 0,
        'version': 2,
      },
      'confirm_registration_finance': null,
      'hold_registration_finance': null,
    });
    final fin = FinanceRemoteDataSourceImpl(rpc);

    await fin.acceptRefundException('rf-1');
    await fin.rejectRefundException(refundId: 'rf-2', reason: 'متأخر');
    final disputes = await fin.getDisputes(compoundId: 1, status: 'new');
    final dispute = await fin.getDisputeDetail('d-1');
    await fin.openDispute('d-1');
    await fin.decideDispute(
      disputeId: 'd-1',
      decision: 'reduce',
      newAmountPiastres: 10000,
      note: 'تخفيض',
    );
    final overdue = await fin.getOverdueUnits(compoundId: 1, age: '30to90');
    final report = await fin.getReports(compoundId: 1, range: '6m');
    final preview = await fin.previewInvoiceRun(
      compoundId: 1,
      billType: 'maintenance',
      period: 'monthly',
      periodStart: '2026-12-01',
      dueOn: '2027-01-01',
    );
    await fin.issueInvoiceRun(
      compoundId: 1,
      billType: 'maintenance',
      period: 'monthly',
      periodStart: '2026-12-01',
      dueOn: '2027-01-01',
      expectedCount: preview.count,
      expectedTotalPiastres: preview.totalPiastres,
    );
    final reg = await fin.getRegistrationReview('reg-9');
    await fin.confirmRegistrationFinance(
      registrationId: 'reg-9',
      note: 'تمام',
      expectedVersion: 2,
    );
    await fin.holdRegistrationFinance(
      registrationId: 'reg-9',
      note: 'متأخرات',
      expectedVersion: 2,
    );

    expect(disputes.single.disputeId, 'd-1');
    expect(dispute.billTitleAr, 'صيانة');
    expect(overdue.single.unitCount, 3);
    expect(report.months.single.month, '2026-10');
    expect(preview.count, 312);
    expect(reg.name, 'يوسف');
  });

  test(
      'admin overview, roles, settings, shifts, cover, attendance, audit, profile',
      () async {
    final rpc = _FakeRpcClient({
      'admin_overview': {
        'today': '2026-12-10',
        'entries_today': 128,
        'open_tasks': 4,
        'open_incidents': 2,
        'guards_on_duty': 6,
        'collection_percent': 77,
        'needs_decision': [
          {'id': 'sch-1', 'kind': 'uncovered_shift', 'title': 'بوابة الخدمة'},
        ],
      },
      'admin_roles': {
        'roles': [
          {
            'key': 'gate',
            'title_a': 'ضابط بوابة',
            'title_e': 'Gate Officer',
            'staff_count': 6,
            'permission_codes': ['gate.scan'],
          },
        ],
        'permissions': [
          {'code': 'gate.scan', 'title_a': 'مسح التصاريح', 'title_e': 'Scan'},
        ],
      },
      'admin_settings': {
        'settings': {
          'booking_horizon_days': 14,
          'bookings_per_unit_week': 3,
          'cancellation_free_window_hours': 24,
          'allow_refund_exception_after_window': true,
        },
        'fee_rates': [
          {
            'id': 'fr-1',
            'bill_type': 'maintenance',
            'period': 'monthly',
            'amount_piastres': 150000,
          },
        ],
      },
      'admin_shift_board': {
        'date': '2026-12-10',
        'periods': ['morning', 'evening', 'night'],
        'posts': [
          {
            'id': 1,
            'name_a': 'البوابة الرئيسية',
            'name_e': 'Main Gate',
            'shifts': [
              {
                'schedule_id': 'sch-1',
                'period': 'morning',
                'staff_member_id': 'sm-1',
                'profile_id': 2,
                'name_a': 'محمود',
              },
            ],
          },
        ],
      },
      'unguarded_shifts': [
        {'post_id': 1, 'period': 'night', 'schedule_id': 'sch-2'},
      ],
      'schedule_shift': null,
      'cover_candidates': [
        {'staff_member_id': 'sm-2', 'profile_id': 3, 'is_standby': true},
      ],
      'staff_list': [
        {
          'staff_member_id': 'sm-2',
          'profile_id': 3,
          'name': 'وليد',
          'roles': ['gate'],
        },
      ],
      'assign_cover': null,
      'attendance': [
        {
          'staff_member_id': 'sm-2',
          'profile_id': 3,
          'expected_at': '2026-12-10T06:00:00Z',
          'started_at': '2026-12-10T05:55:00Z',
          'state': 'on_time',
        },
      ],
      'audit_log': [
        {
          'id': 'aud-1',
          'section': 'gates',
          'action': 'allow',
          'actor_name': 'محمود',
          'created_at': '2026-12-10T08:00:00Z',
        },
      ],
      'staff_profile': {
        'staff_member_id': 'sm-1',
        'profile_id': 2,
        'status': 'active',
        'name': 'محمود',
        'roles': ['gate'],
        'post': {'name_a': 'البوابة الرئيسية', 'name_e': 'Main Gate'},
        'shifts_this_week': [
          {'work_date': '2026-12-10', 'period': 'morning', 'role_key': 'gate'},
        ],
      },
      'update_staff_member': null,
      'auth_profile_id': 1,
      'set_staff_status': null,
    });
    final admin = AdminRemoteDataSourceImpl(rpc);

    final overview = await admin.getOverview(1);
    final roles = await admin.getRoles(1);
    final settings = await admin.getSettings(1);
    final board = await admin.getShiftBoard(compoundId: 1, date: '2026-12-10');
    await admin.scheduleShift(
      staffMemberId: 'sm-2',
      roleKey: 'gate',
      postId: 1,
      workDate: '2026-12-10',
      period: 'night',
      isStandby: false,
    );
    final candidates =
        await admin.getCoverCandidates(compoundId: 1, scheduleId: 'sch-2');
    await admin.assignCover(scheduleId: 'sch-2', staffMemberId: 'sm-2');
    final attendance =
        await admin.getAttendance(compoundId: 1, date: '2026-12-10');
    final audit = await admin.getAuditLog(
      compoundId: 1,
      section: 'gates',
      limit: 30,
    );
    final profile = await admin.getStaffProfile('sm-1');
    await admin.updateStaffMember(
      staffMemberId: 'sm-1',
      roleKeys: const ['gate', 'security'],
    );
    await admin.setStaffStatus(staffMemberId: 'sm-1', status: 'suspended');

    expect(overview.entriesToday, 128);
    expect(roles.roles.single.key, 'gate');
    expect(settings.bookingHorizonDays, 14);
    expect(board.unguarded.single.scheduleId, 'sch-2');
    expect(candidates.single.name, 'وليد');
    expect(attendance.single.name, 'وليد');
    expect(audit.single.id, 'aud-1');
    expect(profile.postArabic, 'البوابة الرئيسية');
    expect(rpc.calls.last.$1, 'set_staff_status');
    expect(rpc.calls.last.$2!['p_actor_profile_id'], 1);
  });
}
