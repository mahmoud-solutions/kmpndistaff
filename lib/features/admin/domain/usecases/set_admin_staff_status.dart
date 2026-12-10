import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/admin_repository.dart';

class SetAdminStaffStatusParams extends Equatable {
  const SetAdminStaffStatusParams({
    required this.staffMemberId,
    required this.status,
  });

  final String staffMemberId;
  final String status;

  @override
  List<Object?> get props => [staffMemberId, status];
}

/// set_staff_status.
class SetAdminStaffStatus extends UseCase<void, SetAdminStaffStatusParams> {
  const SetAdminStaffStatus(this._repository);

  final AdminRepository _repository;

  @override
  ResultVoid call(SetAdminStaffStatusParams params) =>
      _repository.setStaffStatus(
          staffMemberId: params.staffMemberId, status: params.status);
}
