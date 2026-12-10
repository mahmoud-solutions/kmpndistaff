import '../../../../core/result/result.dart';
import '../../domain/entities/staff_membership_entity.dart';
import '../../domain/entities/staff_membership_status.dart';
import '../../domain/repositories/staff_access_repository.dart';
import '../datasources/staff_access_remote_data_source.dart';

class StaffAccessRepositoryImpl implements StaffAccessRepository {
  StaffAccessRepositoryImpl(this._remote);

  final StaffAccessRemoteDataSource _remote;

  @override
  ResultFuture<List<StaffMembershipEntity>> getMyStaffMemberships() =>
      runAndCatchFailure(_remote.fetchMyStaffMemberships);

  @override
  ResultFuture<StaffMembershipStatus> activateMyStaffAccount(int compoundId) =>
      runAndCatchFailure(() => _remote.activateMyStaffAccount(compoundId));

  @override
  ResultFuture<Set<String>> getMyCapabilities(int compoundId) =>
      runAndCatchFailure(() => _remote.fetchMyCapabilities(compoundId));

  @override
  ResultFuture<({String? arabic, String? english})> getMyName() =>
      runAndCatchFailure(_remote.fetchMyName);
}
