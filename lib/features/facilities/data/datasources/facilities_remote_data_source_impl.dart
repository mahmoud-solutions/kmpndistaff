import '../../../../core/network/rpc_client.dart';
import '../../../../core/utils/json_search.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/facility_backend_entities.dart';
import 'facilities_remote_data_source.dart';

/// Section W4-04 of the API guide (facilities staff).
class FacilitiesRemoteDataSourceImpl implements FacilitiesRemoteDataSource {
  FacilitiesRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  static FacilityBookingEntity _bookingOf(DataMap json) =>
      FacilityBookingEntity(
        bookingId: json.readStringOrDefault('booking_id'),
        facilityId: json.readIntOrNull('facility_id'),
        facilityTitleArabic: json.readStringOrNull('facility_title_a'),
        facilityTitleEnglish: json.readStringOrNull('facility_title_e'),
        unitName: json.readStringOrNull('unit_name'),
        bookerName: json.readStringOrNull('booker_name'),
        startsAt: json.readLocalDateTimeOrNull('starts_at'),
        endsAt: json.readLocalDateTimeOrNull('ends_at'),
        guestCount: json.readIntOrNull('guest_count') ?? 0,
        status: json.readStringOrNull('status'),
        feePiastres: json.readIntOrNull('fee_piastres') ?? 0,
      );

  static String _iso(DateTime moment) => moment.toUtc().toIso8601String();

  @override
  Future<List<FacilityStatusEntity>> getFacilities(int compoundId) async {
    final params = {'p_compound_id': compoundId};
    final todayFuture =
        _rpc.callRpcFunctionReturningList('facilities_today', params);
    final statusFuture =
        _rpc.callRpcFunctionReturningList('facilities_status', params);
    final today = await todayFuture;
    final status = await statusFuture;
    final statusById = {
      for (final row in status) row.readIntOrNull('facility_id'): row,
    };
    final ids = <int>{
      for (final row in [...today, ...status])
        if (row.readIntOrNull('facility_id') case final id?) id,
    };
    return [
      for (final id in ids)
        () {
          final day = today.firstWhere(
            (row) => row.readIntOrNull('facility_id') == id,
            orElse: () => const <String, dynamic>{},
          );
          final now = statusById[id] ?? const <String, dynamic>{};
          return FacilityStatusEntity(
            facilityId: id,
            titleArabic: day.readStringOrNull('title_a') ??
                now.readStringOrDefault('title_a'),
            titleEnglish: day.readStringOrNull('title_e') ??
                now.readStringOrDefault('title_e'),
            bookingsToday: day.readIntOrNull('bookings_today') ?? 0,
            checkedInToday: day.readIntOrNull('checked_in_today') ?? 0,
            peopleInside: now.readIntOrNull('current_count') ??
                day.readIntOrNull('people_inside') ??
                0,
            maxOccupancy: now.readIntOrNull('max_occupancy') ??
                day.readIntOrNull('max_occupancy') ??
                0,
            isClosed: now.readBoolOrDefault('is_closed'),
            closedReason: now.readStringOrNull('closed_reason'),
            closedUntil: now.readLocalDateTimeOrNull('closed_until'),
            label: now.readStringOrNull('label'),
            nextBookingId: day.readStringOrNull('next_booking_id'),
            nextStartsAt: day.readLocalDateTimeOrNull('next_starts_at'),
            nextUnitName: day.readStringOrNull('next_unit_name'),
          );
        }(),
    ];
  }

  @override
  Future<List<FacilityBookingEntity>> getBookings({
    required int compoundId,
    required FacilityBookingsFilter filter,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('bookings_list', {
      'p_compound_id': compoundId,
      'p_filter': filter.code,
    });
    return rows.map(_bookingOf).toList(growable: false);
  }

  @override
  Future<List<FacilityBookingEntity>> searchBookings({
    required int compoundId,
    required String query,
  }) async {
    final rows = await _rpc.callRpcFunctionReturningList('search_bookings', {
      'p_compound_id': compoundId,
      'p_query': query.trim(),
    });
    return rows.map(_bookingOf).toList(growable: false);
  }

  @override
  Future<FacilityCheckInEntity> checkIn(String bookingId) async {
    final json = await _rpc.callRpcFunctionReturningObject(
      'check_in_booking',
      {'p_booking_id': bookingId},
    );
    final result = json?.findFirstString(const ['result', 'status']);
    final slot = json?.readMapOrNull('correct_slot');
    return FacilityCheckInEntity(
      isCheckedIn: result == null || result == 'checked_in',
      correctStartsAt: slot?.readLocalDateTimeOrNull('starts_at'),
      correctEndsAt: slot?.readLocalDateTimeOrNull('ends_at'),
    );
  }

  Future<int> _count(String function, int facilityId) async {
    final row = await _rpc.callRpcFunctionReturningObject(
      function,
      {'p_facility_id': facilityId},
    );
    return row?.readIntOrNull('current_count') ?? 0;
  }

  @override
  Future<int> countIn(int facilityId) => _count('occupancy_in', facilityId);

  @override
  Future<int> countOut(int facilityId) => _count('occupancy_out', facilityId);

  @override
  Future<List<FacilityBookingEntity>> previewClosure({
    required int facilityId,
    required DateTime from,
    required DateTime until,
  }) async {
    final rows =
        await _rpc.callRpcFunctionReturningList('close_facility_preview', {
      'p_facility_id': facilityId,
      'p_from': _iso(from),
      'p_until': _iso(until),
    });
    return rows.map(_bookingOf).toList(growable: false);
  }

  @override
  Future<void> closeFacility({
    required int facilityId,
    required String reasonCode,
    required DateTime from,
    required DateTime until,
  }) =>
      _rpc.callRpcFunction('close_facility', {
        'p_facility_id': facilityId,
        'p_reason_code': reasonCode,
        'p_from': _iso(from),
        'p_until': _iso(until),
      });
}
