import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:go_router/go_router.dart';

import 'package:kmpndi_staff/core/config/app_env.dart';
import 'package:kmpndi_staff/core/di/service_locator.dart';
import 'package:kmpndi_staff/core/errors/failure_message.dart';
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
import 'package:kmpndi_staff/core/widgets/app_flashlight_button.dart';
import 'package:kmpndi_staff/core/widgets/app_home_header.dart';
import 'package:kmpndi_staff/core/widgets/app_index_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_info_line_data.dart';
import 'package:kmpndi_staff/core/widgets/app_info_list.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile.dart';
import 'package:kmpndi_staff/core/widgets/app_lime_tile_pair.dart';
import 'package:kmpndi_staff/core/widgets/app_list_row_card.dart';
import 'package:kmpndi_staff/core/widgets/app_load_view.dart';
import 'package:kmpndi_staff/core/widgets/app_messages.dart';
import 'package:kmpndi_staff/core/widgets/app_page_header.dart';
import 'package:kmpndi_staff/core/widgets/app_pinned_actions.dart';
import 'package:kmpndi_staff/core/widgets/app_primary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_progress_ring.dart';
import 'package:kmpndi_staff/core/widgets/app_result_hero.dart';
import 'package:kmpndi_staff/core/widgets/app_row_time_trailing.dart';
import 'package:kmpndi_staff/core/widgets/app_scaffold.dart';
import 'package:kmpndi_staff/core/widgets/app_scan_viewfinder.dart';
import 'package:kmpndi_staff/core/widgets/app_secondary_button.dart';
import 'package:kmpndi_staff/core/widgets/app_section_header.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_chip_wrap.dart';
import 'package:kmpndi_staff/core/widgets/app_selectable_filter_chip_row.dart';
import 'package:kmpndi_staff/core/widgets/app_spaced_column.dart';
import 'package:kmpndi_staff/core/widgets/app_status_body.dart';
import 'package:kmpndi_staff/core/widgets/app_status_chip.dart';
import 'package:kmpndi_staff/core/widgets/app_summary_card.dart';
import 'package:kmpndi_staff/core/widgets/app_surface_scope.dart';
import 'package:kmpndi_staff/core/widgets/app_text_field.dart';
import 'package:kmpndi_staff/core/widgets/app_top_sheet.dart';
import 'package:kmpndi_staff/features/auth/presentation/navigation/staff_entry_navigation.dart';
import 'package:kmpndi_staff/features/auth/presentation/staff_compound.dart';
import 'package:kmpndi_staff/features/shift/presentation/helpers/shift_time_formatting.dart';

