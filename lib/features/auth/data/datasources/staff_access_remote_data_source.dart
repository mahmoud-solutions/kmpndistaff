import '../../../../core/network/rpc_client.dart';
import '../../../../core/utils/json_x.dart';
import '../../domain/entities/staff_membership_entity.dart';
import '../../domain/entities/staff_membership_status.dart';
import '../models/staff_membership_model.dart';

abstract interface class StaffAccessRemoteDataSource {
  Future<List<StaffMembershipEntity>> fetchMyStaffMemberships();

  Future<StaffMembershipStatus> activateMyStaffAccount(int compoundId);

  Future<Set<String>> fetchMyCapabilities(int compoundId);

  Future<({String? arabic, String? english})> fetchMyName();
}

class StaffAccessRemoteDataSourceImpl implements StaffAccessRemoteDataSource {
  StaffAccessRemoteDataSourceImpl(this._rpc);

  final RpcClient _rpc;

  @override
  Future<List<StaffMembershipEntity>> fetchMyStaffMemberships() async {
    final rows = await _rpc.callRpcFunctionReturningList('my_staff_compounds');
    return rows.map(StaffMembershipModel.fromJson).toList(growable: false);
  }

  @override
  Future<StaffMembershipStatus> activateMyStaffAccount(int compoundId) async {
    final row = await _rpc.callRpcFunctionReturningObject(
      'activate_my_staff_account',
      {'p_compound_id': compoundId},
    );
    return StaffMembershipStatus.fromCode(row?.readStringOrNull('status'));
  }

  @override
  Future<Set<String>> fetchMyCapabilities(int compoundId) async {
    final codes = await _rpc.callRpcFunction(
      'my_capabilities',
      {'p_compound_id': compoundId},
    );
    if (codes is! List) return const {};
    return {
      for (final code in codes)
        if (code != null) code.toString()
    };
  }

  /// `my_account`: {profile_id, full_name_a, full_name_e, first_name_a, …}.
  @override
  Future<({String? arabic, String? english})> fetchMyName() async {
    final account = await _rpc.callRpcFunctionReturningObject('my_account');
    return (
      arabic: account?.readStringOrNull('full_name_a'),
      english: account?.readStringOrNull('full_name_e'),
    );
  }
}
