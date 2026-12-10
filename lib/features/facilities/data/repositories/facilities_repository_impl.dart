import '../../../../core/result/result.dart';
import '../../domain/entities/facility_backend_entities.dart';
import '../../domain/repositories/facilities_repository.dart';
import '../datasources/facilities_remote_data_source.dart';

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