/// Everything the Facilities feature needs, created on first use.
void registerFacilitiesFeature() {
  serviceLocator
    ..registerLazySingleton<FacilitiesRemoteDataSource>(
      () => FacilitiesRemoteDataSourceImpl(serviceLocator<RpcClient>()),
    )
    ..registerLazySingleton<FacilitiesRepository>(
      () => FacilitiesRepositoryImpl(
          serviceLocator<FacilitiesRemoteDataSource>()),
    )
    ..registerLazySingleton(
        () => GetFacilitiesStatus(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => GetFacilityBookings(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => SearchFacilityBookings(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => CheckInFacilityBooking(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => CountFacilityIn(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => CountFacilityOut(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => PreviewFacilityClosure(serviceLocator<FacilitiesRepository>()))
    ..registerLazySingleton(
        () => CloseFacility(serviceLocator<FacilitiesRepository>()));
}

class FacilitiesAffectedBookingEntity {
  const FacilitiesAffectedBookingEntity({
    required this.letter,
    required this.name,
    required this.unit,
    required this.time,
  });

  final String letter;
  final String name;
  final String unit;
  final String time;
}

class FacilitiesBookingEntity {
  const FacilitiesBookingEntity({
    required this.id,
    required this.icon,
    required this.facility,
    required this.residentName,
    required this.unit,
    required this.time,
  });

  final String id;
  final IconData icon;
  final String facility;
  final String residentName;
  final String unit;
  final String time;
}

class FacilitiesFacilityEntity {
  const FacilitiesFacilityEntity({
    required this.id,
    required this.icon,
    required this.name,
    required this.line,
    required this.isOpen,
  });

  final String id;
  final IconData icon;
  final String name;
  final String line;
  final bool isOpen;
}

enum FacilitiesScanStatus {
  valid,
  wrongTime;

  static FacilitiesScanStatus fromName(String? name) =>
      values.firstWhere((status) => status.name == name,
          orElse: () => FacilitiesScanStatus.valid);
}

/// A row of `facilities_today` merged with `facilities_status`.
class FacilityStatusEntity extends Equatable {
  const FacilityStatusEntity({
    required this.facilityId,
    required this.titleArabic,
    required this.titleEnglish,
    this.bookingsToday = 0,
    this.checkedInToday = 0,
    this.peopleInside = 0,
    this.maxOccupancy = 0,
    this.isClosed = false,
    this.closedReason,
    this.closedUntil,
    this.label,
    this.nextBookingId,
    this.nextStartsAt,
    this.nextUnitName,
  });

  final int facilityId;
  final String titleArabic;
  final String titleEnglish;
  final int bookingsToday;
  final int checkedInToday;
  final int peopleInside;
  final int maxOccupancy;
  final bool isClosed;
  final String? closedReason;
  final DateTime? closedUntil;

  /// Ready text such as «12 من 40» or «صيانة حتى 20:00».
  final String? label;
  final String? nextBookingId;
  final DateTime? nextStartsAt;
  final String? nextUnitName;

  String titleFor(String languageCode) =>
      languageCode == 'en' && titleEnglish.isNotEmpty
          ? titleEnglish
          : titleArabic;

  @override
  List<Object?> get props =>
      [facilityId, peopleInside, isClosed, bookingsToday, nextBookingId];
}

/// The filters of `bookings_list`.
enum FacilityBookingsFilter {
  today('today'),
  tomorrow('tomorrow'),
  cancelled('cancelled');

  const FacilityBookingsFilter(this.code);

  final String code;
}

/// A row of `bookings_list`, `search_bookings` or `close_facility_preview`.
class FacilityBookingEntity extends Equatable {
  const FacilityBookingEntity({
    required this.bookingId,
    this.facilityId,
    this.facilityTitleArabic,
    this.facilityTitleEnglish,
    this.unitName,
    this.bookerName,
    this.startsAt,
    this.endsAt,
    this.guestCount = 0,
    this.status,
    this.feePiastres = 0,
  });

  final String bookingId;
  final int? facilityId;
  final String? facilityTitleArabic;
  final String? facilityTitleEnglish;
  final String? unitName;
  final String? bookerName;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int guestCount;
  final String? status;

  /// 100 piastres = 1 EGP.
  final int feePiastres;

  String facilityTitleFor(String languageCode) =>
      (languageCode == 'en' ? facilityTitleEnglish : facilityTitleArabic) ??
      facilityTitleArabic ??
      facilityTitleEnglish ??
      '';

  @override
  List<Object?> get props => [bookingId, status, startsAt];
}

/// Answer of `check_in_booking`.
class FacilityCheckInEntity extends Equatable {
  const FacilityCheckInEntity({
    required this.isCheckedIn,
    this.correctStartsAt,
    this.correctEndsAt,
  });

  final bool isCheckedIn;

  /// The booked slot, when it is the wrong time.
  final DateTime? correctStartsAt;
  final DateTime? correctEndsAt;

  @override
  List<Object?> get props => [isCheckedIn, correctStartsAt, correctEndsAt];
}

abstract interface class FacilitiesRepository {
  /// facilities_today merged with facilities_status.
  ResultFuture<List<FacilityStatusEntity>> getFacilities(int compoundId);

  /// bookings_list: today, tomorrow or cancelled.
  ResultFuture<List<FacilityBookingEntity>> getBookings(
      {required int compoundId, required FacilityBookingsFilter filter});

  /// search_bookings by resident or unit.
  ResultFuture<List<FacilityBookingEntity>> searchBookings(
      {required int compoundId, required String query});

  /// check_in_booking at the door.
  ResultFuture<FacilityCheckInEntity> checkIn(String bookingId);

  /// occupancy_in: returns the new count.
  ResultFuture<int> countIn(int facilityId);

  /// occupancy_out: returns the new count.
  ResultFuture<int> countOut(int facilityId);

  /// close_facility_preview: the bookings that would be cancelled.
  ResultFuture<List<FacilityBookingEntity>> previewClosure(
      {required int facilityId,
      required DateTime from,
      required DateTime until});

  /// close_facility (irreversible: cancels and refunds the bookings).
  ResultVoid closeFacility(
      {required int facilityId,
      required String reasonCode,
      required DateTime from,
      required DateTime until});
}

/// check_in_booking at the door.
class CheckInFacilityBooking extends UseCase<FacilityCheckInEntity, String> {
  const CheckInFacilityBooking(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<FacilityCheckInEntity> call(String params) =>
      _repository.checkIn(params);
}

class CloseFacilityParams extends Equatable {
  const CloseFacilityParams({
    required this.facilityId,
    required this.reasonCode,
    required this.from,
    required this.until,
  });

  final int facilityId;
  final String reasonCode;
  final DateTime from;
  final DateTime until;

  @override
  List<Object?> get props => [facilityId, reasonCode, from, until];
}

/// close_facility (irreversible: cancels and refunds the bookings).
class CloseFacility extends UseCase<void, CloseFacilityParams> {
  const CloseFacility(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultVoid call(CloseFacilityParams params) => _repository.closeFacility(
      facilityId: params.facilityId,
      reasonCode: params.reasonCode,
      from: params.from,
      until: params.until);
}

/// occupancy_in: returns the new count.
class CountFacilityIn extends UseCase<int, int> {
  const CountFacilityIn(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<int> call(int params) => _repository.countIn(params);
}

/// occupancy_out: returns the new count.
class CountFacilityOut extends UseCase<int, int> {
  const CountFacilityOut(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<int> call(int params) => _repository.countOut(params);
}

/// facilities_today merged with facilities_status.
class GetFacilitiesStatus extends UseCase<List<FacilityStatusEntity>, int> {
  const GetFacilitiesStatus(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<List<FacilityStatusEntity>> call(int params) =>
      _repository.getFacilities(params);
}

class GetFacilityBookingsParams extends Equatable {
  const GetFacilityBookingsParams({
    required this.compoundId,
    required this.filter,
  });

  final int compoundId;
  final FacilityBookingsFilter filter;

  @override
  List<Object?> get props => [compoundId, filter];
}

/// bookings_list: today, tomorrow or cancelled.
class GetFacilityBookings
    extends UseCase<List<FacilityBookingEntity>, GetFacilityBookingsParams> {
  const GetFacilityBookings(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<List<FacilityBookingEntity>> call(
          GetFacilityBookingsParams params) =>
      _repository.getBookings(
          compoundId: params.compoundId, filter: params.filter);
}

class PreviewFacilityClosureParams extends Equatable {
  const PreviewFacilityClosureParams({
    required this.facilityId,
    required this.from,
    required this.until,
  });

  final int facilityId;
  final DateTime from;
  final DateTime until;

  @override
  List<Object?> get props => [facilityId, from, until];
}

/// close_facility_preview: the bookings that would be cancelled.
class PreviewFacilityClosure
    extends UseCase<List<FacilityBookingEntity>, PreviewFacilityClosureParams> {
  const PreviewFacilityClosure(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<List<FacilityBookingEntity>> call(
          PreviewFacilityClosureParams params) =>
      _repository.previewClosure(
          facilityId: params.facilityId,
          from: params.from,
          until: params.until);
}

class SearchFacilityBookingsParams extends Equatable {
  const SearchFacilityBookingsParams({
    required this.compoundId,
    required this.query,
  });

  final int compoundId;
  final String query;

  @override
  List<Object?> get props => [compoundId, query];
}

/// search_bookings by resident or unit.
class SearchFacilityBookings
    extends UseCase<List<FacilityBookingEntity>, SearchFacilityBookingsParams> {
  const SearchFacilityBookings(this._repository);

  final FacilitiesRepository _repository;

  @override
  ResultFuture<List<FacilityBookingEntity>> call(
          SearchFacilityBookingsParams params) =>
      _repository.searchBookings(
          compoundId: params.compoundId, query: params.query);
}

/// Calls of the Facilities feature to the backend. Errors are thrown and
/// turned into a Failure by the repository.
abstract interface class FacilitiesRemoteDataSource {
  Future<List<FacilityStatusEntity>> getFacilities(int compoundId);

  Future<List<FacilityBookingEntity>> getBookings(
      {required int compoundId, required FacilityBookingsFilter filter});

  Future<List<FacilityBookingEntity>> searchBookings(
      {required int compoundId, required String query});

  Future<FacilityCheckInEntity> checkIn(String bookingId);

  Future<int> countIn(int facilityId);

  Future<int> countOut(int facilityId);

  Future<List<FacilityBookingEntity>> previewClosure(
      {required int facilityId,
      required DateTime from,
      required DateTime until});

  Future<void> closeFacility(
      {required int facilityId,
      required String reasonCode,
      required DateTime from,
      required DateTime until});
}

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

class FacilitiesRepositoryImpl implements FacilitiesRepository {
  FacilitiesRepositoryImpl(this._remote);

  final FacilitiesRemoteDataSource _remote;

  @override
  ResultFuture<List<FacilityStatusEntity>> getFacilities(int compoundId) =>
      runAndCatchFailure(() => _remote.getFacilities(compoundId));

  @override
  ResultFuture<List<FacilityBookingEntity>> getBookings(
          {required int compoundId, required FacilityBookingsFilter filter}) =>
      runAndCatchFailure(
          () => _remote.getBookings(compoundId: compoundId, filter: filter));

  @override
  ResultFuture<List<FacilityBookingEntity>> searchBookings(
          {required int compoundId, required String query}) =>
      runAndCatchFailure(
          () => _remote.searchBookings(compoundId: compoundId, query: query));

  @override
  ResultFuture<FacilityCheckInEntity> checkIn(String bookingId) =>
      runAndCatchFailure(() => _remote.checkIn(bookingId));

  @override
  ResultFuture<int> countIn(int facilityId) =>
      runAndCatchFailure(() => _remote.countIn(facilityId));

  @override
  ResultFuture<int> countOut(int facilityId) =>
      runAndCatchFailure(() => _remote.countOut(facilityId));

  @override
  ResultFuture<List<FacilityBookingEntity>> previewClosure(
          {required int facilityId,
          required DateTime from,
          required DateTime until}) =>
      runAndCatchFailure(() => _remote.previewClosure(
          facilityId: facilityId, from: from, until: until));

  @override
  ResultVoid closeFacility(
          {required int facilityId,
          required String reasonCode,
          required DateTime from,
          required DateTime until}) =>
      runAndCatchFailure(() => _remote.closeFacility(
          facilityId: facilityId,
          reasonCode: reasonCode,
          from: from,
          until: until));
}

/// Shared reads and texts of the facilities screens with a backend.
abstract final class FacilitiesBackend {
  static ResultFuture<List<FacilityStatusEntity>> loadFacilities() =>
      StaffCompound.run(
          (compoundId) => serviceLocator<GetFacilitiesStatus>()(compoundId));

  /// The facility with that id, or null.
  static ResultFuture<FacilityStatusEntity?> loadFacility(int? id) async {
    final result = await loadFacilities();
    return result.map((facilities) {
      for (final facility in facilities) {
        if (facility.facilityId == id) return facility;
      }
      return null;
    });
  }

  /// An icon guessed from the facility's English title.
  static IconData iconOf(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('pool') || lower.contains('swim')) return AppIcons.waves;
    if (lower.contains('gym') || lower.contains('fitness')) {
      return AppIcons.dumbbell;
    }
    if (lower.contains('padel') ||
        lower.contains('tennis') ||
        lower.contains('court') ||
        lower.contains('football')) {
      return AppIcons.trophy;
    }
    return AppIcons.building;
  }

  static String peopleLine(FacilityStatusEntity facility) {
    if (facility.isClosed) {
      final until = facility.closedUntil;
      return until == null
          ? facility.label ?? ''
          : LocaleKeys.facilitiesBackendClosedUntil
              .tr(namedArgs: {'time': formatClock(clockOf(until))});
    }
    return facility.label ??
        LocaleKeys.facilitiesBackendPeopleOf.tr(namedArgs: {
          'count': ltrIsolate('${facility.peopleInside}'),
          'max': ltrIsolate('${facility.maxOccupancy}'),
        });
  }

  static FacilitiesFacilityEntity row(
    FacilityStatusEntity facility,
    String languageCode,
  ) =>
      FacilitiesFacilityEntity(
        id: '${facility.facilityId}',
        icon: iconOf(facility.titleEnglish),
        name: facility.titleFor(languageCode),
        line: peopleLine(facility),
        isOpen: !facility.isClosed,
      );

  static FacilitiesBookingEntity bookingRow(
    FacilityBookingEntity booking,
    String languageCode,
  ) =>
      FacilitiesBookingEntity(
        id: booking.bookingId,
        icon: iconOf(booking.facilityTitleEnglish ?? ''),
        facility: booking.facilityTitleFor(languageCode),
        residentName: booking.bookerName ?? '',
        unit: booking.unitName ?? '',
        time: booking.startsAt == null
            ? ''
            : formatClock(clockOf(booking.startsAt!)),
      );
}

abstract final class FacilitiesRoutes {
  static const String today = '/facilities/today';
  static const String bookings = '/facilities/bookings';
  static const String list = '/facilities/facilities';
  static const String scannerSegment = 'scanner';
  static const String scanner = '$today/$scannerSegment';
  static const String counterSegment = 'counter';
  static const String todayCounter = '$today/$counterSegment';
  static const String closeSegment = 'close';
  static const String statusParam = 'status';
  static const String resultSegment = 'result/:$statusParam';
  static const String idParam = 'id';
  static const String facilitySegment = 'facility/:$idParam';

  static String result(FacilitiesScanStatus status,
          {String basePath = today}) =>
      '$basePath/result/${status.name}';

  static String facility(String id) => '$list/facility/$id';

  static String facilityCounter(String id) => '${facility(id)}/$counterSegment';

  static String facilityScanner(String id) => '${facility(id)}/$scannerSegment';

  static String close(String id) => '${facility(id)}/$closeSegment';

  static Widget? tabScreen(String segment, GoRouterState state) {
    switch (segment) {
      case 'today':
        return AppEnv.hasBackend
            ? const StaffFacilitiesTodayScreen()
            : const FacilitiesTodayScreen();
      case 'bookings':
        return AppEnv.hasBackend
            ? const StaffFacilitiesBookingsScreen()
            : const FacilitiesBookingsScreen();
      case 'facilities':
        return AppEnv.hasBackend
            ? const StaffFacilitiesListScreen()
            : const FacilitiesListScreen();
      case 'more':
        return const FacilitiesMoreScreen();
    }
    return null;
  }

  static List<RouteBase> subRoutes(
      String segment, GlobalKey<NavigatorState> rootNavigatorKey) {
    return switch (segment) {
      'today' => [
          GoRoute(
            path: scannerSegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? const StaffFacilitiesScannerScreen()
                : const FacilitiesScannerScreen(),
          ),
          _resultRoute(rootNavigatorKey),
          _counterRoute(rootNavigatorKey),
        ],
      'facilities' => [
          GoRoute(
            path: facilitySegment,
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => AppEnv.hasBackend
                ? StaffFacilitiesFacilityScreen(facilityId: _id(state))
                : FacilitiesFacilityScreen(facilityId: _id(state)),
            routes: [
              _counterRoute(rootNavigatorKey),
              GoRoute(
                path: closeSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => AppEnv.hasBackend
                    ? StaffFacilitiesCloseScreen(facilityId: _id(state))
                    : FacilitiesCloseScreen(facilityId: _id(state)),
              ),
              GoRoute(
                path: scannerSegment,
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => AppEnv.hasBackend
                    ? const StaffFacilitiesScannerScreen()
                    : FacilitiesScannerScreen(basePath: facility(_id(state))),
              ),
              _resultRoute(rootNavigatorKey),
            ],
          ),
        ],
      _ => const [],
    };
  }

  static String _id(GoRouterState state) => state.pathParameters[idParam] ?? '';

  static GoRoute _resultRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: resultSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final booking = state.extra;
          return booking is FacilityBookingEntity
              ? StaffFacilitiesBookingResultScreen(booking: booking)
              : FacilitiesScanResultScreen(
                  status: FacilitiesScanStatus.fromName(
                      state.pathParameters[statusParam]));
        },
      );

  static GoRoute _counterRoute(GlobalKey<NavigatorState> rootNavigatorKey) =>
      GoRoute(
        path: counterSegment,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => AppEnv.hasBackend
            ? StaffFacilitiesCounterScreen(facilityId: _id(state))
            : const FacilitiesCounterScreen(),
      );
}

class FacilitiesBookingsScreen extends StatelessWidget {
  const FacilitiesBookingsScreen({super.key});

  List<String> get _filters => [
        LocaleKeys.commonToday.tr(),
        LocaleKeys.facilitiesBookingsTomorrow.tr(),
        LocaleKeys.facilitiesBookingsCancelled.tr(),
      ];

  List<FacilitiesBookingEntity> get _bookings => [
        FacilitiesBookingEntity(
          id: 'pool-mona',
          icon: AppIcons.waves,
          facility: LocaleKeys.facilitiesSamplePool.tr(),
          residentName: LocaleKeys.facilitiesSampleMonaName.tr(),
          unit: LocaleKeys.facilitiesSampleFlat8a.tr(),
          time: formatClock('16:00'),
        ),
        FacilitiesBookingEntity(
          id: 'padel-omar',
          icon: AppIcons.trophy,
          facility: LocaleKeys.facilitiesSamplePadel2.tr(),
          residentName: LocaleKeys.facilitiesSampleOmarName.tr(),
          unit: LocaleKeys.facilitiesSampleVilla27.tr(),
          time: formatClock('18:00'),
        ),
        FacilitiesBookingEntity(
          id: 'gym-karim',
          icon: AppIcons.dumbbell,
          facility: LocaleKeys.facilitiesSampleGym.tr(),
          residentName: LocaleKeys.facilitiesSampleKarimName.tr(),
          unit: LocaleKeys.facilitiesSampleFlat5b.tr(),
          time: formatClock('19:00'),
        ),
        FacilitiesBookingEntity(
          id: 'hall-hala',
          icon: AppIcons.building,
          facility: LocaleKeys.facilitiesSampleClubHall.tr(),
          residentName: LocaleKeys.facilitiesSampleHalaName.tr(),
          unit: LocaleKeys.facilitiesSampleVilla33.tr(),
          time: formatClock('20:30'),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: FacilitiesBookingsBody(filters: _filters, bookings: _bookings),
    );
  }
}

class FacilitiesCloseScreen extends StatelessWidget {
  const FacilitiesCloseScreen({super.key, required this.facilityId});

  final String facilityId;

  String get _facilityName => LocaleKeys.facilitiesSampleTennis.tr();

  List<String> get _reasons => [
        LocaleKeys.facilitiesCloseMaintenance.tr(),
        LocaleKeys.facilitiesClosePrivateEvent.tr(),
        LocaleKeys.facilitiesCloseOther.tr(),
      ];

  List<FacilitiesAffectedBookingEntity> get _affected => [
        FacilitiesAffectedBookingEntity(
          letter: LocaleKeys.facilitiesSampleKarimLetter.tr(),
          name: LocaleKeys.facilitiesSampleKarimName.tr(),
          unit: LocaleKeys.facilitiesSampleFlat5b.tr(),
          time: formatClock('09:00'),
        ),
        FacilitiesAffectedBookingEntity(
          letter: LocaleKeys.facilitiesSampleMonaLetter.tr(),
          name: LocaleKeys.facilitiesSampleMonaName.tr(),
          unit: LocaleKeys.facilitiesSampleFlat8a.tr(),
          time: formatClock('11:00'),
        ),
      ];

  Future<void> _confirm(BuildContext context) async {
    final isConfirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.lock,
      title: LocaleKeys.facilitiesCloseConfirmTitle.tr(
        namedArgs: {
          'facility': _facilityName,
          'range': formatTimeRange('08:00', '12:00')
        },
      ),
      message: LocaleKeys.facilitiesCloseConfirmLine.tr(),
      confirmLabel: LocaleKeys.facilitiesCloseConfirm.tr(),
      confirmIcon: AppIcons.lock,
      cancelLabel: LocaleKeys.commonBack.tr(),
    );
    if (isConfirmed && context.mounted) context.go(FacilitiesRoutes.list);
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.facilitiesCloseTitle.tr()),
      body: FacilitiesCloseBody(
        facilityName: _facilityName,
        reasons: _reasons,
        fromTime: LocaleKeys.facilitiesCloseTomorrowAt
            .tr(namedArgs: {'time': formatClock('08:00')}),
        toTime: LocaleKeys.facilitiesCloseTomorrowAt
            .tr(namedArgs: {'time': formatClock('12:00')}),
        affected: _affected,
      ),
      pinned: AppPinnedActions(
        explanation: LocaleKeys.facilitiesCloseHint.tr(),
        primary: AppPrimaryButton(
          label: LocaleKeys.facilitiesCloseCloseNamed
              .tr(namedArgs: {'facility': _facilityName}),
          icon: AppIcons.lock,
          onPressed: () => _confirm(context),
        ),
      ),
    );
  }
}

class FacilitiesCounterScreen extends StatelessWidget {
  const FacilitiesCounterScreen({super.key});

  static const int _capacity = 40;

  @override
  Widget build(BuildContext context) {
    return AppIndexScope(
      initialIndex: 12,
      builder: (context, count, onCountChanged) => AppScaffold(
        surface: AppSurface.dark,
        backRow: AppBackRow(title: LocaleKeys.facilitiesSamplePool.tr()),
        body: FacilitiesCounterBody(
          count: count,
          capacity: _capacity,
          lastEntry: LocaleKeys.facilitiesCounterLastEntry
              .tr(namedArgs: {'time': formatClock('16:42')}),
        ),
        pinned: AppPinnedActions(
          explanation: LocaleKeys.facilitiesCounterHint
              .tr(namedArgs: {'count': '$_capacity'}),
          secondary: AppSecondaryButton(
            label: LocaleKeys.facilitiesCounterCheckOut.tr(),
            icon: AppIcons.minus,
            onPressed: count > 0 ? () => onCountChanged(count - 1) : null,
          ),
          primary: AppPrimaryButton(
            label: LocaleKeys.facilitiesCounterCheckIn.tr(),
            icon: AppIcons.plus,
            onPressed:
                count < _capacity ? () => onCountChanged(count + 1) : null,
          ),
        ),
      ),
    );
  }
}

class FacilitiesFacilityScreen extends StatelessWidget {
  const FacilitiesFacilityScreen({super.key, required this.facilityId});

  final String facilityId;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.facilitiesSamplePool.tr()),
      body: FacilitiesFacilityBody(
        isOpen: true,
        peopleInside: LocaleKeys.facilitiesFacilityPeopleInside
            .tr(namedArgs: {'count': '12'}),
        capacity: LocaleKeys.facilitiesFacilityCapacity
            .tr(namedArgs: {'count': '40'}),
        facts: [
          AppInfoLineData(
            icon: AppIcons.calendarClock,
            label: LocaleKeys.facilitiesFacilityNextBooking.tr(),
            value: LocaleKeys.facilitiesSampleNextBookingValue.tr(
              namedArgs: {
                'time': formatClock('18:30'),
                'name': LocaleKeys.facilitiesSampleMonaName.tr()
              },
            ),
          ),
          AppInfoLineData(
            icon: AppIcons.lifeBuoy,
            label: LocaleKeys.facilitiesFacilityLifeguard.tr(),
            value: LocaleKeys.facilitiesSampleLifeguardName.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.sparkles,
            label: LocaleKeys.facilitiesFacilityLastCleaned.tr(),
            value: LocaleKeys.facilitiesResultTodayRange
                .tr(namedArgs: {'range': formatClock('07:00')}),
          ),
        ],
        onSummaryPressed: () =>
            context.push(FacilitiesRoutes.facilityCounter(facilityId)),
      ),
      pinned: AppPinnedActions(
        secondary: AppSecondaryButton(
          label: LocaleKeys.facilitiesFacilityClose.tr(),
          icon: AppIcons.lock,
          onPressed: () => context.push(FacilitiesRoutes.close(facilityId)),
        ),
        primary: AppPrimaryButton(
          label: LocaleKeys.facilitiesScannerTitle.tr(),
          icon: AppIcons.scanLine,
          onPressed: () =>
              context.push(FacilitiesRoutes.facilityScanner(facilityId)),
        ),
      ),
    );
  }
}

class FacilitiesListScreen extends StatelessWidget {
  const FacilitiesListScreen({super.key});

  List<FacilitiesFacilityEntity> get _facilities => [
        FacilitiesFacilityEntity(
          id: 'pool',
          icon: AppIcons.waves,
          name: LocaleKeys.facilitiesSamplePool.tr(),
          line: LocaleKeys.facilitiesSamplePoolLine.tr(),
          isOpen: true,
        ),
        FacilitiesFacilityEntity(
          id: 'padel-2',
          icon: AppIcons.trophy,
          name: LocaleKeys.facilitiesSamplePadel2.tr(),
          line: LocaleKeys.facilitiesSamplePadelLine
              .tr(namedArgs: {'time': formatClock('19:00')}),
          isOpen: true,
        ),
        FacilitiesFacilityEntity(
          id: 'gym',
          icon: AppIcons.dumbbell,
          name: LocaleKeys.facilitiesSampleGym.tr(),
          line: LocaleKeys.facilitiesSampleGymLine.tr(),
          isOpen: true,
        ),
        FacilitiesFacilityEntity(
          id: 'club-hall',
          icon: AppIcons.building,
          name: LocaleKeys.facilitiesSampleClubHall.tr(),
          line: LocaleKeys.facilitiesSampleHallLine
              .tr(namedArgs: {'time': formatClock('20:00')}),
          isOpen: false,
        ),
        FacilitiesFacilityEntity(
          id: 'tennis',
          icon: AppIcons.trophy,
          name: LocaleKeys.facilitiesSampleTennis.tr(),
          line: LocaleKeys.facilitiesSampleTennisLine.tr(),
          isOpen: true,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      hasTabBar: true,
      body: FacilitiesListBody(
        facilities: _facilities,
        onFacilityPressed: (facility) =>
            context.push(FacilitiesRoutes.facility(facility.id)),
      ),
    );
  }
}

class FacilitiesMoreScreen extends StatelessWidget {
  const FacilitiesMoreScreen({super.key});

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
      body: FacilitiesMoreBody(onSignOutPressed: () => _signOut(context)),
    );
  }
}

class FacilitiesScanResultScreen extends StatelessWidget {
  const FacilitiesScanResultScreen({super.key, required this.status});

  final FacilitiesScanStatus status;

  bool get _isValid => status == FacilitiesScanStatus.valid;

  String get _residentName => LocaleKeys.facilitiesSampleOmarName.tr();

  List<AppInfoLineData> get _facts => _isValid
      ? [
          AppInfoLineData(
            icon: AppIcons.user,
            label: LocaleKeys.facilitiesResultResident.tr(),
            value: LocaleKeys.facilitiesBookingsLine.tr(
              namedArgs: {
                'resident': _residentName,
                'unit': LocaleKeys.facilitiesSampleVilla27.tr()
              },
            ),
          ),
          AppInfoLineData(
            icon: AppIcons.clock,
            label: LocaleKeys.facilitiesResultTime.tr(),
            value: formatTimeRange('18:00', '19:00'),
          ),
          AppInfoLineData(
            icon: AppIcons.users,
            label: LocaleKeys.facilitiesResultGuests.tr(),
            value: LocaleKeys.facilitiesResultOneGuest.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.creditCard,
            label: LocaleKeys.facilitiesResultPayment.tr(),
            value: LocaleKeys.facilitiesResultPaidOnline.tr(),
          ),
        ]
      : [
          AppInfoLineData(
            icon: AppIcons.building2,
            label: LocaleKeys.facilitiesResultFacility.tr(),
            value: LocaleKeys.facilitiesSamplePadel2.tr(),
          ),
          AppInfoLineData(
            icon: AppIcons.calendar,
            label: LocaleKeys.facilitiesResultSlot.tr(),
            value: LocaleKeys.facilitiesResultTodayRange
                .tr(namedArgs: {'range': formatTimeRange('20:00', '21:00')}),
          ),
        ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.facilitiesResultTitle.tr()),
      body: FacilitiesScanResultBody(
        isValid: _isValid,
        title: _isValid
            ? LocaleKeys.facilitiesResultValid.tr()
            : LocaleKeys.facilitiesResultWrongTime.tr(),
        line: _isValid
            ? LocaleKeys.facilitiesSamplePadel2.tr()
            : LocaleKeys.facilitiesResultWrongTimeLine.tr(namedArgs: {
                'name': _residentName,
                'time': formatClock('20:00')
              }),
        facts: _facts,
        note: _isValid ? null : LocaleKeys.facilitiesResultBookingOnly.tr(),
      ),
      pinned: _isValid
          ? AppPinnedActions(
              explanation: LocaleKeys.facilitiesResultValidHint
                  .tr(namedArgs: {'name': _residentName}),
              primary: AppPrimaryButton(
                label: LocaleKeys.facilitiesTodayCheckIn.tr(),
                icon: AppIcons.logIn,
                onPressed: () => context.go(FacilitiesRoutes.today),
              ),
            )
          : AppPinnedActions(
              primary: AppPrimaryButton(
                label: LocaleKeys.facilitiesResultScanAnother.tr(),
                icon: AppIcons.scanLine,
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(FacilitiesRoutes.scanner),
              ),
            ),
    );
  }
}

