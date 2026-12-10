import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/admin_repository.dart';

class ScheduleAdminShiftParams extends Equatable {
  const ScheduleAdminShiftParams({
    required this.staffMemberId,
    required this.roleKey,
    this.postId,
    required this.workDate,
    required this.period,
    required this.isStandby,
  });

  final String staffMemberId;
  final String roleKey;
  final int? postId;
  final String workDate;
  final String period;
  final bool isStandby;

  @override
  List<Object?> get props =>
      [staffMemberId, roleKey, postId, workDate, period, isStandby];
}

/// schedule_shift.
class ScheduleAdminShift extends UseCase<void, ScheduleAdminShiftParams> {
  const ScheduleAdminShift(this._repository);

  final AdminRepository _repository;

  @override
  ResultVoid call(ScheduleAdminShiftParams params) => _repository.scheduleShift(
      staffMemberId: params.staffMemberId,
      roleKey: params.roleKey,
      postId: params.postId,
      workDate: params.workDate,
      period: params.period,
      isStandby: params.isStandby);
}
