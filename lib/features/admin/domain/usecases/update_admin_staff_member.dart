import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/admin_repository.dart';

class UpdateAdminStaffMemberParams extends Equatable {
  const UpdateAdminStaffMemberParams({
    required this.staffMemberId,
    required this.roleKeys,
    this.trade,
    this.postId,
    this.postEn,
    this.postAr,
  });

  final String staffMemberId;
  final List<String> roleKeys;
  final String? trade;
  final int? postId;
  final String? postEn;
  final String? postAr;

  @override
  List<Object?> get props =>
      [staffMemberId, roleKeys, trade, postId, postEn, postAr];
}

/// update_staff_member.
class UpdateAdminStaffMember
    extends UseCase<void, UpdateAdminStaffMemberParams> {
  const UpdateAdminStaffMember(this._repository);

  final AdminRepository _repository;

  @override
  ResultVoid call(UpdateAdminStaffMemberParams params) =>
      _repository.updateStaffMember(
          staffMemberId: params.staffMemberId,
          roleKeys: params.roleKeys,
          trade: params.trade,
          postId: params.postId,
          postEn: params.postEn,
          postAr: params.postAr);
}