class FacilitiesScannerScreen extends StatelessWidget {
  const FacilitiesScannerScreen(
      {super.key, this.basePath = FacilitiesRoutes.today});

  final String basePath;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      backRow: AppBackRow(title: LocaleKeys.facilitiesScannerTitle.tr()),
      body: FacilitiesScannerBody(
        onCodeScanned: () => context.push(FacilitiesRoutes.result(
            FacilitiesScanStatus.valid,
            basePath: basePath)),
        onWrongTimePreview: () => context.push(FacilitiesRoutes.result(
            FacilitiesScanStatus.wrongTime,
            basePath: basePath)),
        onSearchPressed: () {},
      ),
    );
  }
}

class FacilitiesTodayScreen extends StatelessWidget {
  const FacilitiesTodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      surface: AppSurface.dark,
      hasTabBar: true,
      extendsBehindStatusBar: true,
      body: FacilitiesTodayBody(
        staffName: LocaleKeys.rolesFacilitiesStaff.tr(),
        roleLine: LocaleKeys.commonRoleLine.tr(
          namedArgs: {
            'role': LocaleKeys.facilitiesTodayRoleTitle.tr(),
            'post': LocaleKeys.rolesFacilitiesPost.tr()
          },
        ),
        todayBookingsCount: 18,
        inPoolCount: 12,
        startsIn: LocaleKeys.facilitiesSampleInTenMinutes.tr(),
        nextTitle: LocaleKeys.facilitiesSampleAtTime.tr(
          namedArgs: {
            'place': LocaleKeys.facilitiesSamplePadel2.tr(),
            'time': formatClock('18:00')
          },
        ),
        nextLine: LocaleKeys.facilitiesSampleOmarWithGuest.tr(),
        onTodayBookingsPressed: () => context.go(FacilitiesRoutes.bookings),
        onInPoolPressed: () => context.push(FacilitiesRoutes.todayCounter),
        onCheckInPressed: () =>
            context.push(FacilitiesRoutes.result(FacilitiesScanStatus.valid)),
        onScanPressed: () => context.push(FacilitiesRoutes.scanner),
      ),
    );
  }
}

