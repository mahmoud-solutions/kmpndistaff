import '../../domain/entities/facility_backend_entities.dart';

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
