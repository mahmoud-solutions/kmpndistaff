import '../../../../core/result/result.dart';
import '../entities/facility_backend_entities.dart';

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