/// The live counter with a backend: `occupancy_in` / `occupancy_out`. The
/// server refuses at the maximum (`at_capacity`).
class StaffFacilitiesCounterScreen extends StatefulWidget {
  const StaffFacilitiesCounterScreen({super.key, required this.facilityId});

  final String facilityId;

  @override
  State<StaffFacilitiesCounterScreen> createState() =>
      _StaffFacilitiesCounterScreenState();
}

class _StaffFacilitiesCounterScreenState
    extends State<StaffFacilitiesCounterScreen> {
  int? _count;
  DateTime? _lastEntry;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final id = int.tryParse(widget.facilityId);
    return AppLoadView<FacilityStatusEntity?>(
      load: () => FacilitiesBackend.loadFacility(id),
      surface: AppSurface.dark,
      backRow: AppBackRow(title: LocaleKeys.facilitiesResultFacility.tr()),
      builder: (context, facility, reload) {
        final count = _count ?? facility?.peopleInside ?? 0;
        final capacity = facility?.maxOccupancy ?? 0;
        final lastEntry = _lastEntry;
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            surface: AppSurface.dark,
            backRow: AppBackRow(
                title: facility?.titleFor(languageCode) ??
                    LocaleKeys.facilitiesResultFacility.tr()),
            body: FacilitiesCounterBody(
              count: count,
              capacity: capacity,
              lastEntry: lastEntry == null
                  ? ''
                  : LocaleKeys.facilitiesCounterLastEntry
                      .tr(namedArgs: {'time': formatClock(clockOf(lastEntry))}),
            ),
            pinned: AppPinnedActions(
              explanation: LocaleKeys.facilitiesCounterHint
                  .tr(namedArgs: {'count': '$capacity'}),
              secondary: AppSecondaryButton(
                label: LocaleKeys.facilitiesCounterCheckOut.tr(),
                icon: AppIcons.minus,
                onPressed: id == null || count <= 0
                    ? null
                    : () => send(
                          () => serviceLocator<CountFacilityOut>()(id),
                          onSuccess: (int newCount) =>
                              setState(() => _count = newCount),
                        ),
              ),
              primary: AppPrimaryButton(
                label: LocaleKeys.facilitiesCounterCheckIn.tr(),
                icon: AppIcons.plus,
                onPressed: id == null || (capacity > 0 && count >= capacity)
                    ? null
                    : () => send(
                          () => serviceLocator<CountFacilityIn>()(id),
                          onSuccess: (int newCount) => setState(() {
                            _count = newCount;
                            _lastEntry = DateTime.now();
                          }),
                        ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Check-in of a booking with a backend. Reached from the bookings list or
/// the name search; «تسجيل الحضور» calls `check_in_booking`, which answers
/// wrong_time outside the slot.
class StaffFacilitiesBookingResultScreen extends StatefulWidget {
  const StaffFacilitiesBookingResultScreen({super.key, required this.booking});

  final FacilityBookingEntity booking;

  @override
  State<StaffFacilitiesBookingResultScreen> createState() =>
      _StaffFacilitiesBookingResultScreenState();
}

class _StaffFacilitiesBookingResultScreenState
    extends State<StaffFacilitiesBookingResultScreen> {
  FacilityCheckInEntity? _wrongTime;

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final languageCode = context.locale.languageCode;
    final name = booking.bookerName ?? '';
    final wrongTime = _wrongTime;
    final startsAt = wrongTime?.correctStartsAt ?? booking.startsAt;
    final endsAt = wrongTime?.correctEndsAt ?? booking.endsAt;
    final range = startsAt == null || endsAt == null
        ? ''
        : formatTimeRange(clockOf(startsAt), clockOf(endsAt));
    final isValid = wrongTime == null;
    return AppBackendAction(
      builder: (context, isBusy, send) => AppScaffold(
        backRow: AppBackRow(title: LocaleKeys.facilitiesResultTitle.tr()),
        body: FacilitiesScanResultBody(
          isValid: isValid,
          title: isValid
              ? LocaleKeys.facilitiesResultValid.tr()
              : LocaleKeys.facilitiesResultWrongTime.tr(),
          line: isValid
              ? booking.facilityTitleFor(languageCode)
              : LocaleKeys.facilitiesResultWrongTimeLine.tr(namedArgs: {
                  'name': name,
                  'time':
                      startsAt == null ? '' : formatClock(clockOf(startsAt)),
                }),
          facts: [
            AppInfoLineData(
              icon: AppIcons.user,
              label: LocaleKeys.facilitiesResultResident.tr(),
              value: LocaleKeys.facilitiesBookingsLine.tr(namedArgs: {
                'resident': name,
                'unit': booking.unitName ?? '',
              }),
            ),
            AppInfoLineData(
              icon: AppIcons.clock,
              label: LocaleKeys.facilitiesResultTime.tr(),
              value: range,
            ),
            AppInfoLineData(
              icon: AppIcons.users,
              label: LocaleKeys.facilitiesResultGuests.tr(),
              value: LocaleKeys.facilitiesBackendGuests.tr(
                  namedArgs: {'count': ltrIsolate('${booking.guestCount}')}),
            ),
            AppInfoLineData(
              icon: AppIcons.creditCard,
              label: LocaleKeys.facilitiesResultPayment.tr(),
              value: booking.feePiastres == 0
                  ? LocaleKeys.facilitiesBackendFree.tr()
                  : LocaleKeys.facilitiesBackendFee.tr(namedArgs: {
                      'amount': formatThousands(booking.feePiastres / 100),
                    }),
            ),
          ],
          note: isValid ? null : LocaleKeys.facilitiesResultBookingOnly.tr(),
        ),
        pinned: isValid
            ? AppPinnedActions(
                explanation: LocaleKeys.facilitiesResultValidHint
                    .tr(namedArgs: {'name': name}),
                primary: AppPrimaryButton(
                  label: LocaleKeys.facilitiesTodayCheckIn.tr(),
                  icon: AppIcons.logIn,
                  isLoading: isBusy,
                  onPressed: () => send(
                    () => serviceLocator<CheckInFacilityBooking>()(
                        booking.bookingId),
                    onSuccess: (FacilityCheckInEntity result) {
                      if (!result.isCheckedIn) {
                        setState(() => _wrongTime = result);
                        return;
                      }
                      context.showAppMessage(
                          LocaleKeys.facilitiesBackendCheckedIn.tr());
                      context.go(FacilitiesRoutes.today);
                    },
                  ),
                ),
              )
            : AppPinnedActions(
                primary: AppPrimaryButton(
                  label: LocaleKeys.facilitiesResultScanAnother.tr(),
                  icon: AppIcons.scanLine,
                  onPressed: () => context.pop(),
                ),
              ),
      ),
    );
  }
}

/// «تسجيل حضور» with a backend: reading the booking QR needs a camera
/// package, so the officer searches the booking by name or unit
/// (`search_bookings`) and opens its check-in.
class StaffFacilitiesScannerScreen extends StatefulWidget {
  const StaffFacilitiesScannerScreen({super.key});

  @override
  State<StaffFacilitiesScannerScreen> createState() =>
      _StaffFacilitiesScannerScreenState();
}

class _StaffFacilitiesScannerScreenState
    extends State<StaffFacilitiesScannerScreen> {
  Timer? _debounce;
  List<FacilityBookingEntity> _bookings = const [];
  String _message = LocaleKeys.facilitiesBackendSearchHint.tr();

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      if (query.trim().length < 2) {
        setState(() {
          _bookings = const [];
          _message = LocaleKeys.facilitiesBackendSearchHint.tr();
        });
        return;
      }
      final result = await StaffCompound.run(
        (compoundId) => serviceLocator<SearchFacilityBookings>()(
          SearchFacilityBookingsParams(compoundId: compoundId, query: query),
        ),
      );
      if (!mounted) return;
      setState(() => result.match(
            (failure) {
              _bookings = const [];
              _message = failure.toLocalizedMessage();
            },
            (bookings) {
              _bookings = bookings;
              _message = LocaleKeys.commonNoResults.tr();
            },
          ));
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return AppScaffold(
      backRow: AppBackRow(title: LocaleKeys.facilitiesScannerTitle.tr()),
      body: Padding(
        padding: AppSpace.screenHorizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              icon: AppIcons.search,
              label: LocaleKeys.facilitiesScannerSearchByName.tr(),
              hint: LocaleKeys.facilitiesBackendSearchHint.tr(),
              autofocus: true,
              onChanged: _onQueryChanged,
            ),
            Gap.h16,
            if (_bookings.isEmpty)
              AppStatusBody.message(
                icon: AppIcons.calendarCheck,
                title: _message,
                line: '',
              )
            else
              for (final booking in _bookings) ...[
                AppListRowCard(
                  icon: FacilitiesBackend.iconOf(
                      booking.facilityTitleEnglish ?? ''),
                  title: booking.facilityTitleFor(languageCode),
                  subtitle: LocaleKeys.facilitiesBookingsLine.tr(namedArgs: {
                    'resident': booking.bookerName ?? '',
                    'unit': booking.unitName ?? '',
                  }),
                  onTap: () => context.push(
                    FacilitiesRoutes.result(FacilitiesScanStatus.valid),
                    extra: booking,
                  ),
                ),
                Gap.h8,
              ],
          ],
        ),
      ),
    );
  }
}

/// «إغلاق مرفق» with a backend: closes from the next full hour for four
/// hours; the affected bookings come from `close_facility_preview`, and the
/// confirmed closure (`close_facility`) cancels and refunds them.
class StaffFacilitiesCloseScreen extends StatefulWidget {
  const StaffFacilitiesCloseScreen({super.key, required this.facilityId});

  final String facilityId;

  @override
  State<StaffFacilitiesCloseScreen> createState() =>
      _StaffFacilitiesCloseScreenState();
}

class _StaffFacilitiesCloseScreenState
    extends State<StaffFacilitiesCloseScreen> {
  static const List<String> _reasonCodes = [
    'maintenance',
    'private_event',
    'other',
  ];

  late final DateTime _from = () {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, now.hour + 1);
  }();
  late final DateTime _until = _from.add(const Duration(hours: 4));
  int _reasonIndex = 0;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final id = int.tryParse(widget.facilityId) ?? 0;
    final backRow = AppBackRow(title: LocaleKeys.facilitiesCloseTitle.tr());
    return AppLoadView<(FacilityStatusEntity?, List<FacilityBookingEntity>)>(
      load: () async {
        final facility = await FacilitiesBackend.loadFacility(id);
        final affected = await serviceLocator<PreviewFacilityClosure>()(
          PreviewFacilityClosureParams(
              facilityId: id, from: _from, until: _until),
        );
        return facility.flatMap(
            (facility) => affected.map((bookings) => (facility, bookings)));
      },
      backRow: backRow,
      builder: (context, data, reload) {
        final (facility, affected) = data;
        final facilityName = facility?.titleFor(languageCode) ?? '';
        final range = formatTimeRange(clockOf(_from), clockOf(_until));
        final fromDay = dayAndDateOf(_from, languageCode);
        return AppBackendAction(
          builder: (context, isBusy, send) => AppScaffold(
            backRow: backRow,
            body: FacilitiesCloseBody(
              facilityName: facilityName,
              reasons: [
                LocaleKeys.facilitiesCloseMaintenance.tr(),
                LocaleKeys.facilitiesClosePrivateEvent.tr(),
                LocaleKeys.facilitiesCloseOther.tr(),
              ],
              onReasonChanged: (index) => _reasonIndex = index,
              fromTime: LocaleKeys.facilitiesBackendAt.tr(namedArgs: {
                'day': fromDay,
                'time': formatClock(clockOf(_from)),
              }),
              toTime: LocaleKeys.facilitiesBackendAt.tr(namedArgs: {
                'day': dayAndDateOf(_until, languageCode),
                'time': formatClock(clockOf(_until)),
              }),
              affected: [
                for (final booking in affected)
                  FacilitiesAffectedBookingEntity(
                    letter: firstLetter(booking.bookerName ?? ''),
                    name: booking.bookerName ?? '',
                    unit: booking.unitName ?? '',
                    time: booking.startsAt == null
                        ? ''
                        : formatClock(clockOf(booking.startsAt!)),
                  ),
              ],
            ),
            pinned: AppPinnedActions(
              explanation: affected.isEmpty
                  ? LocaleKeys.facilitiesBackendNoAffected.tr()
                  : LocaleKeys.facilitiesBackendCloseHintCount.tr(
                      namedArgs: {'count': ltrIsolate('${affected.length}')}),
              primary: AppPrimaryButton(
                label: LocaleKeys.facilitiesCloseCloseNamed
                    .tr(namedArgs: {'facility': facilityName}),
                icon: AppIcons.lock,
                isLoading: isBusy,
                onPressed: () async {
                  final isConfirmed = await showAppConfirmSheet(
                    context,
                    icon: AppIcons.lock,
                    title: LocaleKeys.facilitiesCloseCloseNamed
                        .tr(namedArgs: {'facility': '$facilityName $range'}),
                    message: LocaleKeys.facilitiesCloseConfirmLine.tr(),
                    confirmLabel: LocaleKeys.facilitiesCloseConfirm.tr(),
                    confirmIcon: AppIcons.lock,
                    cancelLabel: LocaleKeys.commonBack.tr(),
                  );
                  if (!isConfirmed || !context.mounted) return;
                  await send(
                    () => serviceLocator<CloseFacility>()(CloseFacilityParams(
                      facilityId: id,
                      reasonCode: _reasonCodes[_reasonIndex],
                      from: _from,
                      until: _until,
                    )),
                    onSuccess: (_) {
                      context.showAppMessage(
                          LocaleKeys.facilitiesBackendClosedDone.tr());
                      context.go(FacilitiesRoutes.list);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

/// «اليوم» with a backend: today's bookings, people inside the busiest
/// facility and the next booking (`facilities_today`).
class StaffFacilitiesTodayScreen extends StatelessWidget {
  const StaffFacilitiesTodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return AppLoadView<List<FacilityStatusEntity>>(
      load: FacilitiesBackend.loadFacilities,
      surface: AppSurface.dark,
      hasTabBar: true,
      refreshEvery: const Duration(seconds: 30),
      builder: (context, facilities, reload) {
        final totalBookings = facilities.fold<int>(
            0, (sum, facility) => sum + facility.bookingsToday);
        final busiest = facilities.isEmpty
            ? null
            : (facilities.toList()
                  ..sort((a, b) => b.peopleInside.compareTo(a.peopleInside)))
                .first;
        final upcoming = facilities
            .where((facility) => facility.nextStartsAt != null)
            .toList()
          ..sort((a, b) => a.nextStartsAt!.compareTo(b.nextStartsAt!));
        final next = upcoming.isEmpty ? null : upcoming.first;
        final minutes = next == null
            ? 0
            : next.nextStartsAt!.difference(DateTime.now()).inMinutes;
        return AppScaffold(
          surface: AppSurface.dark,
          hasTabBar: true,
          extendsBehindStatusBar: true,
          body: FacilitiesTodayBody(
            staffName: StaffCompound.nameOr(
              LocaleKeys.facilitiesTodayRoleTitle.tr(),
              languageCode: context.locale.languageCode,
            ),
            roleLine: LocaleKeys.commonRoleLine.tr(namedArgs: {
              'role': LocaleKeys.facilitiesTodayRoleTitle.tr(),
              'post': LocaleKeys.rolesFacilitiesPost.tr(),
            }),
            todayBookingsCount: totalBookings,
            inPoolCount: busiest?.peopleInside ?? 0,
            startsIn: next == null
                ? ''
                : LocaleKeys.facilitiesBackendInMinutes.tr(namedArgs: {
                    'count': ltrIsolate('${minutes < 0 ? 0 : minutes}')
                  }),
            nextTitle: next == null
                ? LocaleKeys.facilitiesBackendNoneNext.tr()
                : LocaleKeys.facilitiesSampleAtTime.tr(namedArgs: {
                    'place': next.titleFor(languageCode),
                    'time': formatClock(clockOf(next.nextStartsAt!)),
                  }),
            nextLine: next?.nextUnitName ?? '',
            onTodayBookingsPressed: () => context.go(FacilitiesRoutes.bookings),
            onInPoolPressed: busiest == null
                ? null
                : () => context.push(
                    FacilitiesRoutes.facilityCounter('${busiest.facilityId}')),
            onCheckInPressed: () => context.push(FacilitiesRoutes.scanner),
            onScanPressed: () => context.push(FacilitiesRoutes.scanner),
          ),
        );
      },
    );
  }
}

class StaffFacilitiesBookingsScreen extends StatelessWidget {
  const StaffFacilitiesBookingsScreen({super.key});

  static ResultFuture<Map<FacilityBookingsFilter, List<FacilityBookingEntity>>>
      _loadAll() => StaffCompound.run((compoundId) async {
            final results = await Future.wait([
              for (final filter in FacilityBookingsFilter.values)
                serviceLocator<GetFacilityBookings>()(
                  GetFacilityBookingsParams(
                      compoundId: compoundId, filter: filter),
                ),
            ]);
            final lists =
                <FacilityBookingsFilter, List<FacilityBookingEntity>>{};
            for (var i = 0; i < results.length; i++) {
              final failure = results[i].getLeft().toNullable();
              if (failure != null) return Left(failure);
              lists[FacilityBookingsFilter.values[i]] =
                  results[i].getOrElse((_) => const []);
            }
            return Right(lists);
          });

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return AppLoadView<Map<FacilityBookingsFilter, List<FacilityBookingEntity>>>(
      load: _loadAll,
      hasTabBar: true,
      refreshEvery: const Duration(minutes: 1),
      builder: (context, lists, reload) => BlocProvider(
        create: (_) => SelectionCubit(),
        child: BlocBuilder<SelectionCubit, int>(
          builder: (context, filterIndex) {
            final filter = FacilityBookingsFilter.values[filterIndex];
            final bookings =
                lists[filter] ?? const <FacilityBookingEntity>[];
            String labelOf(String text, FacilityBookingsFilter of) =>
                '$text ${ltrIsolate('${(lists[of] ?? const []).length}')}';
            return AppScaffold(
              hasTabBar: true,
              body: FacilitiesBookingsBody(
                filters: [
                  labelOf(LocaleKeys.commonToday.tr(),
                      FacilityBookingsFilter.today),
                  labelOf(LocaleKeys.facilitiesBookingsTomorrow.tr(),
                      FacilityBookingsFilter.tomorrow),
                  labelOf(LocaleKeys.facilitiesBookingsCancelled.tr(),
                      FacilityBookingsFilter.cancelled),
                ],
                initialFilterIndex: filterIndex,
                onFilterSelected: context.read<SelectionCubit>().select,
                bookings: [
                  for (final booking in bookings)
                    FacilitiesBackend.bookingRow(booking, languageCode),
                ],
                onBookingPressed: filter == FacilityBookingsFilter.cancelled
                    ? null
                    : (row) async {
                        await context.push(
                          FacilitiesRoutes.result(FacilitiesScanStatus.valid),
                          extra: bookings.firstWhere(
                              (booking) => booking.bookingId == row.id),
                        );
                        await reload();
                      },
                emptyState: AppStatusBody.message(
                  icon: AppIcons.calendarCheck,
                  title: LocaleKeys.facilitiesBackendNoBookings.tr(),
                  line: LocaleKeys.facilitiesBackendNoBookingsLine.tr(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// «المرافق» with a backend: every facility, its occupancy or closure.
class StaffFacilitiesListScreen extends StatelessWidget {
  const StaffFacilitiesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return AppLoadView<List<FacilityStatusEntity>>(
      load: FacilitiesBackend.loadFacilities,
      hasTabBar: true,
      builder: (context, facilities, reload) => AppScaffold(
        hasTabBar: true,
        body: FacilitiesListBody(
          facilities: [
            for (final facility in facilities)
              FacilitiesBackend.row(facility, languageCode),
          ],
          onFacilityPressed: (facility) =>
              context.push(FacilitiesRoutes.facility(facility.id)),
        ),
      ),
    );
  }
}

/// One facility with a backend: occupancy, the next booking, and the
/// buttons to count people, check in, or close it.
class StaffFacilitiesFacilityScreen extends StatelessWidget {
  const StaffFacilitiesFacilityScreen({super.key, required this.facilityId});

  final String facilityId;

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    return AppLoadView<FacilityStatusEntity?>(
      load: () => FacilitiesBackend.loadFacility(int.tryParse(facilityId)),
      backRow: AppBackRow(title: LocaleKeys.facilitiesResultFacility.tr()),
      builder: (context, facility, reload) {
        if (facility == null) {
          return AppScaffold(
            backRow:
                AppBackRow(title: LocaleKeys.facilitiesResultFacility.tr()),
            body: AppStatusBody.message(
              icon: AppIcons.building2,
              title: LocaleKeys.commonNoResults.tr(),
              line: '',
            ),
          );
        }
        final nextAt = facility.nextStartsAt;
        return AppScaffold(
          backRow: AppBackRow(title: facility.titleFor(languageCode)),
          body: FacilitiesFacilityBody(
            isOpen: !facility.isClosed,
            peopleInside: LocaleKeys.facilitiesFacilityPeopleInside
                .tr(namedArgs: {'count': '${facility.peopleInside}'}),
            capacity: LocaleKeys.facilitiesFacilityCapacity
                .tr(namedArgs: {'count': '${facility.maxOccupancy}'}),
            facts: [
              AppInfoLineData(
                icon: AppIcons.calendarClock,
                label: LocaleKeys.facilitiesFacilityNextBooking.tr(),
                value: nextAt == null
                    ? LocaleKeys.facilitiesBackendNoneNext.tr()
                    : [formatClock(clockOf(nextAt)), facility.nextUnitName]
                        .whereType<String>()
                        .join('، '),
              ),
              if (facility.isClosed)
                AppInfoLineData(
                  icon: AppIcons.lock,
                  label: LocaleKeys.facilitiesCloseReason.tr(),
                  value: FacilitiesBackend.peopleLine(facility),
                ),
            ],
            onSummaryPressed: () =>
                context.push(FacilitiesRoutes.facilityCounter(facilityId)),
          ),
          pinned: AppPinnedActions(
            secondary: AppSecondaryButton(
              label: LocaleKeys.facilitiesFacilityClose.tr(),
              icon: AppIcons.lock,
              onPressed: () => context.push(FacilitiesRoutes.close(facilityId)),
            ),
            primary: AppPrimaryButton(
              label: LocaleKeys.facilitiesScannerTitle.tr(),
              icon: AppIcons.scanLine,
              onPressed: () =>
                  context.push(FacilitiesRoutes.facilityScanner(facilityId)),
            ),
          ),
        );
      },
    );
  }
}

class FacilitiesBookingsBody extends StatelessWidget {
  const FacilitiesBookingsBody(
      {super.key,
      required this.filters,
      required this.bookings,
      this.initialFilterIndex = 0,
      this.onFilterSelected,
      this.onBookingPressed,
      this.emptyState});

  final List<String> filters;
  final List<FacilitiesBookingEntity> bookings;
  final int initialFilterIndex;
  final ValueChanged<int>? onFilterSelected;
  final ValueChanged<FacilitiesBookingEntity>? onBookingPressed;

  /// Shown under the filters when there are no bookings.
  final Widget? emptyState;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.facilitiesBookingsTitle.tr(),
            subtitle: LocaleKeys.facilitiesBookingsSubtitle.tr()),
        AppSelectableFilterChipRow(
            labels: filters,
            initialIndex: initialFilterIndex,
            onSelected: onFilterSelected),
        Gap.h20,
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final booking in bookings)
                AppListRowCard(
                  icon: booking.icon,
                  title: booking.facility,
                  subtitle: LocaleKeys.facilitiesBookingsLine.tr(
                    namedArgs: {
                      'resident': booking.residentName,
                      'unit': booking.unit
                    },
                  ),
                  trailing: AppRowTimeTrailing(time: booking.time),
                  onTap: onBookingPressed == null
                      ? null
                      : () => onBookingPressed!(booking),
                ),
            ],
          ),
        ),
        if (bookings.isEmpty && emptyState != null) emptyState!,
      ],
    );
  }
}

class FacilitiesCloseBody extends StatelessWidget {
  const FacilitiesCloseBody({
    super.key,
    required this.facilityName,
    required this.reasons,
    required this.fromTime,
    required this.toTime,
    required this.affected,
    this.onReasonChanged,
  });

  final String facilityName;
  final List<String> reasons;
  final ValueChanged<int>? onReasonChanged;
  final String fromTime;
  final String toTime;
  final List<FacilitiesAffectedBookingEntity> affected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FacilitiesCloseDetailsCardWidget(
            facilityName: facilityName,
            reasons: reasons,
            onReasonChanged: onReasonChanged,
            fromTime: fromTime,
            toTime: toTime,
          ),
          Gap.h24,
          Text(LocaleKeys.facilitiesCloseAffected.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSpacedColumn(
            children: [
              for (final booking in affected)
                AppListRowCard(
                  letter: booking.letter,
                  title: booking.name,
                  subtitle: booking.unit,
                  trailing: AppRowTimeTrailing(time: booking.time),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class FacilitiesCloseDetailsCardWidget extends StatelessWidget {
  const FacilitiesCloseDetailsCardWidget({
    super.key,
    required this.facilityName,
    required this.reasons,
    required this.fromTime,
    required this.toTime,
    this.onReasonChanged,
  });

  final String facilityName;
  final List<String> reasons;
  final ValueChanged<int>? onReasonChanged;
  final String fromTime;
  final String toTime;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: LocaleKeys.facilitiesCloseFacility.tr(),
            icon: AppIcons.building2,
            initialValue: facilityName,
          ),
          Gap.h16,
          Text(LocaleKeys.facilitiesCloseReason.tr(),
              style: AppTextStyles.label.tint(context.palette.textSecondary)),
          Gap.h8,
          AppSelectableChipWrap(
              labels: reasons, isOnCard: true, onSelected: onReasonChanged),
          Gap.h16,
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: LocaleKeys.facilitiesCloseFrom.tr(),
                  icon: AppIcons.clock,
                  initialValue: fromTime,
                ),
              ),
              Gap.w8,
              Expanded(
                child: AppTextField(
                  label: LocaleKeys.facilitiesCloseTo.tr(),
                  icon: AppIcons.clock,
                  initialValue: toTime,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FacilitiesCounterBody extends StatelessWidget {
  const FacilitiesCounterBody(
      {super.key,
      required this.count,
      required this.capacity,
      required this.lastEntry});

  final int count;
  final int capacity;
  final String lastEntry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        children: [
          Gap.h32,
          AppProgressRing(
              progress: capacity == 0 ? 0 : count / capacity, label: '$count'),
          Gap.h16,
          Text(
            LocaleKeys.facilitiesCounterInsideOf
                .tr(namedArgs: {'count': '$capacity'}),
            textAlign: TextAlign.center,
            style: AppTextStyles.body.tint(context.palette.textSecondary),
          ),
          Gap.h24,
          AppStatusChip(icon: AppIcons.clock, label: lastEntry),
        ],
      ),
    );
  }
}

class FacilitiesFacilityBody extends StatelessWidget {
  const FacilitiesFacilityBody({
    super.key,
    required this.isOpen,
    required this.peopleInside,
    required this.capacity,
    required this.facts,
    this.onSummaryPressed,
  });

  final bool isOpen;
  final String peopleInside;
  final String capacity;
  final List<AppInfoLineData> facts;
  final VoidCallback? onSummaryPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onSummaryPressed,
            child: AppSummaryCard(
              chip: AppStatusChip(
                icon: isOpen ? AppIcons.circleCheck : AppIcons.lock,
                label: isOpen
                    ? LocaleKeys.facilitiesListOpen.tr()
                    : LocaleKeys.facilitiesListClosed.tr(),
              ),
              title: peopleInside,
              line: capacity,
            ),
          ),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
        ],
      ),
    );
  }
}

class FacilitiesListBody extends StatelessWidget {
  const FacilitiesListBody(
      {super.key, required this.facilities, this.onFacilityPressed});

  final List<FacilitiesFacilityEntity> facilities;
  final ValueChanged<FacilitiesFacilityEntity>? onFacilityPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPageHeader(
            title: LocaleKeys.facilitiesListTitle.tr(),
            subtitle: LocaleKeys.facilitiesListSubtitle.tr()),
        Padding(
          padding: AppSpace.screenHorizontal,
          child: AppSpacedColumn(
            children: [
              for (final facility in facilities)
                AppListRowCard(
                  icon: facility.icon,
                  title: facility.name,
                  subtitle: facility.line,
                  trailing: AppStatusChip(
                    icon:
                        facility.isOpen ? AppIcons.circleCheck : AppIcons.lock,
                    label: facility.isOpen
                        ? LocaleKeys.facilitiesListOpen.tr()
                        : LocaleKeys.facilitiesListClosed.tr(),
                  ),
                  onTap: onFacilityPressed == null
                      ? null
                      : () => onFacilityPressed!(facility),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class FacilitiesMoreBody extends StatelessWidget {
  const FacilitiesMoreBody({super.key, this.onSignOutPressed});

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

class FacilitiesScanResultBody extends StatelessWidget {
  const FacilitiesScanResultBody({
    super.key,
    required this.isValid,
    required this.title,
    required this.line,
    required this.facts,
    this.note,
  });

  final bool isValid;
  final String title;
  final String line;
  final List<AppInfoLineData> facts;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppResultHero(isAllowed: isValid, title: title, line: line),
          Gap.h12,
          AppCard(child: AppInfoList(lines: facts)),
          if (note != null) ...[
            Gap.h12,
            Text(
              note!,
              textAlign: TextAlign.center,
              style:
                  AppTextStyles.secondary.tint(context.palette.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class FacilitiesScannerBody extends StatelessWidget {
  const FacilitiesScannerBody(
      {super.key,
      this.onCodeScanned,
      this.onWrongTimePreview,
      this.onSearchPressed});

  final VoidCallback? onCodeScanned;
  final VoidCallback? onWrongTimePreview;
  final VoidCallback? onSearchPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpace.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onCodeScanned,
            onLongPress: onWrongTimePreview,
            child: AppScanViewfinder(
              hint: LocaleKeys.facilitiesScannerHint.tr(),
              height: AppSizes.viewfinderCompact,
              cornerAction: const AppFlashlightButton(),
            ),
          ),
          Gap.h24,
          AppSecondaryButton(
            label: LocaleKeys.facilitiesScannerSearchByName.tr(),
            icon: AppIcons.search,
            onPressed: onSearchPressed,
          ),
        ],
      ),
    );
  }
}

class FacilitiesTodayBody extends StatelessWidget {
  const FacilitiesTodayBody({
    super.key,
    required this.staffName,
    required this.roleLine,
    required this.todayBookingsCount,
    required this.inPoolCount,
    required this.startsIn,
    required this.nextTitle,
    required this.nextLine,
    this.onTodayBookingsPressed,
    this.onInPoolPressed,
    this.onCheckInPressed,
    this.onScanPressed,
  });

  final String staffName;
  final String roleLine;
  final int todayBookingsCount;
  final int inPoolCount;
  final String startsIn;
  final String nextTitle;
  final String nextLine;
  final VoidCallback? onTodayBookingsPressed;
  final VoidCallback? onInPoolPressed;
  final VoidCallback? onCheckInPressed;
  final VoidCallback? onScanPressed;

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
                  number: '$todayBookingsCount',
                  label: LocaleKeys.facilitiesTodayTodayBookings.tr(),
                  onTap: onTodayBookingsPressed,
                ),
                endTile: AppLimeTile(
                  number: '$inPoolCount',
                  label: LocaleKeys.facilitiesTodayInPool.tr(),
                  onTap: onInPoolPressed,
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
              AppSectionHeader(
                  title: LocaleKeys.facilitiesTodayStartsSoon.tr()),
              AppActionCard(
                chipIcon: AppIcons.clock,
                chipLabel: startsIn,
                title: nextTitle,
                line: nextLine,
                buttonLabel: LocaleKeys.facilitiesTodayCheckIn.tr(),
                onPressed: onCheckInPressed,
              ),
              Gap.h12,
              AppPrimaryButton(
                label: LocaleKeys.facilitiesTodayScanCode.tr(),
                icon: AppIcons.scanLine,
                onPressed: onScanPressed,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
